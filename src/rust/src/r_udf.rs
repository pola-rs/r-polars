// A module for converting functions defined on the R side.
// In the case of Python, it does not exist because there is a special feature in polars-plan.

use crate::{PlRDataFrame, PlRSeries, prelude::*, r_threads::ThreadCom};
use savvy::{
    FunctionArgs, FunctionSexp, LogicalSexp, Sexp, StringSexp, TypedSexp,
    ffi::SEXP,
    protect::{insert_to_preserved_list, release_from_preserved_list},
};
use state::InitCell;
use std::collections::HashMap;
use std::sync::{
    Arc, LazyLock, Mutex, MutexGuard, OnceLock, RwLock,
    atomic::{AtomicU64, Ordering},
};
use std::thread::ThreadId;

// R functions passed to Rust must be protected from the R garbage collector
// as long as any query plan uses them. Query plans are cloned and dropped on
// Polars worker threads, where calling R APIs is not allowed, so the R objects
// and the Rust handles are owned separately:
//
// - The R function is protected once, on the R main thread, when it is
//   registered, and is kept in `REGISTRY`.
// - `RUdf` only holds a reference-counted handle with the registry id, so it
//   can be cloned and dropped on any thread without calling R APIs.
// - When the last handle is dropped on the R main thread (e.g. by the
//   finalizer of an R object), the function is released immediately.
//   When it is dropped on another thread, its id is queued in
//   `PENDING_RELEASES`, and the function is released on the R main thread by
//   `release_pending_r_udfs()`, which is called when a new function is
//   registered and after a query has been collected.

/// A protected R function. Only used on the R main thread.
struct PreservedFunction {
    function: SEXP,
    token: SEXP,
}

// SAFETY: the SEXPs are only accessed on the R main thread; other threads only
// move the registry entries around while holding the lock.
unsafe impl Send for PreservedFunction {}

static REGISTRY: LazyLock<Mutex<HashMap<u64, PreservedFunction>>> =
    LazyLock::new(|| Mutex::new(HashMap::new()));
static PENDING_RELEASES: Mutex<Vec<u64>> = Mutex::new(Vec::new());
static NEXT_ID: AtomicU64 = AtomicU64::new(0);
// The R main thread, recorded when the first function is registered.
static R_MAIN_THREAD: OnceLock<ThreadId> = OnceLock::new();

fn is_r_main_thread() -> bool {
    R_MAIN_THREAD.get() == Some(&std::thread::current().id())
}

fn lock<T>(mutex: &Mutex<T>) -> MutexGuard<'_, T> {
    mutex
        .lock()
        .unwrap_or_else(|poisoned| poisoned.into_inner())
}

/// Release the R functions that are no longer used by any query plan.
/// Must be called on the R main thread.
pub fn release_pending_r_udfs() {
    let ids = std::mem::take(&mut *lock(&PENDING_RELEASES));
    release_r_udfs(&ids);
}

/// Must be called on the R main thread.
fn release_r_udfs(ids: &[u64]) {
    if ids.is_empty() {
        return;
    }
    let released: Vec<PreservedFunction> = {
        let mut registry = lock(&REGISTRY);
        ids.iter().filter_map(|id| registry.remove(id)).collect()
    };
    for preserved in released {
        release_from_preserved_list(preserved.token);
    }
}

struct RUdfHandle {
    id: u64,
}

impl Drop for RUdfHandle {
    fn drop(&mut self) {
        // R APIs must not be called on other threads: queue the release.
        // Releasing does not allocate R objects, so it is safe to do it in
        // finalizers of R objects.
        if is_r_main_thread() {
            release_r_udfs(&[self.id]);
        } else {
            lock(&PENDING_RELEASES).push(self.id);
        }
    }
}

#[derive(Clone)]
pub struct RUdf {
    handle: Arc<RUdfHandle>,
}

impl RUdf {
    /// Register an R function. Must be called on the R main thread.
    pub fn new(function: FunctionSexp) -> Self {
        R_MAIN_THREAD.get_or_init(|| std::thread::current().id());
        release_pending_r_udfs();
        let function = function.inner();
        let token = insert_to_preserved_list(function);
        let id = NEXT_ID.fetch_add(1, Ordering::Relaxed);
        lock(&REGISTRY).insert(id, PreservedFunction { function, token });
        Self {
            handle: Arc::new(RUdfHandle { id }),
        }
    }

    /// Get the R function. Must be called on the R main thread.
    fn function(&self) -> Result<FunctionSexp, String> {
        // Do not hold the lock while calling the function, which may register
        // or release other functions.
        let function = lock(&REGISTRY)
            .get(&self.handle.id)
            .map(|preserved| preserved.function)
            .ok_or_else(|| {
                "internal error: the R function has already been released".to_string()
            })?;
        Ok(FunctionSexp(function))
    }
}

// define any possible signature of R lambdas
// Copied from https://github.com/pola-rs/r-polars/blob/9572aef7b3c067ffebe124e61d22279674c17871/src/rust/src/concurrent.rs
pub enum RUdfSignature {
    // function with input 1 Series mapped to output 1 Series
    SeriesToSeries(RUdf, Series),
    // function with input 1 Int32 mapped to output 1 String
    Int32ToString(RUdf, i32),
    // function with input 1 DataFrame mapped to output 1 Bool
    DataFrameToBool(RUdf, DataFrame),
}

#[derive(Debug)]
pub enum RUdfReturn {
    Series(Series),
    String(String),
    Bool(bool),
}

type ThreadComStorage = InitCell<RwLock<Option<ThreadCom<RUdfSignature, RUdfReturn>>>>;
// TODO: more appropriate name
pub static CONFIG: ThreadComStorage = InitCell::new();

impl RUdfSignature {
    /// Evaluate the R function. Must be called on the R main thread.
    /// An R error is returned as `savvy::Error::Aborted`, which must be
    /// propagated to the R session to resume the interrupted unwinding.
    pub fn eval(self) -> savvy::Result<RUdfReturn> {
        match self {
            Self::SeriesToSeries(r_udf, series) => {
                let r_udf = r_udf.function()?;
                let mut args = FunctionArgs::new();
                args.add("series", <PlRSeries>::from(series))?;
                // Keep `result` alive to protect the returned object.
                let result = r_udf.call(args)?;
                let s = match Sexp(result.inner()).into_typed() {
                    TypedSexp::Environment(env) => <&PlRSeries>::from(env).series.clone(),
                    _ => {
                        return Err("Expected a Series".into());
                    }
                };
                Ok(RUdfReturn::Series(s))
            }
            Self::Int32ToString(r_udf, idx) => {
                let r_udf = r_udf.function()?;
                let mut args = FunctionArgs::new();
                args.add("idx", idx)?;
                let result = r_udf.call(args)?;
                let res: StringSexp = Sexp(result.inner()).try_into()?;
                let out: String = res.iter().next().ok_or("Expected a string")?.into();
                Ok(RUdfReturn::String(out))
            }
            Self::DataFrameToBool(r_udf, df) => {
                let r_udf = r_udf.function()?;
                let mut args = FunctionArgs::new();
                args.add("df", <PlRDataFrame>::from(df))?;
                let result = r_udf.call(args)?;
                let res: LogicalSexp = Sexp(result.inner()).try_into()?;
                let out: bool = res.iter().next().ok_or("Expected a bool")?;
                Ok(RUdfReturn::Bool(out))
            }
        }
    }
}

impl From<RUdf> for PlanCallback<usize, String> {
    fn from(r_udf: RUdf) -> Self {
        PlanCallback::new(move |idx: usize| {
            let thread_com = ThreadCom::try_from_global(&CONFIG)
                .map_err(|e| PolarsError::ComputeError(e.into()))?;
            let reply = thread_com
                .request(RUdfSignature::Int32ToString(r_udf.clone(), idx as i32))
                .map_err(|e| PolarsError::ComputeError(e.into()))?;
            <String>::try_from(reply).map_err(|e| PolarsError::ComputeError(e.into()))
        })
    }
}

impl From<RUdf> for PlanCallback<DataFrame, bool> {
    fn from(r_udf: RUdf) -> Self {
        PlanCallback::new(move |df: DataFrame| {
            let thread_com = ThreadCom::try_from_global(&CONFIG)
                .map_err(|e| PolarsError::ComputeError(e.into()))?;
            let reply = thread_com
                .request(RUdfSignature::DataFrameToBool(r_udf.clone(), df))
                .map_err(|e| PolarsError::ComputeError(e.into()))?;
            <bool>::try_from(reply).map_err(|e| PolarsError::ComputeError(e.into()))
        })
    }
}

impl TryFrom<RUdfReturn> for Series {
    type Error = String;

    fn try_from(value: RUdfReturn) -> Result<Self, Self::Error> {
        match value {
            RUdfReturn::Series(s) => Ok(s),
            _ => Err("Expected a Series".to_string()),
        }
    }
}

impl TryFrom<RUdfReturn> for String {
    type Error = String;

    fn try_from(value: RUdfReturn) -> Result<Self, Self::Error> {
        match value {
            RUdfReturn::String(s) => Ok(s),
            _ => Err("Expected a String".to_string()),
        }
    }
}

impl TryFrom<RUdfReturn> for bool {
    type Error = String;

    fn try_from(value: RUdfReturn) -> Result<Self, Self::Error> {
        match value {
            RUdfReturn::Bool(b) => Ok(b),
            _ => Err("Expected a Bool".to_string()),
        }
    }
}
