# pl$concat_list()

    Code
      df$select(x = pl$concat_list("a", factor("a")))
    Condition
      Error in `df$select()`:
      ! Evaluation failed in `$select()`.
      Caused by error:
      ! Evaluation failed in `$collect()`.
      Caused by error:
      ! failed to determine supertype of f64 and cat
      
      This error occurred in the following expression:
      	col("a").list.concat(["a"])
      while evaluating this larger expression:
      	col("a").list.concat(["a"]).alias("x")

# pl$list()

    Code
      pl$list()
    Condition
      Error in `pl$list()`:
      ! Evaluation failed in `$list()`.
      Caused by error:
      ! `as_list` needs one or more expressions

---

    Code
      pl$list(a = "a")
    Condition
      Error in `pl$list()`:
      ! Evaluation failed in `$list()`.
      Caused by error in `pl$list()`:
      ! Arguments in `...` must be passed by position, not name.
      x Problematic argument:
      * a = "a"

# concat_str

    Code
      df$select(x = pl$concat_str(pl$col("a"), complex(1)))
    Condition
      Error in `df$select()`:
      ! Evaluation failed in `$select()`.
      Caused by error:
      ! Evaluation failed in `$select()`.
      Caused by error in `pl$concat_str()`:
      ! Evaluation failed in `$concat_str()`.
      Caused by error in `as_polars_expr()`:
      ! Evaluation failed.
      Caused by error in `as_polars_series()`:
      ! the complex number 0+0i can't be converted to a polars Series.

---

    Code
      df$select(x = pl$concat_str(a = "foo"))
    Condition
      Error in `df$select()`:
      ! Evaluation failed in `$select()`.
      Caused by error:
      ! Evaluation failed in `$select()`.
      Caused by error in `pl$concat_str()`:
      ! Evaluation failed in `$concat_str()`.
      Caused by error in `pl$concat_str()`:
      ! Arguments in `...` must be passed by position, not name.
      x Problematic argument:
      * a = "foo"

