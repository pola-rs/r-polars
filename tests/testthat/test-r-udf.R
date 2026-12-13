# R functions passed to Rust (e.g. via `$map_batches()` or `$sink_batches()`)
# must be protected from the R garbage collector as long as the query plans
# that use them are alive.
# To detect a premature collection without crashing the session, the
# enclosing environment of the function gets a finalizer that records it.
# If the function has been collected, the query is not executed because it
# could crash the session.

new_tracked_function <- function(body, state) {
  env <- new.env(parent = globalenv())
  state$collected <- FALSE
  reg.finalizer(env, function(e) state$collected <- TRUE)
  environment(body) <- env
  body
}

udf_plan_builders <- list(
  map_batches = function(f) {
    as_polars_lf(mtcars)$select(pl$col("mpg")$map_batches(f))
  },
  sink_batches = function(f) {
    as_polars_lf(mtcars)$lazy_sink_batches(f, chunk_size = 10L)
  }
)

udf_bodies <- list(
  map_batches = function(s) s * 2,
  sink_batches = function(df) FALSE
)

expected_udf_results <- list(
  map_batches = pl$DataFrame(mpg = mtcars$mpg * 2),
  # `lazy_sink_batches()` returns an empty frame
  sink_batches = pl$DataFrame()
)

patrick::with_parameters_test_that(
  "R functions used in {kind} are protected from GC while the plan is alive",
  {
    state <- new.env()
    plan <- local({
      f <- new_tracked_function(udf_bodies[[kind]], state)
      udf_plan_builders[[kind]](f)
    })

    gc()
    gc()
    expect_false(state$collected)
    skip_if(state$collected, "The function was collected; collecting would be unsafe")

    # The plan can be collected repeatedly
    expect_equal(plan$collect(), expected_udf_results[[kind]])
    gc()
    expect_equal(plan$collect(), expected_udf_results[[kind]])
    expect_false(state$collected)
  },
  kind = names(udf_plan_builders)
)

patrick::with_parameters_test_that(
  "R functions used in {kind} survive dropping one of the derived plans",
  {
    state <- new.env()
    plan <- local({
      f <- new_tracked_function(udf_bodies[[kind]], state)
      udf_plan_builders[[kind]](f)
    })
    derived <- plan$select(pl$all())

    rm(plan)
    gc()
    gc()
    expect_false(state$collected)
    skip_if(state$collected, "The function was collected; collecting would be unsafe")

    expect_equal(derived$collect(), expected_udf_results[[kind]])
  },
  kind = names(udf_plan_builders)
)
