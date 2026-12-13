# str$strptime datetime

    Code
      df$select(pl$col("x")$str$strptime(pl$Datetime(), format = "%Y-%m-%d %H:%M:%S"))
    Condition
      Error in `df$select()`:
      ! Evaluation failed in `$select()`.
      Caused by error:
      ! Evaluation failed in `$collect()`.
      Caused by error:
      ! conversion from `str` to `datetime[μs]` failed in column 'x' for 3 out of 3 values: ["2023-01-01 11:22:33 -0100", "2023-01-01 11:22:33 +0300", "invalid time"]
      
      You might want to try:
      - setting `strict=False` to set values that cannot be converted to `null`
      - using `str.strptime`, `str.to_date`, `str.to_datetime`, or `str.to_time` and providing a format string
      
      This error occurred in the following expression:
      	col("x").str.strptime(["raise"])

# str$strptime date

    Code
      df$select(pl$col("x")$str$strptime(pl$Int32, format = "%Y-%m-%d"))
    Condition
      Error in `df$select()`:
      ! Evaluation failed in `$select()`.
      Caused by error:
      ! Evaluation failed in `$select()`.
      Caused by error in `pl$col("x")$str$strptime()`:
      ! Evaluation failed in `$strptime()`.
      Caused by error in `pl$col("x")$str$strptime()`:
      ! `dtype` must be of type Date, Datetime, or Time.

---

    Code
      df$select(pl$col("x")$str$strptime(pl$Date, format = "%Y-%m-%d"))
    Condition
      Error in `df$select()`:
      ! Evaluation failed in `$select()`.
      Caused by error:
      ! Evaluation failed in `$collect()`.
      Caused by error:
      ! conversion from `str` to `date` failed in column 'x' for 3 out of 4 values: ["2023-01-01 11:22:33 -0100", "2023-01-01 11:22:33 +0300", "invalid time"]
      
      You might want to try:
      - setting `strict=False` to set values that cannot be converted to `null`
      - using `str.strptime`, `str.to_date`, `str.to_datetime`, or `str.to_time` and providing a format string
      
      This error occurred in the following expression:
      	col("x").str.strptime(["raise"])

# str$strptime time

    Code
      df$select(pl$col("x")$str$strptime(pl$Int32, format = "%H:%M:%S %z"))
    Condition
      Error in `df$select()`:
      ! Evaluation failed in `$select()`.
      Caused by error:
      ! Evaluation failed in `$select()`.
      Caused by error in `pl$col("x")$str$strptime()`:
      ! Evaluation failed in `$strptime()`.
      Caused by error in `pl$col("x")$str$strptime()`:
      ! `dtype` must be of type Date, Datetime, or Time.

---

    Code
      df$select(pl$col("x")$str$strptime(pl$Time, format = "%H:%M:%S %z"))
    Condition
      Error in `df$select()`:
      ! Evaluation failed in `$select()`.
      Caused by error:
      ! Evaluation failed in `$collect()`.
      Caused by error:
      ! conversion from `str` to `time` failed in column 'x' for 1 out of 3 values: ["invalid time"]
      
      You might want to try:
      - setting `strict=False` to set values that cannot be converted to `null`
      - using `str.strptime`, `str.to_date`, `str.to_datetime`, or `str.to_time` and providing a format string
      
      This error occurred in the following expression:
      	col("x").str.strptime(["raise"])

# $str$to_date

    Code
      df$select(pl$col("x")$str$to_date(format = "%Y / %m / %d"))
    Condition
      Error in `df$select()`:
      ! Evaluation failed in `$select()`.
      Caused by error:
      ! Evaluation failed in `$collect()`.
      Caused by error:
      ! conversion from `str` to `date` failed in column 'x' for 3 out of 3 values: ["2009-01-02", "2009-01-03", "2009-1-4"]
      
      You might want to try:
      - setting `strict=False` to set values that cannot be converted to `null`
      - using `str.strptime`, `str.to_date`, `str.to_datetime`, or `str.to_time` and providing a format string
      
      This error occurred in the following expression:
      	col("x").str.strptime(["raise"])

# $str$to_time

    Code
      df$select(pl$col("x")$str$to_time())
    Condition
      Error in `df$select()`:
      ! Evaluation failed in `$select()`.
      Caused by error:
      ! Evaluation failed in `$collect()`.
      Caused by error:
      ! conversion from `str` to `time` failed in column 'x' for 1 out of 3 values: ["28:00:02"]
      
      You might want to try:
      - setting `strict=False` to set values that cannot be converted to `null`
      - using `str.strptime`, `str.to_date`, `str.to_datetime`, or `str.to_time` and providing a format string
      
      This error occurred in the following expression:
      	col("x").str.strptime(["raise"])

# $str$to_datetime

    Code
      df$select(pl$col("invalid")$str$to_datetime(format = "%Y / %m / %d"))
    Condition
      Error in `df$select()`:
      ! Evaluation failed in `$select()`.
      Caused by error:
      ! Evaluation failed in `$collect()`.
      Caused by error:
      ! conversion from `str` to `datetime[μs]` failed in column 'invalid' for 3 out of 3 values: ["2009-01-02 01:00", "2009-01-03 02:00", "2009-1-4"]
      
      You might want to try:
      - setting `strict=False` to set values that cannot be converted to `null`
      - using `str.strptime`, `str.to_date`, `str.to_datetime`, or `str.to_time` and providing a format string
      
      This error occurred in the following expression:
      	col("invalid").str.strptime(["raise"])

---

    Code
      df$select(pl$col("with_tz")$str$to_datetime())
    Condition
      Error in `df$select()`:
      ! Evaluation failed in `$select()`.
      Caused by error:
      ! Evaluation failed in `$collect()`.
      Caused by error:
      ! `strptime` / `to_datetime` was called with no format and no time zone, but a time zone is part of the data.
      
      This was previously allowed but led to unpredictable and erroneous results. Give a format string, set a time zone or perform the operation eagerly on a Series instead of on an Expr.
      
      This error occurred in the following expression:
      	col("with_tz").str.strptime(["raise"])

# zfill

    Code
      pl$DataFrame(x = c(-1, 2, 10, "5"))$with_columns(pl$col("x")$str$zfill(pl$lit(
        "a")))
    Condition
      Error:
      ! Evaluation failed in `$with_columns()`.
      Caused by error:
      ! Evaluation failed in `$collect()`.
      Caused by error:
      ! conversion from `str` to `u64` failed in column 'scalar' for 1 out of 1 values: ["a"]
      
      This error occurred in the following expression:
      	col("x").str.zfill(["a"])

---

    Code
      pl$DataFrame(x = c(-1, 2, 10, "5"))$with_columns(pl$col("x")$str$zfill(-3))
    Condition
      Error:
      ! Evaluation failed in `$with_columns()`.
      Caused by error:
      ! Evaluation failed in `$collect()`.
      Caused by error:
      ! conversion from `f64` to `u64` failed in column 'scalar' for 1 out of 1 values: [-3.0]
      
      This error occurred in the following expression:
      	col("x").str.zfill([-3.0])

# str$pad_start str$pad_start

    Code
      df$select(pl$col("a")$str$pad_end("wrong_string", "w"))
    Condition
      Error in `df$select()`:
      ! Evaluation failed in `$select()`.
      Caused by error:
      ! Evaluation failed in `$collect()`.
      Caused by error:
      ! not found: unable to find column "wrong_string"; valid columns: ["a"]
      
      This error occurred in the following expression:
      	col("wrong_string")
      while evaluating this larger expression:
      	col("a").str.pad_end([col("wrong_string")])

---

    Code
      df$select(pl$col("a")$str$pad_end(-2, "w"))
    Condition
      Error in `df$select()`:
      ! Evaluation failed in `$select()`.
      Caused by error:
      ! Evaluation failed in `$collect()`.
      Caused by error:
      ! conversion from `f64` to `u64` failed in column 'scalar' for 1 out of 1 values: [-2.0]
      
      This error occurred in the following expression:
      	col("a").str.pad_end([-2.0])

---

    Code
      df$select(pl$col("a")$str$pad_end(5, "multiple_chars"))
    Condition
      Error in `df$select()`:
      ! Evaluation failed in `$select()`.
      Caused by error:
      ! Evaluation failed in `$select()`.
      Caused by error in `pl$col("a")$str$pad_end()`:
      ! Evaluation failed in `$pad_end()`.
      Caused by error:
      ! Expected a string with one character only, currently has 14 (from "multiple_chars").

---

    Code
      df$select(pl$col("a")$str$pad_start("wrong_string", "w"))
    Condition
      Error in `df$select()`:
      ! Evaluation failed in `$select()`.
      Caused by error:
      ! Evaluation failed in `$collect()`.
      Caused by error:
      ! not found: unable to find column "wrong_string"; valid columns: ["a"]
      
      This error occurred in the following expression:
      	col("wrong_string")
      while evaluating this larger expression:
      	col("a").str.pad_start([col("wrong_string")])

---

    Code
      df$select(pl$col("a")$str$pad_start(-2, "w"))
    Condition
      Error in `df$select()`:
      ! Evaluation failed in `$select()`.
      Caused by error:
      ! Evaluation failed in `$collect()`.
      Caused by error:
      ! conversion from `f64` to `u64` failed in column 'scalar' for 1 out of 1 values: [-2.0]
      
      This error occurred in the following expression:
      	col("a").str.pad_start([-2.0])

---

    Code
      df$select(pl$col("a")$str$pad_start(5, "multiple_chars"))
    Condition
      Error in `df$select()`:
      ! Evaluation failed in `$select()`.
      Caused by error:
      ! Evaluation failed in `$select()`.
      Caused by error in `pl$col("a")$str$pad_start()`:
      ! Evaluation failed in `$pad_start()`.
      Caused by error:
      ! Expected a string with one character only, currently has 14 (from "multiple_chars").

# encode decode

    Code
      pl$DataFrame(x = "?")$with_columns(pl$col("x")$str$decode("base64"))
    Condition
      Error:
      ! Evaluation failed in `$with_columns()`.
      Caused by error:
      ! Evaluation failed in `$collect()`.
      Caused by error:
      ! invalid `base64` encoding found; try setting `strict=false` to ignore
      
      This error occurred in the following expression:
      	col("x").str.base64_decode()

---

    Code
      pl$DataFrame(x = "?")$with_columns(pl$col("x")$str$decode("invalid_name"))
    Condition
      Error:
      ! Evaluation failed in `$with_columns()`.
      Caused by error:
      ! Evaluation failed in `$with_columns()`.
      Caused by error in `pl$col("x")$str$decode()`:
      ! Evaluation failed in `$decode()`.
      Caused by error in `pl$col("x")$str$decode()`:
      ! `encoding` must be one of "hex" or "base64", not "invalid_name".

---

    Code
      pl$DataFrame(x = "?")$with_columns(pl$col("x")$str$encode("invalid_name"))
    Condition
      Error:
      ! Evaluation failed in `$with_columns()`.
      Caused by error:
      ! Evaluation failed in `$with_columns()`.
      Caused by error in `pl$col("x")$str$encode()`:
      ! Evaluation failed in `$encode()`.
      Caused by error in `pl$col("x")$str$encode()`:
      ! `encoding` must be one of "hex" or "base64", not "invalid_name".

# str$extract

    Code
      pl$DataFrame(x = "abc")$with_columns(pl$col("x")$str$extract(pl$lit("a"), "2"))
    Condition
      Error:
      ! Evaluation failed in `$with_columns()`.
      Caused by error:
      ! Evaluation failed in `$with_columns()`.
      Caused by error in `pl$col("x")$str$extract()`:
      ! Evaluation failed in `$extract()`.
      Caused by error:
      ! Argument `group_index` must be numeric, not character

---

    Code
      pl$DataFrame(x = "abc")$with_columns(pl$col("x")$str$extract("a", "a"))
    Condition
      Error:
      ! Evaluation failed in `$with_columns()`.
      Caused by error:
      ! Evaluation failed in `$with_columns()`.
      Caused by error in `pl$col("x")$str$extract()`:
      ! Evaluation failed in `$extract()`.
      Caused by error:
      ! Argument `group_index` must be numeric, not character

# str$extract_all

    Code
      pl$select(pl$lit("abc")$str$extract_all(1))
    Condition
      Error:
      ! Evaluation failed in `$select()`.
      Caused by error:
      ! Evaluation failed in `$collect()`.
      Caused by error:
      ! invalid series dtype: expected `String`, got `f64` for series with name `literal`
      
      This error occurred in the following expression:
      	"abc".str.extract_all([1.0])

# str$count_matches

    Code
      df$select(pl$col("foo")$str$count_matches(5))
    Condition
      Error in `df$select()`:
      ! Evaluation failed in `$select()`.
      Caused by error:
      ! Evaluation failed in `$collect()`.
      Caused by error:
      ! invalid series dtype: expected `String`, got `f64` for series with name `literal`
      
      This error occurred in the following expression:
      	col("foo").str.count_matches([5.0])

# str$split

    Code
      df$select(pl$col("x")$str$split(by = 42))
    Condition
      Error in `df$select()`:
      ! Evaluation failed in `$select()`.
      Caused by error:
      ! Evaluation failed in `$collect()`.
      Caused by error:
      ! invalid series dtype: expected `String`, got `f64` for series with name `literal`
      
      This error occurred in the following expression:
      	col("x").str.split([42.0])

---

    Code
      df$select(pl$col("x")$str$split(by = "foo", inclusive = 42))
    Condition
      Error in `df$select()`:
      ! Evaluation failed in `$select()`.
      Caused by error:
      ! Evaluation failed in `$select()`.
      Caused by error in `pl$col("x")$str$split()`:
      ! Evaluation failed in `$split()`.
      Caused by error in `pl$col("x")$str$split()`:
      ! `inclusive` must be `TRUE` or `FALSE`, not the number 42.

---

    Code
      df$select(pl$col("x")$str$split(by = "foo", literal = 42))
    Condition
      Error in `df$select()`:
      ! Evaluation failed in `$select()`.
      Caused by error:
      ! Evaluation failed in `$select()`.
      Caused by error in `pl$col("x")$str$split()`:
      ! Evaluation failed in `$split()`.
      Caused by error in `pl$col("x")$str$split()`:
      ! `literal` must be `TRUE` or `FALSE`, not the number 42.

---

    Code
      df$select(pl$col("x")$str$split(by = "foo", strict = 42))
    Condition
      Error in `df$select()`:
      ! Evaluation failed in `$select()`.
      Caused by error:
      ! Evaluation failed in `$select()`.
      Caused by error in `pl$col("x")$str$split()`:
      ! Evaluation failed in `$split()`.
      Caused by error in `pl$col("x")$str$split()`:
      ! `strict` must be `TRUE` or `FALSE`, not the number 42.

# str$split with regex

    Code
      df$select(pl$col("x")$str$split(by = "(", literal = FALSE))
    Condition
      Error in `df$select()`:
      ! Evaluation failed in `$select()`.
      Caused by error:
      ! Evaluation failed in `$collect()`.
      Caused by error:
      ! invalid regex pattern in str.split_regex: (
      
      This error occurred in the following expression:
      	col("x").str.split_regex(["("])

# str$split_exact

    Code
      pl$lit("42")$str$split_exact(by = "a", n = -1, inclusive = TRUE)
    Condition
      Error in `pl$lit("42")$str$split_exact()`:
      ! Evaluation failed in `$split_exact()`.
      Caused by error:
      ! -1.0 is out of range that can be safely converted to usize

---

    Code
      pl$lit("42")$str$split_exact(by = "a", n = 2, inclusive = "joe")
    Condition
      Error in `pl$lit("42")$str$split_exact()`:
      ! Evaluation failed in `$split_exact()`.
      Caused by error in `pl$lit("42")$str$split_exact()`:
      ! `inclusive` must be `TRUE` or `FALSE`, not the string "joe".

# str$replace

    Code
      pl$DataFrame(x = c("1234"))$with_columns(pl$col("x")$str$replace("\\d", "foo",
        n = 2))
    Condition
      Error:
      ! Evaluation failed in `$with_columns()`.
      Caused by error:
      ! Evaluation failed in `$collect()`.
      Caused by error:
      ! regex replacement with 'n > 1' not yet supported
      
      This error occurred in the following expression:
      	col("x").str.replace(["\d", "foo"])

# str$to_integer

    Code
      dat2$with_columns(pl$col("x")$str$to_integer(base = 10))
    Condition
      Error in `dat2$with_columns()`:
      ! Evaluation failed in `$with_columns()`.
      Caused by error:
      ! Evaluation failed in `$collect()`.
      Caused by error:
      ! strict integer parsing failed for 1 value(s): ["hej"]; error message for the first shown value: 'invalid digit found in string' (consider non-strict parsing)
      
      This error occurred in the following expression:
      	col("x").str.to_integer([10.0])

# str$contains_any

    Code
      patterns$select(pl$col("x")$str$contains_any("patterns"))
    Condition
      Error in `patterns$select()`:
      ! Evaluation failed in `$select()`.
      Caused by error:
      ! Evaluation failed in `$collect()`.
      Caused by error:
      ! lengths don't match: 'patterns' must be a scalar value in `str.contains_any`; use a literal or an aggregation such as `.item()`, `.first()` or, for a list, `.implode()`
      
      This error occurred in the following expression:
      	col("x").str.contains_any([col("patterns")])

# str$replace_many

    Code
      patterns$select(pl$col("x")$str$replace_many("patterns", list(c("X"))))
    Condition
      Error in `patterns$select()`:
      ! Evaluation failed in `$select()`.
      Caused by error:
      ! Evaluation failed in `$collect()`.
      Caused by error:
      ! lengths don't match: 'patterns' must be a scalar value in `str.replace_many`; use a literal or an aggregation such as `.item()`, `.first()` or, for a list, `.implode()`
      
      This error occurred in the following expression:
      	col("x").str.replace_many([col("patterns"), ["X"]])

---

    Code
      dat$with_columns(pl$col("x")$str$replace_many(list(c("hi", "hello")), list(c(
        "foo", "bar", "foo2"))))
    Condition
      Error in `dat$with_columns()`:
      ! Evaluation failed in `$with_columns()`.
      Caused by error:
      ! Evaluation failed in `$collect()`.
      Caused by error:
      ! lengths don't match: can't broadcast Series 'literal' of length 3 to length 2
      
      This error occurred in the following expression:
      	col("x").str.replace_many([["hi", "hello"], ["foo", "bar", "foo2"]])
      
      
      This error occurred with the following context stack:
      	[1] expected the same amount of patterns as replacement strings

---

    Code
      dat$with_columns(pl$col("x")$str$replace_many(list(c("hi", "hello",
        "good morning")), list(c("foo", "bar"))))
    Condition
      Error in `dat$with_columns()`:
      ! Evaluation failed in `$with_columns()`.
      Caused by error:
      ! Evaluation failed in `$collect()`.
      Caused by error:
      ! lengths don't match: can't broadcast Series 'literal' of length 2 to length 3
      
      This error occurred in the following expression:
      	col("x").str.replace_many([["hi", "hello", "good morning"], ["foo", "bar"]])
      
      
      This error occurred with the following context stack:
      	[1] expected the same amount of patterns as replacement strings

# str$strptime rejects timezone data without a format

    Code
      pl$select(pl$lit("2020-01-01T01:00:00+09:00")$str$strptime(pl$Datetime()))
    Condition
      Error:
      ! Evaluation failed in `$select()`.
      Caused by error:
      ! Evaluation failed in `$collect()`.
      Caused by error:
      ! `strptime` / `to_datetime` was called with no format and no time zone, but a time zone is part of the data.
      
      This was previously allowed but led to unpredictable and erroneous results. Give a format string, set a time zone or perform the operation eagerly on a Series instead of on an Expr.
      
      This error occurred in the following expression:
      	"2020-01-01T01:00:00+09:00".str.strptime(["raise"])

# str$find works

    Code
      test$select(default = pl$col("s")$str$find("Aa", "b"))
    Condition
      Error in `test$select()`:
      ! Evaluation failed in `$select()`.
      Caused by error:
      ! Evaluation failed in `$select()`.
      Caused by error in `pl$col("s")$str$find()`:
      ! Evaluation failed in `$find()`.
      Caused by error in `pl$col("s")$str$find()`:
      ! `...` must be empty.
      x Problematic argument:
      * ..1 = "b"
      i Did you forget to name an argument?

---

    Code
      test$select(lit = pl$col("s")$str$find("(?iAa"))
    Condition
      Error in `test$select()`:
      ! Evaluation failed in `$select()`.
      Caused by error:
      ! Evaluation failed in `$collect()`.
      Caused by error:
      ! Invalid regular expression: regex parse error:
          (?iAa
             ^
      error: unrecognized flag
      
      This error occurred in the following expression:
      	col("s").str.find(["(?iAa"])

# str$find and str$find_many warn about the change of offsets

    Code
      pl$col("s")$str$find("a")
    Condition
      Warning:
      `$str$find()` and `$str$find_many()` now return zero-based character offsets (in Unicode code points) instead of byte offsets.
      i To get byte offsets of literal substrings, cast to Binary and use `$bin$find()` or `$bin$find_many()`.
      i These support literal patterns only; there is no direct replacement for byte offsets of regular expression matches.
      i This is a breaking change in polars 2.2.0.
      i Use the `polars_2_2_0_breaking_change_warning` class to suppress this warning. See `?polars_warnings` for details.
    Output
      col("s").str.find(["a"])
    Code
      pl$col("s")$str$find_many(list("a"))
    Condition
      Warning:
      `$str$find()` and `$str$find_many()` now return zero-based character offsets (in Unicode code points) instead of byte offsets.
      i To get byte offsets of literal substrings, cast to Binary and use `$bin$find()` or `$bin$find_many()`.
      i These support literal patterns only; there is no direct replacement for byte offsets of regular expression matches.
      i This is a breaking change in polars 2.2.0.
      i Use the `polars_2_2_0_breaking_change_warning` class to suppress this warning. See `?polars_warnings` for details.
    Output
      col("s").str.find_many([["a"]])
    Code
      s$str$find("a")
    Condition
      Warning:
      `$str$find()` and `$str$find_many()` now return zero-based character offsets (in Unicode code points) instead of byte offsets.
      i To get byte offsets of literal substrings, cast to Binary and use `$bin$find()` or `$bin$find_many()`.
      i These support literal patterns only; there is no direct replacement for byte offsets of regular expression matches.
      i This is a breaking change in polars 2.2.0.
      i Use the `polars_2_2_0_breaking_change_warning` class to suppress this warning. See `?polars_warnings` for details.
    Output
      shape: (2,)
      Series: '' [u32]
      [
      	0
      	null
      ]
    Code
      s$str$find_many(list("a"))
    Condition
      Warning:
      `$str$find()` and `$str$find_many()` now return zero-based character offsets (in Unicode code points) instead of byte offsets.
      i To get byte offsets of literal substrings, cast to Binary and use `$bin$find()` or `$bin$find_many()`.
      i These support literal patterns only; there is no direct replacement for byte offsets of regular expression matches.
      i This is a breaking change in polars 2.2.0.
      i Use the `polars_2_2_0_breaking_change_warning` class to suppress this warning. See `?polars_warnings` for details.
    Output
      shape: (2,)
      Series: '' [list[u32]]
      [
      	[0]
      	[]
      ]

# str$find and str$find_many share one warning per session

    Code
      pl$col("s")$str$find("a")
    Condition
      Warning:
      `$str$find()` and `$str$find_many()` now return zero-based character offsets (in Unicode code points) instead of byte offsets.
      i To get byte offsets of literal substrings, cast to Binary and use `$bin$find()` or `$bin$find_many()`.
      i These support literal patterns only; there is no direct replacement for byte offsets of regular expression matches.
      i This is a breaking change in polars 2.2.0.
      i Use the `polars_2_2_0_breaking_change_warning` class to suppress this warning. See `?polars_warnings` for details.
      This warning is displayed once per session.
    Output
      col("s").str.find(["a"])
    Code
      pl$col("s")$str$find_many(list("a"))
    Output
      col("s").str.find_many([["a"]])
    Code
      as_polars_series("a")$str$find("a")
    Output
      shape: (1,)
      Series: '' [u32]
      [
      	0
      ]

# str$find warning can be suppressed by the version-specific class

    Code
      suppressWarnings(pl$col("s")$str$find("a"), classes = "polars_2_2_0_breaking_change_warning")
    Output
      col("s").str.find(["a"])

# $str$extract_many works

    Code
      df$select(matches = pl$col("values")$str$extract_many(patterns, "a"))
    Condition
      Error in `df$select()`:
      ! Evaluation failed in `$select()`.
      Caused by error:
      ! Evaluation failed in `$select()`.
      Caused by error in `pl$col("values")$str$extract_many()`:
      ! Evaluation failed in `$extract_many()`.
      Caused by error in `pl$col("values")$str$extract_many()`:
      ! `...` must be empty.
      x Problematic argument:
      * ..1 = "a"
      i Did you forget to name an argument?

---

    Code
      pl$select(pl$lit("foo")$str$extract_many(pl$lit(list("foo")), overlapping = TRUE,
      leftmost = TRUE, ))
    Condition
      Error:
      ! Evaluation failed in `$select()`.
      Caused by error:
      ! Evaluation failed in `$collect()`.
      Caused by error:
      ! can not match overlapping patterns when leftmost == True
      
      This error occurred in the following expression:
      	"foo".str.extract_many([["foo"]])

# to_decimal

    Code
      df$select(pl$col("x")$str$to_decimal(scale = 2))
    Output
      shape: (9, 1)
      ┌───────────────┐
      │ x             │
      │ ---           │
      │ decimal[38,2] │
      ╞═══════════════╡
      │ 40.12         │
      │ 3420.13       │
      │ 120134.19     │
      │ 3212.98       │
      │ 12.90         │
      │ 143.09        │
      │ 143.90        │
      │ null          │
      │ 0.00          │
      └───────────────┘

---

    Code
      df$select(pl$col("x")$str$to_decimal(scale = 4))
    Output
      shape: (9, 1)
      ┌───────────────┐
      │ x             │
      │ ---           │
      │ decimal[38,4] │
      ╞═══════════════╡
      │ 40.1200       │
      │ 3420.1300     │
      │ 120134.1900   │
      │ 3212.9800     │
      │ 12.9000       │
      │ 143.0900      │
      │ 143.9000      │
      │ null          │
      │ 0.0010        │
      └───────────────┘

# str$find_many()

    Code
      pl$select(pl$lit("foo")$str$find_many(pl$lit(list("foo")), overlapping = TRUE,
      leftmost = TRUE, ))
    Condition
      Error:
      ! Evaluation failed in `$select()`.
      Caused by error:
      ! Evaluation failed in `$collect()`.
      Caused by error:
      ! can not match overlapping patterns when leftmost == True
      
      This error occurred in the following expression:
      	"foo".str.find_many([["foo"]])

