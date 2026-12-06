make_gc_finalizer <- function(state) {
  force(state)
  function(e) state$freed <- state$freed + 1L
}

test_that("derived DataFrames do not retain their inputs", {
  state <- new.env(parent = emptyenv())
  state$freed <- 0L

  produce <- function(finalize) {
    orders <- pl$DataFrame(
      customer_id = c(1L, 2L, 1L),
      value = c(10, 20, 30)
    )
    customers <- pl$DataFrame(customer_id = 1:2, region = c("a", "b"))
    reg.finalizer(orders, finalize)
    reg.finalizer(customers, finalize)

    result <- orders$join(customers, on = "customer_id")$with_columns(
      value2 = pl$col("value") * 2
    )$filter(pl$col("value") > 15)

    rm(orders, customers)
    result
  }

  result <- produce(make_gc_finalizer(state))
  invisible(gc())

  expect_identical(state$freed, 2L)
  expect_equal(
    result$sort("value"),
    pl$DataFrame(
      customer_id = c(2L, 1L),
      value = c(20, 30),
      region = c("b", "a"),
      value2 = c(40, 60)
    )
  )
})

test_that("stored methods do not retain unrelated caller objects", {
  state <- new.env(parent = emptyenv())
  state$freed <- 0L

  produce <- function(finalize) {
    unrelated <- new.env(parent = emptyenv())
    reg.finalizer(unrelated, finalize)
    df <- pl$DataFrame(a = 1:3)
    df$filter
  }

  filter <- produce(make_gc_finalizer(state))
  invisible(gc())

  expect_identical(state$freed, 1L)
  expect_equal(filter(pl$col("a") > 1L), pl$DataFrame(a = 2:3))
})
