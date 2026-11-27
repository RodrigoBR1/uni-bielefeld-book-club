# Tests for R/strings.R and R/navbar.R
# Run all tests with: Rscript -e 'testthat::test_dir("tests/testthat")'
source(test_path("../../R/strings.R"))
source(test_path("../../R/navbar.R"))

strings <- list(
  `nav-home`  = list(note = "x", en = "Home", es = ""),
  `nav-books` = list(note = "x", en = "  ", es = "Libros")
)

test_that("label() returns the value, or the key when it is empty", {
  expect_equal(label(strings, "nav-home", "en"), "Home")
  expect_equal(label(strings, "nav-home", "es"), "nav-home")
  expect_equal(label(strings, "nav-books", "en"), "nav-books")  # blanks count as empty
  expect_equal(label(strings, "nav-home", "de"), "nav-home")    # missing language
  expect_equal(label(strings, "unknown-key", "en"), "unknown-key")
})

test_that("missing_strings() lists every empty key/language pair", {
  m <- missing_strings(strings, c("en", "es"))
  expect_equal(nrow(m), 2)
  expect_setequal(paste(m$key, m$lang), c("nav-home es", "nav-books en"))
})

test_that("write_navbar_profiles() writes one profile per language", {
  dir <- withr::local_tempdir()
  withr::local_dir(dir)
  files <- write_navbar_profiles(strings, c("en", "es"))
  expect_equal(files, c("_quarto-en.yml", "_quarto-es.yml"))
  es <- yaml::read_yaml("_quarto-es.yml")
  left <- es$website$navbar$left
  expect_equal(left[[1]]$text, "nav-home")
  expect_equal(left[[2]]$text, "Libros")
  expect_equal(left[[1]]$href, "index.qmd")
})

test_that("the real strings file is valid and has all navbar keys", {
  real <- read_strings(test_path("../../i18n/strings.yml"))
  langs <- c("en", "es", "de", "tr", "it")
  for (item in navbar_items) {
    expect_true(item$key %in% names(real), info = item$key)
    expect_true(all(c("note", langs) %in% names(real[[item$key]])), info = item$key)
  }
})
