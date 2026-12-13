# nolint start

# Override the standalone lifecycle's internal warn function to add polars-specific
# condition classes. `lifecycle_warning_deprecated` is listed first so that lifecycle
# tooling (e.g. `expect_deprecated()`) continues to match on that class, while
# `polars_deprecation_warning` and `polars_warning` allow users to catch R-side
# deprecations with the same handlers used for Rust-side warnings.
# jarl-ignore duplicated_function_definition: Intended to override the standalone lifecycle's internal warn function.
.rlang_lifecycle_deprecate_warn0 <- function(
  msg,
  id = msg,
  trace = NULL,
  always = FALSE,
  call = rlang::caller_env()
) {
  freq <- if (always) "always" else "regularly"
  rlang::warn(
    msg,
    class = c(
      "lifecycle_warning_deprecated",
      "polars_deprecation_warning",
      "polars_warning"
    ),
    .frequency = freq,
    .frequency_id = id
  )
}

# nolint end

#' Warnings signaled by polars
#'
#' Some warnings signaled by polars have dedicated classes, so they can be
#' caught or suppressed selectively with the standard R condition system,
#' such as [suppressWarnings()], [withCallingHandlers()] and
#' [globalCallingHandlers()].
#'
#' @section Warning classes:
#' The following kinds of warnings have one of the classes below and the
#' `polars_warning` class.
#' Other warnings, such as those about unsupported arguments of S3 methods,
#' may not have these classes.
#'
#' - `polars_deprecation_warning`: A deprecated feature was used.
#'   Deprecation warnings from the R side also have the
#'   `lifecycle_warning_deprecated` class from the lifecycle package.
#' - `polars_breaking_change_warning`: A feature affected by a breaking change
#'   in a minor or patch release was used. See the section below.
#' - `polars_user_warning`, `polars_categorical_remapping_warning` and
#'   `polars_map_without_return_dtype_warning`: Warnings signaled by the
#'   Polars engine.
#'
#' @section Breaking change warnings:
#' The version of R Polars follows the version of the upstream Polars.
#' The upstream Polars may introduce breaking changes in minor releases,
#' for example a change of the results of an existing function, which R Polars
#' cannot avoid without diverging from the upstream.
#' To notify users of such changes, R Polars signals a warning when a feature
#' affected by them is used.
#'
#' These warnings have the following classes, from the most specific one:
#'
#' 1. `polars_<major>_<minor>_<patch>_breaking_change_warning`: The class for
#'    the version that introduced the change, e.g.
#'    `polars_2_2_0_breaking_change_warning` for polars 2.2.0.
#'    It does not depend on the installed version of polars.
#' 2. `polars_breaking_change_warning`
#' 3. `polars_warning`
#'
#' By default, each warning is signaled only once per session for each change.
#' Note that a warning caught or suppressed by a handler is also counted as
#' signaled.
#'
#' Breaking change warnings are kept at least throughout the minor release
#' series that introduced them and the following minor release series
#' (e.g. warnings added in polars 2.2.0 are kept in 2.2.x and 2.3.x, and may be
#' removed in 2.4.0 at the earliest).
#' They may be kept longer depending on the impact of the changes.
#' Removed warnings are listed in the NEWS of the release that removed them,
#' with the affected functions and the version-specific class, so you can find
#' `suppressWarnings()` calls that are no longer necessary.
#' Note that warnings sharing a version-specific class may be removed in
#' different releases, and a suppression is only unnecessary once all the
#' warnings it targets have been removed in all the versions of polars your
#' code supports.
#' Specifying the class of a removed warning is harmless.
#'
#' Once your code has been migrated for the changes in a version, you can
#' suppress the warnings for that version without affecting the warnings for
#' other versions or other kinds of warnings.
#' Leaving a comment about the reason is recommended.
#'
#' ```r
#' # Already migrated to the change of <what changed> in polars 2.2.0
#' suppressWarnings(
#'   your_code(),
#'   classes = "polars_2_2_0_breaking_change_warning"
#' )
#'
#' # Suppress the warnings for the changes in polars 2.2.0 for the rest of
#' # the session (this affects all code running in the session)
#' globalCallingHandlers(
#'   polars_2_2_0_breaking_change_warning = function(cnd) {
#'     invokeRestart("muffleWarning")
#'   }
#' )
#' ```
#'
#' The class `polars_breaking_change_warning` can be used in the same way to
#' suppress all breaking change warnings.
#'
#' @section Verbosity of breaking change warnings:
#' The option `polars.breaking_change_warning_verbosity` controls how often
#' breaking change warnings are signaled. It only affects breaking change
#' warnings, not other kinds of warnings. Possible values are:
#'
#' - `"default"` (default): Follow the `rlib_warning_verbosity` option of the
#'   rlang package, i.e. signal each warning only once per session for each
#'   change by default.
#' - `"verbose"`: Signal the warnings every time, e.g. to find all the code
#'   affected by the changes.
#' - `"quiet"`: Do not signal the warnings at all. Note that this also hides
#'   warnings about changes in future versions, so suppressing the warnings by
#'   the version-specific classes is preferred.
#'
#' ```r
#' options(polars.breaking_change_warning_verbosity = "verbose")
#' ```
#'
#' The warnings are signaled through the rlang package, so they are not
#' signaled when `options(rlib_warning_verbosity = "quiet")` is set, even if
#' this option is `"verbose"`, and they are signaled every time when
#' `options(rlib_warning_verbosity = "verbose")` is set, even if this option is
#' `"default"`.
#' See [rlang::warn()] for details.
#' @name polars_warnings
#' @aliases polars_warning
NULL

# Create a function to signal warnings about breaking changes introduced by
# upstream Polars in a release that is not a major version bump, so that they
# cannot be expressed by the version number of R Polars.
# Call this at the top level, so that the class names are built at build time:
#
#   warn_breaking_change_x_y_z <- new_breaking_change_warner("x.y.z")
#
# - `version` is the R Polars version that introduced the changes.
#   It determines the version-specific class
#   (e.g. `polars_x_y_z_breaking_change_warning`), so users can suppress all
#   warnings for a version they have already migrated to.
# - `id` of the returned function identifies the change within the version.
#   The warning is signaled once per session for each change, so changes
#   sharing a version do not silence each other. Methods affected by the same
#   change should share an id and the message should mention all of them.
new_breaking_change_warner <- function(version) {
  version_class <- paste0(
    "polars_",
    gsub(".", "_", version, fixed = TRUE),
    "_breaking_change_warning"
  )
  classes <- c(version_class, "polars_breaking_change_warning", "polars_warning")
  frequency_id_prefix <- paste0(version_class, ":")

  function(message, id) {
    verbosity <- getOption("polars.breaking_change_warning_verbosity", "default")
    arg_match0(
      verbosity,
      c("default", "verbose", "quiet"),
      arg_nm = "polars.breaking_change_warning_verbosity"
    )
    if (verbosity == "quiet") {
      return(invisible(NULL))
    }

    rlang::warn(
      c(
        message,
        i = sprintf("This is a breaking change in %s %s.", format_pkg("polars"), version),
        i = sprintf(
          "Use the %s class to suppress this warning. See %s for details.",
          format_code(version_class),
          format_code("?polars_warnings")
        )
      ),
      class = classes,
      breaking_change_version = version,
      breaking_change_id = id,
      .frequency = if (verbosity == "verbose") "always" else "once",
      .frequency_id = paste0(frequency_id_prefix, id)
    )
  }
}

warn_breaking_change_2_2_0 <- new_breaking_change_warner("2.2.0")

warn_str_find_offsets <- function() {
  warn_breaking_change_2_2_0(
    c(
      sprintf(
        paste(
          "%s and %s now return zero-based character offsets",
          "(in Unicode code points) instead of byte offsets."
        ),
        format_code("$str$find()"),
        format_code("$str$find_many()")
      ),
      i = sprintf(
        "To get byte offsets of literal substrings, cast to Binary and use %s or %s.",
        format_code("$bin$find()"),
        format_code("$bin$find_many()")
      ),
      i = paste(
        "These support literal patterns only;",
        "there is no direct replacement for byte offsets of regular expression matches."
      )
    ),
    id = "str-find-offsets"
  )
}
