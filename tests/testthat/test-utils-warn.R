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

warn_breaking_change_1_2_3 <- new_breaking_change_warner("1.2.3")
warn_breaking_change_1_3_0 <- new_breaking_change_warner("1.3.0")

test_that("breaking change warnings carry version-specific class hierarchy", {
  withr::local_options(rlib_warning_verbosity = "verbose")
  cnd <- catch_cnd(
    warn_breaking_change_1_2_3("Something changed.", id = "test-class"),
    "warning"
  )
  expect_snapshot({
    class(cnd)
    cnd$breaking_change_version
    cnd$breaking_change_id
  })
})

test_that("breaking change warning message", {
  withr::local_options(rlib_warning_verbosity = "verbose")
  expect_snapshot(
    warn_breaking_change_1_2_3("Something changed.", id = "test-message")
  )
})

test_that("breaking change warnings are signaled once per session for each change", {
  withr::local_options(rlib_warning_verbosity = "default")
  reset <- function() {
    reset_warning_verbosity("polars_1_2_3_breaking_change_warning:test-once-a")
    reset_warning_verbosity("polars_1_2_3_breaking_change_warning:test-once-b")
    reset_warning_verbosity("polars_1_3_0_breaking_change_warning:test-once-a")
  }
  reset()
  withr::defer(reset())

  expect_snapshot({
    warn_breaking_change_1_2_3("Change A in 1.2.3.", id = "test-once-a")
    # Same change: not signaled again
    warn_breaking_change_1_2_3("Change A in 1.2.3.", id = "test-once-a")
    # Another change in the same version: signaled
    warn_breaking_change_1_2_3("Change B in 1.2.3.", id = "test-once-b")
    # Same id in another version: signaled
    warn_breaking_change_1_3_0("Change A in 1.3.0.", id = "test-once-a")
  })
})

patrick::with_parameters_test_that(
  "breaking change warnings can be suppressed by class: {suppressed_class}",
  {
    withr::local_options(rlib_warning_verbosity = "verbose")
    local_lifecycle_warnings()

    expect_snapshot(
      suppressWarnings(
        {
          warn_breaking_change_1_2_3("Change in 1.2.3.", id = "test-suppress")
          warn_breaking_change_1_3_0("Change in 1.3.0.", id = "test-suppress")
          deprecate_warn("foo() is deprecated.")
        },
        classes = suppressed_class
      )
    )
  },
  suppressed_class = c(
    "polars_1_2_3_breaking_change_warning",
    "polars_breaking_change_warning",
    "polars_deprecation_warning"
  )
)
