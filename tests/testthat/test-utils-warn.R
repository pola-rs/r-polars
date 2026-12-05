test_that("deprecate_warn() carries polars_warning class hierarchy", {
  local_lifecycle_warnings()
  cnd <- tryCatch(
    deprecate_warn("foo() is deprecated"),
    polars_deprecation_warning = function(cnd) cnd
  )
  expect_s3_class(cnd, "lifecycle_warning_deprecated")
  expect_s3_class(cnd, "polars_deprecation_warning")
  expect_s3_class(cnd, "polars_warning")
})

test_that("warn_breaking_change() carries version-specific class hierarchy", {
  withr::local_options(rlib_warning_verbosity = "verbose")
  cnd <- catch_cnd(
    warn_breaking_change("Something changed.", version = "1.2.3", id = "test-class"),
    "warning"
  )
  expect_identical(
    class(cnd)[1:3],
    c(
      "polars_1_2_3_breaking_change_warning",
      "polars_breaking_change_warning",
      "polars_warning"
    )
  )
  expect_s3_class(cnd, "rlang_warning")
  expect_false(inherits(cnd, "polars_deprecation_warning"))
  expect_false(inherits(cnd, "lifecycle_warning_deprecated"))
  expect_identical(cnd$breaking_change_version, "1.2.3")
  expect_identical(cnd$breaking_change_id, "test-class")
})

test_that("warn_breaking_change() message", {
  withr::local_options(rlib_warning_verbosity = "verbose")
  expect_snapshot(
    warn_breaking_change("Something changed.", version = "1.2.3", id = "test-message")
  )
})

test_that("warn_breaking_change() warns once per session for each change", {
  withr::local_options(rlib_warning_verbosity = "default")
  ids <- c("test-once-a", "test-once-b")
  reset <- function() {
    reset_warning_verbosity(paste0("polars_1_2_3_breaking_change_warning:", ids))
    reset_warning_verbosity("polars_1_2_4_breaking_change_warning:test-once-a")
  }
  reset()
  withr::defer(reset())

  expect_warning(
    warn_breaking_change("Change A.", version = "1.2.3", id = "test-once-a"),
    class = "polars_1_2_3_breaking_change_warning"
  )
  # Same change: not signaled again
  expect_no_warning(
    warn_breaking_change("Change A.", version = "1.2.3", id = "test-once-a")
  )
  # Another change in the same version: signaled
  expect_warning(
    warn_breaking_change("Change B.", version = "1.2.3", id = "test-once-b"),
    class = "polars_1_2_3_breaking_change_warning"
  )
  # Same id in another version: signaled
  expect_warning(
    warn_breaking_change("Change A.", version = "1.2.4", id = "test-once-a"),
    class = "polars_1_2_4_breaking_change_warning"
  )
})

test_that("breaking change warnings can be suppressed by version", {
  withr::local_options(rlib_warning_verbosity = "verbose")
  local_lifecycle_warnings()

  signal_all <- function() {
    warn_breaking_change("Change in 1.2.3.", version = "1.2.3", id = "test-suppress")
    warn_breaking_change("Change in 1.3.0.", version = "1.3.0", id = "test-suppress")
    deprecate_warn("foo() is deprecated")
  }

  cnds <- list()
  withCallingHandlers(
    suppressWarnings(signal_all(), classes = "polars_1_2_3_breaking_change_warning"),
    warning = function(cnd) {
      cnds[[length(cnds) + 1L]] <<- cnd
      invokeRestart("muffleWarning")
    }
  )
  expect_length(cnds, 2L)
  expect_s3_class(cnds[[1]], "polars_1_3_0_breaking_change_warning")
  expect_s3_class(cnds[[2]], "polars_deprecation_warning")

  # Suppress all breaking change warnings
  cnds <- list()
  withCallingHandlers(
    suppressWarnings(signal_all(), classes = "polars_breaking_change_warning"),
    warning = function(cnd) {
      cnds[[length(cnds) + 1L]] <<- cnd
      invokeRestart("muffleWarning")
    }
  )
  expect_length(cnds, 1L)
  expect_s3_class(cnds[[1]], "polars_deprecation_warning")
})

test_that("warn_breaking_change() rejects invalid versions", {
  expect_snapshot(
    warn_breaking_change("Something changed.", version = "2.2", id = "test-invalid"),
    error = TRUE
  )
})
