test_that("with_db_connection returns the callback value and disconnects", {
  driver <- h2_test_driver()
  directory <- withr::local_tempdir()
  supplied_connection <- NULL
  provider <- function() {
    supplied_connection <<- DBI::dbConnect(driver, h2_test_url(directory), "sa", "")
    supplied_connection
  }

  result <- with_db_connection(provider, function(connection) {
    DBI::dbGetQuery(connection, "SELECT 42 AS amount")$amount[[1]]
  })

  expect_equal(result, 42)
  expect_false(DBI::dbIsValid(supplied_connection))
})

test_that("with_db_connection disconnects when callback code fails", {
  driver <- h2_test_driver()
  directory <- withr::local_tempdir()
  supplied_connection <- NULL
  provider <- function() {
    supplied_connection <<- DBI::dbConnect(driver, h2_test_url(directory), "sa", "")
    supplied_connection
  }

  expect_error(
    with_db_connection(provider, function(connection) stop("callback failed")),
    "callback failed"
  )
  expect_false(DBI::dbIsValid(supplied_connection))
})

test_that("with_db_connection tolerates callback-managed disconnection", {
  driver <- h2_test_driver()
  directory <- withr::local_tempdir()
  supplied_connection <- NULL
  provider <- function() {
    supplied_connection <<- DBI::dbConnect(driver, h2_test_url(directory), "sa", "")
    supplied_connection
  }

  expect_no_warning(
    result <- with_db_connection(provider, function(connection) {
      DBI::dbDisconnect(connection)
      "done"
    })
  )

  expect_identical(result, "done")
  expect_false(DBI::dbIsValid(supplied_connection))
})

test_that("with_db_connection validates its arguments", {
  expect_error(with_db_connection("not a function", identity), "connection_provider")
  expect_error(with_db_connection(identity, "not a function"), "code")
  expect_error(
    with_db_connection(function() "not a connection", identity),
    "valid DBI connection"
  )
})

test_that("a driver error during disconnect warns and preserves the callback result", {
  skip_if(!"local_mocked_bindings" %in% getNamespaceExports("testthat"),
    "Requires testthat::local_mocked_bindings()")
  driver <- h2_test_driver()
  directory <- withr::local_tempdir()
  connection <- DBI::dbConnect(driver, h2_test_url(directory), "sa", "")
  disconnect <- DBI::dbDisconnect
  withr::defer(disconnect(connection))
  testthat::local_mocked_bindings(
    dbDisconnect = function(conn, ...) stop("driver disconnect failed"),
    .package = "DBI"
  )

  expect_warning(
    result <- with_db_connection(function() connection, function(conn) {
      db_query(conn, "SELECT 42 AS amount")$amount[[1L]]
    }),
    "Could not disconnect the DBI connection: driver disconnect failed"
  )
  expect_equal(result, 42)
})
