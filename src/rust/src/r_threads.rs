// ThreadCom allow any subthread to request main thread to e.g. run R code
// main thread handles requests sequentially and return answer to the specific requestee thread
// Copied from https://github.com/pola-rs/r-polars/blob/9572aef7b3c067ffebe124e61d22279674c17871/src/rust/src/utils/extendr_concurrent.rs

use flume::{Receiver, Sender};
use savvy::r_println;
use state::InitCell;
use std::{sync::RwLock, thread};

#[cfg(not(target_family = "wasm"))]
unsafe extern "C" {
    pub(crate) fn Rf_onintr();
}

/// The reply to a request: the answer, or an error message.
pub type Reply<R> = std::result::Result<R, String>;

/// A request sent to the main thread, with a channel to send its reply back.
/// The reply channel is created for each request, so that a worker thread
/// waiting for a reply is released as soon as the main thread replies or
/// drops the request.
type Request<S, R> = (S, Sender<Reply<R>>);

#[derive(Debug)]
pub struct ThreadCom<S, R> {
    mains_tx: Sender<Request<S, R>>,
}

impl<S, R> Clone for ThreadCom<S, R> {
    fn clone(&self) -> Self {
        ThreadCom {
            mains_tx: self.mains_tx.clone(),
        }
    }
}

impl<S, R> ThreadCom<S, R>
where
    S: Send,
    R: Send,
{
    // return tupple with ThreadCom for child thread and m_rx to stay in main_thread
    pub fn create() -> (Self, Receiver<Request<S, R>>) {
        let (m_tx, m_rx) = flume::unbounded::<Request<S, R>>();
        (ThreadCom { mains_tx: m_tx }, m_rx)
    }

    /// Send a request to the main thread and wait for its reply.
    pub fn request(&self, s: S) -> Reply<R> {
        let (reply_tx, reply_rx) = flume::bounded::<Reply<R>>(1);
        self.mains_tx
            .send((s, reply_tx))
            .map_err(|_| "the R main thread is no longer serving requests".to_string())?;
        reply_rx
            .recv()
            .map_err(|_| "the R main thread dropped the request without replying".to_string())?
    }

    pub fn update_global(&self, conf: &InitCell<RwLock<Option<ThreadCom<S, R>>>>)
    where
        S: Send,
        R: Send,
    {
        // set or update global thread_com
        let conf_status = conf.set(RwLock::new(Some(self.clone())));
        if !conf_status {
            let mut gtc = conf
                .get()
                .write()
                .unwrap_or_else(|poisoned| poisoned.into_inner());
            *gtc = Some(self.clone());
        }
    }

    pub fn kill_global(conf: &InitCell<RwLock<Option<ThreadCom<S, R>>>>) {
        if let Some(lock) = conf.try_get() {
            let mut val = lock
                .write()
                .unwrap_or_else(|poisoned| poisoned.into_inner());
            *val = None;
        }
    }

    // TODO: use TryFrom trait instead of this function
    pub fn try_from_global(
        config: &InitCell<RwLock<Option<ThreadCom<S, R>>>>,
    ) -> std::result::Result<Self, String>
    where
        S: Send,
        R: Send,
    {
        let lock = config.try_get();
        let inner_lock = lock
            .ok_or("internal error: global ThreadCom storage has not already been initialized")?
            .read()
            .map_err(|_| "internal error: RwLock was poisoned (some other thread used the RwLock but panicked)")?;

        let opt_thread_com = inner_lock.as_ref();

        let thread_com = opt_thread_com
            .ok_or("Global ThreadCom storage is empty")?
            .clone();

        Ok(thread_com)
    }
}

/// Clears the global ThreadCom when dropped, so that it is cleared on every
/// exit path of `concurrent_handler` (including early returns and panics).
struct GlobalThreadComGuard<'a, S: Send, R: Send> {
    conf: &'a InitCell<RwLock<Option<ThreadCom<S, R>>>>,
}

impl<S: Send, R: Send> Drop for GlobalThreadComGuard<'_, S, R> {
    fn drop(&mut self) {
        ThreadCom::kill_global(self.conf);
    }
}

const PREVIOUS_ERROR_MESSAGE: &str = "a previous call of a user function raised an error";

// start serving requests from child threads.
// f is closure of child threads to start, child thread takes an ThreadCom argument
// i is the closure which handles incomming request e.g. execute commands in R interpreter
// conf is a global storage where thread can recover a ThreadCom object from.
//
// If `i` fails, the failing request and all later requests get an error reply,
// and requests are served until the child thread has finished, so that no
// child thread waits forever for a reply.
pub fn concurrent_handler<F, I, R, S, T>(
    f: F,
    i: I,
    conf: &InitCell<RwLock<Option<ThreadCom<S, R>>>>,
) -> savvy::Result<T>
where
    F: FnOnce(ThreadCom<S, R>) -> T + Send + 'static,
    I: Fn(S) -> savvy::Result<R> + Send + 'static,
    R: Send + 'static + std::fmt::Debug,
    S: Send + 'static,
    T: Send + 'static,
{
    // start new com and clone to global
    let (thread_com, main_rx) = ThreadCom::create();
    thread_com.update_global(conf);
    let _guard = GlobalThreadComGuard { conf };

    // execute main closure on first child thread
    let handle = thread::spawn(move || f(thread_com));

    let mut failed = false;
    // An R error raised while evaluating `i`. It must be returned to the R
    // session as is, so that the interrupted unwinding is resumed.
    let mut aborted: Option<savvy::Error> = None;

    // serve any request from child threads until all child_phones are dropped or R interrupt
    loop {
        // Wakeup thread on request or disconnect, else wakeup every 1000ms to check R user interrupts.
        match main_rx.recv_timeout(std::time::Duration::from_millis(1000)) {
            Ok((s, reply_tx)) => {
                let reply = if failed {
                    Err(PREVIOUS_ERROR_MESSAGE.to_string())
                } else {
                    i(s).map_err(|e| {
                        failed = true;
                        let message = e.to_string();
                        if let savvy::Error::Aborted(_) = e {
                            aborted.get_or_insert(e);
                        }
                        message
                    })
                };
                // The requesting thread may have stopped waiting; ignore it.
                let _ = reply_tx.send(reply);
            }
            // no threadcoms connections left, new request impossible, shut down loop,
            Err(flume::RecvTimeoutError::Disconnected) => break,
            // waking up with no now requests since last
            Err(flume::RecvTimeoutError::Timeout) => {
                // check if spawned thread has ended, first child thread should have
                // dropped the last ThreadComs, so more likely waking up to a disconnect
                if handle.is_finished() {
                    r_println!("polars: closing concurrent R handler");
                    break;
                }
            }
        }
    }

    let joined = handle.join();

    if failed {
        return Err(aborted.unwrap_or_else(|| "User function raised an error".into()));
    }

    let thread_return_value = joined.map_err(|err| {
        format!(
            "A polars sub-thread panicked. See panic msg, which is likely more informative than this error: {err:?}"
        )
    })?;

    Ok(thread_return_value)
}

/// Run `operation` in the worker thread, catching polars keyboard interrupts.
/// On SIGINT, sets `cancelled` to true and returns a PolarsError.
/// Never calls R APIs — safe to call from any thread.
#[cfg(not(target_family = "wasm"))]
pub fn wrap_with_cancel<T, F>(
    cancelled: &std::sync::Arc<std::sync::atomic::AtomicBool>,
    operation: F,
) -> polars_core::error::PolarsResult<T>
where
    F: FnOnce() -> polars_core::error::PolarsResult<T> + std::panic::UnwindSafe,
{
    use polars_error::abort::{QueryAborted, catch_polars_abort};
    use polars_error::polars_err;
    use std::sync::atomic::Ordering;

    // savvy installs its own panic hook at the start of every savvy wrapper,
    // pushing our on_startup hook below it. Install a scoped suppression hook
    // here so __POLARS_ABORT_* panics from the streaming executor
    // are silenced. We do this manually (not via register_polars_abort_mechanism)
    // to avoid accumulating another SIGINT handler on every call.
    // savvy restores its orig_hook when the outer #[savvy] function returns,
    // so no explicit cleanup is needed here.
    let prev_hook = std::panic::take_hook();
    std::panic::set_hook(Box::new(move |info| {
        let is_abort = info
            .payload()
            .downcast_ref::<&str>()
            .is_some_and(|s| s.contains("__POLARS_ABORT_"))
            || info
                .payload()
                .downcast_ref::<String>()
                .is_some_and(|s| s.contains("__POLARS_ABORT_"));
        if !is_abort {
            prev_hook(info);
        }
    }));

    match catch_polars_abort(operation) {
        Ok(result) => result,
        Err(QueryAborted::KeyboardInterrupt) => {
            cancelled.store(true, Ordering::Release);
            Err(polars_err!(ComputeError: "operation cancelled by user interrupt"))
        }
        Err(QueryAborted::OocOutOfDisk) => {
            Err(polars_err!(ComputeError: "query aborted: out of disk space while spilling"))
        }
    }
}
