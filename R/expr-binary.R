# The env for storing all expr bin methods
polars_expr_bin_methods <- new.env(parent = emptyenv())

namespace_expr_bin <- function(x) {
  self <- new.env(parent = emptyenv())
  self$`_rexpr` <- x$`_rexpr`

  class(self) <- c(
    "polars_namespace_expr_bin",
    "polars_namespace_expr",
    "polars_object"
  )
  self
}

#' Check if binaries contain a binary substring
#'
#' @param literal The binary substring to look for.
#'
#' @inherit as_polars_expr return
#'
#' @examples
#' colors <- pl$DataFrame(
#'   name = c("black", "yellow", "blue"),
#'   code = as_polars_series(c("x00x00x00", "xffxffx00", "x00x00xff"))$cast(pl$Binary),
#'   lit = as_polars_series(c("x00", "xffx00", "xffxff"))$cast(pl$Binary)
#' )
#'
#' colors$select(
#'   "name",
#'   contains_with_lit = pl$col("code")$bin$contains("xff"),
#'   contains_with_expr = pl$col("code")$bin$contains(pl$col("lit"))
#' )
expr_bin_contains <- function(literal) {
  as_polars_expr(literal, as_lit = TRUE)$`_rexpr` |>
    self$`_rexpr`$bin_contains() |>
    wrap()
}

#' Return the byte offset of the first occurrence of a binary substring
#'
#' `r lifecycle::badge("experimental")`
#' The returned offset is zero-based and counted in bytes.
#' If the substring is not found, returns `null`.
#' Only literal (non-regex) substrings are supported.
#'
#' To get the byte offset of a substring in String values (the behavior of
#' [`$str$find()`][expr_str_find] before polars 2.2.0), cast them to Binary
#' first. Unlike `$str$find()`, regular expressions are not supported.
#'
#' @inheritParams expr_bin_contains
#'
#' @inherit as_polars_expr return
#' @seealso
#' - [`$bin$contains()`][expr_bin_contains]: Check if the binary substring
#'   exists anywhere.
#' - [`$str$find()`][expr_str_find]: Return the character offset of a
#'   substring in a string.
#' @examples
#' df <- pl$DataFrame(txt = c("hello", "héllo", "world", NA))
#' df$with_columns(
#'   str_find = pl$col("txt")$str$find("l", literal = TRUE),
#'   bin_find = pl$col("txt")$cast(pl$Binary)$bin$find(as.raw(0x6c))
#' )
expr_bin_find <- function(literal) {
  as_polars_expr(literal, as_lit = TRUE)$`_rexpr` |>
    self$`_rexpr`$bin_find() |>
    wrap()
}

#' Use the Aho-Corasick algorithm to find many matches in binary values
#'
#' `r lifecycle::badge("experimental")`
#' The function will return the zero-based byte offset of the start of each
#' match. The return type will be List(UInt32).
#' This method supports matching on literals only, and does not support
#' regular expression matching.
#'
#' @inheritParams rlang::args_dots_empty
#' @param patterns Binary patterns to search. Can be an Expr of dtype
#' `List(Binary)`.
#' @param ascii_case_insensitive Enable ASCII-aware case insensitive matching.
#' When this option is enabled, searching will be performed without respect to
#' case for ASCII letters (a-z and A-Z) only.
#' @param overlapping Whether matches can overlap.
#' @param leftmost Guarantees in case there are overlapping matches that the
#' leftmost match is used. In case there are multiple candidates for the
#' leftmost match the pattern which comes first in patterns is used. Cannot be
#' used together with `overlapping = TRUE`.
#'
#' @inherit as_polars_expr return
#' @seealso
#' - [`$str$find_many()`][expr_str_find_many]: Return the character offsets of
#'   many matches in strings.
#' @examples
#' df <- pl$DataFrame(values = c("discontent", "rhapsody"))$cast(pl$Binary)
#' patterns <- pl$lit(
#'   as_polars_series(list(c("winter", "disco", "onte", "discontent")))$cast(
#'     pl$List(pl$Binary)
#'   )
#' )
#'
#' df$with_columns(
#'   matches = pl$col("values")$bin$find_many(patterns),
#'   matches_overlapping = pl$col("values")$bin$find_many(
#'     patterns,
#'     overlapping = TRUE
#'   )
#' )
expr_bin_find_many <- function(
  patterns,
  ...,
  ascii_case_insensitive = FALSE,
  overlapping = FALSE,
  leftmost = FALSE
) {
  wrap({
    check_dots_empty0(...)
    self$`_rexpr`$bin_find_many(
      as_polars_expr(patterns, as_lit = FALSE)$`_rexpr`,
      ascii_case_insensitive = ascii_case_insensitive,
      overlapping = overlapping,
      leftmost = leftmost
    )
  })
}

#' Check if string values end with a binary substring
#'
#' @param suffix Suffix substring.
#'
#' @inherit as_polars_expr return
#'
#' @examples
#' colors <- pl$DataFrame(
#'   name = c("black", "yellow", "blue"),
#'   code = as_polars_series(c("x00x00x00", "xffxffx00", "x00x00xff"))$cast(pl$Binary),
#'   suffix = as_polars_series(c("x00", "xffx00", "xffxff"))$cast(pl$Binary)
#' )
#'
#' colors$select(
#'   "name",
#'   ends_with_lit = pl$col("code")$bin$ends_with("xff"),
#'   ends_with_expr = pl$col("code")$bin$ends_with(pl$col("suffix"))
#' )
expr_bin_ends_with <- function(suffix) {
  as_polars_expr(suffix, as_lit = TRUE)$`_rexpr` |>
    self$`_rexpr`$bin_ends_with() |>
    wrap()
}


#' Check if values start with a binary substring
#'
#' @param prefix Prefix substring.
#'
#' @inherit as_polars_expr return
#'
#' @examples
#' colors <- pl$DataFrame(
#'   name = c("black", "yellow", "blue"),
#'   code = as_polars_series(c("x00x00x00", "xffxffx00", "x00x00xff"))$cast(pl$Binary),
#'   prefix = as_polars_series(c("x00", "xffx00", "xffxff"))$cast(pl$Binary)
#' )
#'
#' colors$select(
#'   "name",
#'   starts_with_lit = pl$col("code")$bin$starts_with("xff"),
#'   starts_with_expr = pl$col("code")$bin$starts_with(pl$col("prefix"))
#' )
expr_bin_starts_with <- function(prefix) {
  as_polars_expr(prefix, as_lit = TRUE)$`_rexpr` |>
    self$`_rexpr`$bin_starts_with() |>
    wrap()
}

#' Decode values using the provided encoding
#'
#' @param encoding A character, `"hex"` or `"base64"`. The encoding to use.
#' @inheritParams rlang::args_dots_empty
#' @param strict  Raise an error if the underlying value cannot be decoded,
#'  otherwise mask out with a `null` value.
#' @inherit as_polars_expr return
#' @examples
#' df <- pl$DataFrame(
#'   name = c("black", "yellow", "blue"),
#'   code_hex = as_polars_series(c("000000", "ffff00", "0000ff"))$cast(pl$Binary),
#'   code_base64 = as_polars_series(c("AAAA", "//8A", "AAD/"))$cast(pl$Binary)
#' )
#'
#' df$with_columns(
#'   decoded_hex = pl$col("code_hex")$bin$decode("hex"),
#'   decoded_base64 = pl$col("code_base64")$bin$decode("base64")
#' )
#'
#' # Set `strict = FALSE` to set invalid values to `null` instead of raising an error.
#' df <- pl$DataFrame(
#'   colors = as_polars_series(c("000000", "ffff00", "invalid_value"))$cast(pl$Binary)
#' )
#' df$select(pl$col("colors")$bin$decode("hex", strict = FALSE))
expr_bin_decode <- function(encoding, ..., strict = TRUE) {
  wrap({
    check_dots_empty0(...)
    encoding <- arg_match0(encoding, c("hex", "base64"))

    # fmt: skip
    switch(encoding,
      hex = self$`_rexpr`$bin_hex_decode(strict),
      base64 = self$`_rexpr`$bin_base64_decode(strict),
      abort("Unreachable")
    )
  })
}

#' Encode a value using the provided encoding
#'
#' @inheritParams expr_bin_decode
#' @inherit as_polars_expr return
#' @examples
#' df <- pl$DataFrame(
#'   name = c("black", "yellow", "blue"),
#'   code = as_polars_series(
#'     c("000000", "ffff00", "0000ff")
#'   )$cast(pl$Binary)$bin$decode("hex")
#' )
#'
#' df$with_columns(encoded = pl$col("code")$bin$encode("hex"))
expr_bin_encode <- function(encoding) {
  wrap({
    encoding <- arg_match0(encoding, c("hex", "base64"))

    # fmt: skip
    switch(encoding,
      hex = self$`_rexpr`$bin_hex_encode(),
      base64 = self$`_rexpr`$bin_base64_encode(),
      abort("Unreachable")
    )
  })
}

#' Get the size of binary values in the given unit
#'
#' @param unit Scale the returned size to the given unit. Can be `"b"`, `"kb"`,
#' `"mb"`, `"gb"`, `"tb"`.
#'
#' @inherit as_polars_expr return
#'
#' @examples
#' df <- pl$DataFrame(
#'   name = c("black", "yellow", "blue"),
#'   code_hex = as_polars_series(c("000000", "ffff00", "0000ff"))$cast(pl$Binary)
#' )
#'
#' df$with_columns(
#'   n_bytes = pl$col("code_hex")$bin$size(),
#'   n_kilobytes = pl$col("code_hex")$bin$size("kb")
#' )
expr_bin_size <- function(unit = c("b", "kb", "mb", "gb", "tb")) {
  wrap({
    unit <- arg_match0(unit, values = c("b", "kb", "mb", "gb", "tb"))
    sz <- self$`_rexpr`$bin_size_bytes()
    # fmt: skip
    switch(unit,
      "b" = sz,
      "kb" = sz$div(as_polars_expr(1024)$`_rexpr`),
      "mb" = sz$div(as_polars_expr(1024**2)$`_rexpr`),
      "gb" = sz$div(as_polars_expr(1024**3)$`_rexpr`),
      "tb" = sz$div(as_polars_expr(1024**4)$`_rexpr`),
      abort("Unreachable")
    )
  })
}

#' Interpret bytes as another type
#'
#' Supported types are numerical or temporal dtypes, or an [`Array`][pl__Array]
#' of these dtypes.
#'
#' @inheritParams rlang::args_dots_empty
#' @param dtype A Polars DataType or DataTypeExpr indicating which type to
#' interpret binary column into.
#' @param endianness Which endianness to use when interpreting bytes. Must be
#' one of `"little"` (default) or `"big"`.
#'
#' @inherit as_polars_expr return
#'
#' @examplesIf requireNamespace("blob", quietly = TRUE)
#' df <- pl$DataFrame(x = blob::as_blob(c(5L, 35L)))
#'
#' df$with_columns(
#'   bin2int = pl$col("x")$bin$reinterpret(
#'     dtype = pl$UInt8,
#'     endianness = "little"
#'   )
#' )
expr_bin_reinterpret <- function(..., dtype, endianness = c("little", "big")) {
  wrap({
    check_dots_empty0(...)
    dtype <- as_polars_dtype_expr(dtype)
    endianness <- arg_match0(endianness, values = c("little", "big"))
    self$`_rexpr`$bin_reinterpret(dtype = dtype$`_datatype_expr`, kind = endianness)
  })
}

#' Get the byte value at the given index
#'
#' For example, index `0` would return the first byte of every binary value
#' and index `-1` would return the last byte of every binary value.
#'
#' @inheritParams rlang::args_dots_empty
#' @inheritParams expr__get
#' @param index Index to return per binary value.
#'
#' @inherit as_polars_expr return
#'
#' @examples
#' df <- pl$DataFrame(x = c("\x01\x02\x03", "", "\x04\x05"))$cast(pl$Binary)
#'
#' df$with_columns(
#'   get = pl$col("x")$bin$get(0, null_on_oob = TRUE)
#' )
expr_bin_get <- function(index, ..., null_on_oob = FALSE) {
  wrap({
    check_dots_empty0(...)
    self$`_rexpr`$bin_get(as_polars_expr(index)$`_rexpr`, null_on_oob)
  })
}
