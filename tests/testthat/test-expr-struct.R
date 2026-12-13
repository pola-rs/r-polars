test_that("struct$field", {
  df <- pl$DataFrame(
    aaa = c(1, 2),
    bbb = c("ab", "cd"),
    ccc = c(TRUE, NA),
    ddd = list(1:2, 3)
  )$select(struct_col = pl$struct("aaa", "bbb", "ccc", "ddd"))

  expect_equal(
    df$select(pl$col("struct_col")$struct$field("bbb")),
    pl$DataFrame(bbb = c("ab", "cd"))
  )
  expect_equal(
    df$select(
      pl$col("struct_col")$struct$field("bbb"),
      pl$col("struct_col")$struct$field("ddd")
    ),
    pl$DataFrame(bbb = c("ab", "cd"), ddd = list(1:2, 3))
  )
  expect_equal(
    df$select(pl$col("struct_col")$struct$field("*")),
    pl$DataFrame(
      aaa = c(1, 2),
      bbb = c("ab", "cd"),
      ccc = c(TRUE, NA),
      ddd = list(1:2, 3)
    )
  )
  expect_equal(
    df$select(pl$col("struct_col")$struct$field("aaa", "bbb")),
    pl$DataFrame(aaa = c(1, 2), bbb = c("ab", "cd"))
  )
  expect_equal(
    df$select(pl$col("struct_col")$struct$field("^a.*|b.*$")),
    pl$DataFrame(aaa = c(1, 2), bbb = c("ab", "cd"))
  )
})

test_that("struct$rename_fields", {
  df <- pl$DataFrame(
    aaa = c(1, 2),
    bbb = c("ab", "cd"),
    ccc = c(TRUE, NA),
    ddd = list(1:2, 3)
  )$select(struct_col = pl$struct("aaa", "bbb", "ccc", "ddd"))$select(
    pl$col("struct_col")$struct$rename_fields(c("www", "xxx", "yyy", "zzz"))
  )
  expect_named(
    df$select(pl$col("struct_col")$struct$field("*")),
    c("www", "xxx", "yyy", "zzz")
  )

  expect_snapshot(
    df$select(pl$col("struct_col")$struct$field("aaa")),
    error = TRUE
  )
})

test_that("struct$json_encode", {
  df <- pl$DataFrame(
    a = list(1:2, c(9, 1, 3)),
    b = list(45, NA)
  )$select(a = pl$struct("a", "b"))

  expect_snapshot(
    df$with_columns(encoded = pl$col("a")$struct$json_encode())
  )
})

test_that("struct$with_fields", {
  df <- pl$DataFrame(
    x = c(1, 4, 9),
    y = c(4, 9, 16),
    multiply = c(10, 2, 3)
  )$select(coords = pl$struct("x", "y"), "multiply")$with_columns(
    pl$col("coords")$struct$with_fields(
      y_mul = pl$field("y") * pl$col("multiply")
    )
  )

  expect_equal(
    df$select(pl$col("coords")$struct$field("y_mul")),
    pl$DataFrame(y_mul = c(40, 18, 48))
  )
})

test_that("struct$unnest", {
  df <- pl$DataFrame(
    aaa = c(1, 2),
    bbb = c("ab", "cd"),
    ccc = c(TRUE, NA),
    ddd = list(1:2, 3)
  )$select(struct_col = pl$struct("aaa", "bbb", "ccc", "ddd"))

  expect_equal(
    df$select(pl$col("struct_col")$struct$unnest()),
    pl$DataFrame(
      aaa = c(1, 2),
      bbb = c("ab", "cd"),
      ccc = c(TRUE, NA),
      ddd = list(1:2, 3)
    )
  )
})

test_that("struct$drop", {
  df <- pl$DataFrame(
    aaa = c(1, 2),
    bbb = c("ab", "cd"),
    ccc = c(TRUE, NA)
  )$select(struct_col = pl$struct("aaa", "bbb", "ccc"))

  expect_equal(
    df$select(pl$col("struct_col")$struct$drop("aaa"))$unnest("struct_col"),
    pl$DataFrame(bbb = c("ab", "cd"), ccc = c(TRUE, NA))
  )

  # several fields at once
  expect_equal(
    df$select(pl$col("struct_col")$struct$drop(c("aaa", "ccc")))$unnest(
      "struct_col"
    ),
    pl$DataFrame(bbb = c("ab", "cd"))
  )

  # unknown fields error by default, are ignored with `strict = FALSE`
  expect_error(
    df$select(pl$col("struct_col")$struct$drop("zzz")),
    "field not found: zzz"
  )
  expect_equal(
    df$select(pl$col("struct_col")$struct$drop("zzz", strict = FALSE)),
    df
  )

  expect_error(
    df$select(pl$col("struct_col")$struct$drop(1)),
    "must be a character vector"
  )
  expect_error(
    df$select(pl$col("struct_col")$struct$drop("aaa", TRUE)),
    "`...` must be empty"
  )
})

test_that("strict cast to Struct requires the same field names in the same order", {
  df <- pl$DataFrame(s = data.frame(a = 1:2, b = c("x", "y")))

  expect_snapshot(
    df$select(pl$col("s")$cast(pl$Struct(b = pl$String, a = pl$Int64))),
    error = TRUE
  )
  expect_snapshot(
    df$cast(s = pl$Struct(a = pl$Int64, b = pl$String, c = pl$Int8)),
    error = TRUE
  )
  # Non-strict casts match fields by name
  expect_equal(
    df$select(
      pl$col("s")$cast(pl$Struct(b = pl$String, c = pl$Int8, a = pl$Int64), strict = FALSE)
    )$unnest("s"),
    pl$DataFrame(b = c("x", "y"), c = NA, a = 1:2)$cast(c = pl$Int8, a = pl$Int64)
  )
})
