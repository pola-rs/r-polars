# R functions passed to Rust (e.g. via `$map_batches()` or `$sink_batches()`)
# must be protected from the R garbage collector as long as the query plans
# that use them are alive.
# To detect a premature collection without crashing the session, the
# enclosing environment of the function gets a finalizer that records it.
# If the function has been collected, the query is not executed because it
# could crash the session.
# A minor GC (`full = FALSE`) does not reliably collect the environment, so a
# single full GC is used.

new_tracked_function <- function(body, state) {
  env <- new.env(parent = globalenv())
  state$collected <- FALSE
  reg.finalizer(env, function(e) state$collected <- TRUE)
  environment(body) <- env
  body
}

udf_cases <- list(
  map_batches = list(
    build_plan = \(f) as_polars_lf(mtcars)$select(pl$col("mpg")$map_batches(f)),
    udf = \(s) s * 2,
    expected = \() pl$DataFrame(mpg = mtcars$mpg * 2)
  ),
  sink_batches = list(
    build_plan = \(f) as_polars_lf(mtcars)$lazy_sink_batches(f, chunk_size = 10L),
    udf = \(df) FALSE,
    # `lazy_sink_batches()` returns an empty frame
    expected = \() pl$DataFrame()
  )
)

patrick::with_parameters_test_that(
  "R functions used in {kind} are protected from GC while a plan uses them",
  {
    case <- udf_cases[[kind]]
    state <- new.env()
    plan <- local(case$build_plan(new_tracked_function(case$udf, state)))
    # A plan derived from the original one keeps using the function
    derived <- plan$select(pl$all())
    rm(plan)

    gc()
    expect_false(state$collected)
    skip_if(state$collected, "The function was collected; collecting would be unsafe")

    # The plan can be collected repeatedly
    expect_equal(derived$collect(), case$expected())
    expect_equal(derived$collect(), case$expected())
    expect_false(state$collected)
  },
  kind = names(udf_cases)
)
