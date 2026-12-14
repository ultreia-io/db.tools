test_that("db_connect_from_yaml creates a DBI connection", {
  driver <- h2_test_driver()
  directory <- withr::local_tempdir()
  config_file <- file.path(directory, "database.yaml")
  yaml::write_yaml(list(url = h2_test_url(directory), user = "sa", password = ""), config_file)

  connection <- db_connect_from_yaml(driver, config_file)
  withr::defer(DBI::dbDisconnect(connection))

  expect_true(DBI::dbIsValid(connection))
  expect_equal(DBI::dbGetQuery(connection, "SELECT 1 AS amount")$amount, 1L)
})

test_that("db_connect_from_yaml validates its inputs", {
  directory <- withr::local_tempdir()
  config_file <- file.path(directory, "database.yaml")
  yaml::write_yaml(list(url = h2_test_url(directory)), config_file)

  expect_error(db_connect_from_yaml(NULL, config_file), "`drv`")
  driver <- h2_test_driver()
  expect_error(
    db_connect_from_yaml(driver, character()),
    "`config_file`"
  )
  expect_error(
    db_connect_from_yaml(driver, file.path(directory, "missing.yaml")),
    "not found"
  )
  expect_error(
    db_connect_from_yaml(driver, directory),
    "not found"
  )
})

test_that("db_connect_from_yaml requires a connection mapping", {
  driver <- h2_test_driver()
  config_file <- file.path(withr::local_tempdir(), "database.yaml")

  writeLines("- one\n- two", config_file, useBytes = TRUE)
  expect_error(
    db_connect_from_yaml(driver, config_file),
    "top-level mapping"
  )

  writeLines("drv: forbidden", config_file, useBytes = TRUE)
  expect_error(
    db_connect_from_yaml(driver, config_file),
    "must not contain a `drv`"
  )
})

test_that("YAML configuration resolves explicit environment references", {
  driver <- h2_test_driver()
  directory <- withr::local_tempdir()
  withr::local_envvar(c(SURVEY_H2_URL = h2_test_url(directory)))
  config_file <- system.file("examples", "survey", "database.yaml", package = "db.tools")

  connection <- db_connect_from_yaml(driver, config_file)
  withr::defer(DBI::dbDisconnect(connection))
  expect_true(DBI::dbIsValid(connection))
})

test_that("YAML environment references must be valid and available", {
  driver <- h2_test_driver()
  variable <- "DB_TOOLS_TEST_MISSING_VALUE"
  withr::local_envvar(c(DB_TOOLS_TEST_MISSING_VALUE = NA_character_))

  config_file <- file.path(withr::local_tempdir(), "database.yaml")
  writeLines(paste("url: !env", variable), config_file, useBytes = TRUE)
  expect_error(
    db_connect_from_yaml(driver, config_file),
    paste0("Environment variable `", variable, "`.*not set")
  )

  writeLines("url: !env invalid-name", config_file, useBytes = TRUE)
  expect_error(
    db_connect_from_yaml(driver, config_file),
    "must name one valid environment variable"
  )
})

test_that("nested YAML environment references preserve the configuration structure", {
  withr::local_envvar(DB_TOOLS_TEST_LABEL = "survey")
  config <- yaml::yaml.load(
    paste("properties:", "  labels:", "    source: !env DB_TOOLS_TEST_LABEL",
      "    format: static", "  enabled: true", sep = "\n"),
    handlers = list(env = mark_yaml_environment_variable)
  )

  expect_identical(
    resolve_yaml_environment_variables(config),
    list(properties = list(labels = list(source = "survey", format = "static"), enabled = TRUE))
  )
})

test_that("YAML string sequences resolve environment references and stay character vectors", {
  withr::local_envvar(DB_TOOLS_TEST_LABEL = "survey")
  config <- yaml::yaml.load(
    paste("properties:",
      "  labels: [!env DB_TOOLS_TEST_LABEL, static]",
      "  repeated: [!env DB_TOOLS_TEST_LABEL, !env DB_TOOLS_TEST_LABEL]",
      "  plain: [first, second]",
      "  mixed: [!env DB_TOOLS_TEST_LABEL, 1]",
      sep = "\n"),
    handlers = list(env = mark_yaml_environment_variable)
  )

  expect_identical(
    resolve_yaml_environment_variables(config)$properties,
    list(labels = c("survey", "static"), repeated = c("survey", "survey"),
      plain = c("first", "second"), mixed = list("survey", 1L))
  )
})

test_that("an unset environment reference in a YAML string sequence fails before connecting", {
  withr::local_envvar(DB_TOOLS_TEST_MISSING_LABEL = NA_character_)
  config <- yaml::yaml.load("labels: [!env DB_TOOLS_TEST_MISSING_LABEL, static]",
    handlers = list(env = mark_yaml_environment_variable))

  expect_error(
    resolve_yaml_environment_variables(config),
    "Environment variable `DB_TOOLS_TEST_MISSING_LABEL` referenced by YAML configuration is not set or is empty.",
    fixed = TRUE
  )
})

test_that("connection configuration prompts only when requested and reuses the reply", {
  driver <- h2_test_driver()
  directory <- withr::local_tempdir()
  url <- h2_test_url(directory)
  password <- "fixture-database-password"
  connection <- DBI::dbConnect(driver, url, "sa", password)
  DBI::dbDisconnect(connection)

  variable <- "DB_TOOLS_TEST_PROMPT_PASSWORD"
  withr::local_envvar(DB_TOOLS_TEST_PROMPT_PASSWORD = NA_character_)
  withr::defer({
    if (exists(variable, envir = database_session_values, inherits = FALSE))
      rm(list = variable, envir = database_session_values)
  })
  prompts <- character()
  withr::local_options(askpass = function(prompt) {
    prompts <<- c(prompts, prompt)
    password
  })
  config_file <- file.path(directory, "database.yaml")
  writeLines(c(paste0("url: ", url), "user: sa", paste("password: !env", variable)), config_file)

  expect_error(db_connect_from_yaml(driver, config_file, prompt = NA), "`prompt` must be TRUE or FALSE.")
  expect_error(db_connect_from_yaml(driver, config_file), "not set or is empty", fixed = TRUE)
  expect_length(prompts, 0L)

  query <- function(connection) db_query(connection, "SELECT 1 AS amount")$amount
  expect_equal(with_db_connection(
    function() db_connect_from_yaml(driver, config_file, prompt = TRUE), query
  ), 1)
  expect_equal(with_db_connection(function() db_connect_from_yaml(driver, config_file), query), 1)
  expect_identical(prompts, paste("Value for", variable))
  expect_identical(Sys.getenv(variable, unset = NA_character_), NA_character_)

  withr::local_envvar(DB_TOOLS_TEST_PROMPT_PASSWORD = "environment-override")
  expect_identical(read_yaml_environment_variable(variable, prompt = TRUE), "environment-override")
  expect_length(prompts, 1L)
})

test_that("a missing value prompts once even when referenced repeatedly in a YAML sequence", {
  variable <- "DB_TOOLS_TEST_PROMPT_LABEL"
  withr::local_envvar(DB_TOOLS_TEST_PROMPT_LABEL = "")
  withr::defer({
    if (exists(variable, envir = database_session_values, inherits = FALSE))
      rm(list = variable, envir = database_session_values)
  })
  prompts <- character()
  withr::local_options(askpass = function(prompt) {
    prompts <<- c(prompts, prompt)
    "survey"
  })
  config <- yaml::yaml.load(
    paste0("labels: [!env ", variable, ", static, !env ", variable, "]"),
    handlers = list(env = mark_yaml_environment_variable)
  )

  expect_identical(resolve_yaml_environment_variables(config, prompt = TRUE),
    list(labels = c("survey", "static", "survey")))
  expect_identical(prompts, paste("Value for", variable))
})

test_that("cancelled and empty prompt replies do not fill the session cache", {
  variable <- "DB_TOOLS_TEST_PROMPT_CANCELLED"
  withr::local_envvar(DB_TOOLS_TEST_PROMPT_CANCELLED = NA_character_)
  reply <- NULL
  withr::local_options(askpass = function(prompt) reply)

  expect_error(read_yaml_environment_variable(variable, prompt = TRUE), "Value entry cancelled.", fixed = TRUE)
  for (invalid in list("", NA_character_)) {
    reply <- invalid
    expect_error(read_yaml_environment_variable(variable, prompt = TRUE), "Value must not be empty.", fixed = TRUE)
  }
  expect_error(read_yaml_environment_variable(variable), "not set or is empty", fixed = TRUE)
})
