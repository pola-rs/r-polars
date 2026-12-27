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
  reg.finalizer(env, function(e) {
    state$collected <- TRUE
  })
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

    # The function is released when no plan uses it anymore.
    # The first GC drops the plan, which releases the function,
    # and the second one collects it.
    rm(derived)
    gc()
    gc()
    expect_true(state$collected)
  },
  kind = names(udf_cases)
)

test_that("errors in R functions do not leave threads waiting for replies", {
  df <- as_polars_df(
    as.data.frame(setNames(replicate(8, as.numeric(1:100), simplify = FALSE), paste0("c", 1:8)))
  )
  failing <- df$lazy()$select(pl$all()$map_batches(\(s) stop("boom", call. = FALSE)))
  count_threads <- function() length(list.files("/proc/self/task"))

  # Warm up the thread pool
  df$lazy()$select(pl$all()$map_batches(\(s) s))$collect()
  n_threads <- if (dir.exists("/proc/self/task")) count_threads()

  for (i in 1:10) {
    expect_error(failing$collect(), "boom")
  }
  expect_equal(
    df$lazy()$select(pl$all()$map_batches(\(s) s * 2))$collect(),
    df$select(pl$all() * 2)
  )
  if (!is.null(n_threads)) {
    expect_lte(count_threads(), n_threads)
  }
})

test_that("errors in R functions are propagated with their classes", {
  lf <- as_polars_lf(mtcars)
  expect_error(
    lf$select(
      pl$col("mpg")$map_batches(\(s) rlang::abort("boom", class = "my_udf_error"))
    )$collect(),
    class = "my_udf_error"
  )
  expect_error(
    lf$lazy_sink_batches(
      \(df) rlang::abort("boom", class = "my_udf_error"),
      chunk_size = 10L
    )$collect(),
    class = "my_udf_error"
  )
})
