# breaking change warnings carry version-specific class hierarchy

    Code
      class(cnd)
    Output
      [1] "polars_1_2_3_breaking_change_warning"
      [2] "polars_breaking_change_warning"      
      [3] "polars_warning"                      
      [4] "rlang_warning"                       
      [5] "warning"                             
      [6] "condition"                           
    Code
      cnd$breaking_change_version
    Output
      [1] "1.2.3"
    Code
      cnd$breaking_change_id
    Output
      [1] "test-class"

# breaking change warning message

    Code
      warn_breaking_change_1_2_3("Something changed.", id = "test-message")
    Condition
      Warning:
      Something changed.
      i This is a breaking change in polars 1.2.3.
      i Use the `polars_1_2_3_breaking_change_warning` class to suppress this warning. See `?polars_warnings` for details.
      This warning is displayed once per session.

# breaking change warnings are signaled once per session for each change

    Code
      warn_breaking_change_1_2_3("Change A in 1.2.3.", id = "test-once-a")
    Condition
      Warning:
      Change A in 1.2.3.
      i This is a breaking change in polars 1.2.3.
      i Use the `polars_1_2_3_breaking_change_warning` class to suppress this warning. See `?polars_warnings` for details.
      This warning is displayed once per session.
    Code
      warn_breaking_change_1_2_3("Change A in 1.2.3.", id = "test-once-a")
      warn_breaking_change_1_2_3("Change B in 1.2.3.", id = "test-once-b")
    Condition
      Warning:
      Change B in 1.2.3.
      i This is a breaking change in polars 1.2.3.
      i Use the `polars_1_2_3_breaking_change_warning` class to suppress this warning. See `?polars_warnings` for details.
      This warning is displayed once per session.
    Code
      warn_breaking_change_1_3_0("Change A in 1.3.0.", id = "test-once-a")
    Condition
      Warning:
      Change A in 1.3.0.
      i This is a breaking change in polars 1.3.0.
      i Use the `polars_1_3_0_breaking_change_warning` class to suppress this warning. See `?polars_warnings` for details.
      This warning is displayed once per session.

# breaking change warnings can be suppressed by class: polars_1_2_3_breaking_change_warning

    Code
      suppressWarnings({
        warn_breaking_change_1_2_3("Change in 1.2.3.", id = "test-suppress")
        warn_breaking_change_1_3_0("Change in 1.3.0.", id = "test-suppress")
        deprecate_warn("foo() is deprecated.")
      }, classes = suppressed_class)
    Condition
      Warning:
      Change in 1.3.0.
      i This is a breaking change in polars 1.3.0.
      i Use the `polars_1_3_0_breaking_change_warning` class to suppress this warning. See `?polars_warnings` for details.
      This warning is displayed once per session.
      Warning:
      foo() is deprecated.
      This warning is displayed once every 8 hours.

# breaking change warnings can be suppressed by class: polars_breaking_change_warning

    Code
      suppressWarnings({
        warn_breaking_change_1_2_3("Change in 1.2.3.", id = "test-suppress")
        warn_breaking_change_1_3_0("Change in 1.3.0.", id = "test-suppress")
        deprecate_warn("foo() is deprecated.")
      }, classes = suppressed_class)
    Condition
      Warning:
      foo() is deprecated.
      This warning is displayed once every 8 hours.

# breaking change warnings can be suppressed by class: polars_deprecation_warning

    Code
      suppressWarnings({
        warn_breaking_change_1_2_3("Change in 1.2.3.", id = "test-suppress")
        warn_breaking_change_1_3_0("Change in 1.3.0.", id = "test-suppress")
        deprecate_warn("foo() is deprecated.")
      }, classes = suppressed_class)
    Condition
      Warning:
      Change in 1.2.3.
      i This is a breaking change in polars 1.2.3.
      i Use the `polars_1_2_3_breaking_change_warning` class to suppress this warning. See `?polars_warnings` for details.
      This warning is displayed once per session.
      Warning:
      Change in 1.3.0.
      i This is a breaking change in polars 1.3.0.
      i Use the `polars_1_3_0_breaking_change_warning` class to suppress this warning. See `?polars_warnings` for details.
      This warning is displayed once per session.

# polars.breaking_change_warning_verbosity option

    Code
      warn_breaking_change_1_2_3("Change in 1.2.3.", id = "test-option")
    Condition
      Warning:
      Change in 1.2.3.
      i This is a breaking change in polars 1.2.3.
      i Use the `polars_1_2_3_breaking_change_warning` class to suppress this warning. See `?polars_warnings` for details.
    Code
      warn_breaking_change_1_2_3("Change in 1.2.3.", id = "test-option")
    Condition
      Warning:
      Change in 1.2.3.
      i This is a breaking change in polars 1.2.3.
      i Use the `polars_1_2_3_breaking_change_warning` class to suppress this warning. See `?polars_warnings` for details.

---

    Code
      warn_breaking_change_1_2_3("Change in 1.2.3.", id = "test-option")
    Condition
      Warning:
      Change in 1.2.3.
      i This is a breaking change in polars 1.2.3.
      i Use the `polars_1_2_3_breaking_change_warning` class to suppress this warning. See `?polars_warnings` for details.
      This warning is displayed once per session.
    Code
      warn_breaking_change_1_2_3("Change in 1.2.3.", id = "test-option")

---

    Code
      warn_breaking_change_1_2_3("Change in 1.2.3.", id = "test-option")
    Condition
      Error in `warn_breaking_change_1_2_3()`:
      ! `polars.breaking_change_warning_verbosity` must be one of "default", "verbose", or "quiet", not "foo".

