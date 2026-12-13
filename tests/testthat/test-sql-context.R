test_that("pl$SQLContext() works", {
  expect_equal(
    pl$SQLContext(mtcars = mtcars, foo = data.frame(x = 1))$tables(),
    c("foo", "mtcars")
  )
  expect_error(
    pl$SQLContext(mtcars, foo = data.frame(x = 1)),
    "All frames in `...` must be named"
  )
  expect_error(
    pl$SQLContext(a = complex(1)),
    "Failed to create a polars LazyFrame"
  )
})

test_that("<sqlcontext>$unregister()", {
  ctx <- pl$SQLContext(mtcars = mtcars)
  # Unregister a non-existent table should not error
  expect_identical(
    ctx$unregister(c("non_existent", "more_non_existent"))$tables(),
    "mtcars"
  )
  expect_identical(
    ctx$unregister("mtcars")$tables(),
    character()
  )
})

test_that("DELETE, INSERT, and UPDATE change the registered table", {
  df <- pl$DataFrame(a = 1:3)
  ctx <- pl$SQLContext(t = df)

  # The registered table is changed when the query is executed
  ctx$execute("DELETE FROM t WHERE a = 2")
  expect_equal(ctx$execute("SELECT * FROM t")$collect(), pl$DataFrame(a = c(1L, 3L)))

  ctx$execute("INSERT INTO t VALUES (10)")
  ctx$execute("UPDATE t SET a = 0 WHERE a = 1")
  expect_equal(
    ctx$execute("SELECT * FROM t")$collect(),
    pl$DataFrame(a = c(0L, 3L, 10L))
  )

  # The original R object is not modified
  expect_equal(df, pl$DataFrame(a = 1:3))
})
