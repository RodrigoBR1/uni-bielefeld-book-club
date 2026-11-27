# Tests for R/reviews.R

reviews <- read_reviews(test_path("fixtures/reviews_sample.csv"))
books <- list(
  list(book_id = 1L, code = "#1", title = "Pedro Paramo"),
  list(book_id = 18L, code = "#18", title = "Orlando")
)
strings <- list(`btn-send-review` = list(en = "Send review", es = ""))
langs <- c("en", "es")

test_that("only approved reviews with consent are published", {
  pub <- publishable_reviews(reviews)
  expect_equal(pub$name, c("Test reader A", "Test reader B"))
})

test_that("slugs are stable and readable", {
  s1 <- review_slug("2026-10-02 18:30:00", "Test reader A", "Pedro Páramo")
  s2 <- review_slug("2026-10-02 18:30:00", "Test reader A", "Pedro Páramo")
  expect_equal(s1, s2)
  expect_match(s1, "^pedro-paramo-[0-9a-f]{8}$")
  expect_false(s1 == review_slug("2026-10-02 18:30:00", "Someone else", "Pedro Páramo"))
})

test_that("member text cannot inject Markdown or HTML", {
  expect_equal(escape_markdown("*a* <b>"), "\\*a\\* \\<b\\>")
  expect_equal(rating_icons("2"), "\U0001F4DA\U0001F4DA (2/5)")
})

test_that("form link falls back to Participate and can pre-fill the book", {
  expect_equal(review_form_url(list(review_form_url = "")), "../../participate.html")
  url <- review_form_url(list(review_form_url = "https://docs.google.com/forms/d/e/X/viewform",
                              review_form_book_entry = "123"), "Pedro Paramo")
  expect_equal(url, "https://docs.google.com/forms/d/e/X/viewform?usp=pp_url&entry.123=Pedro%20Paramo")
})

test_that("one page per review and language is written; old pages are removed", {
  dir <- withr::local_tempdir()
  dir.create(file.path(dir, "old-review"))
  res <- write_reviews(reviews, books, strings, langs, list(review_form_url = ""),
                       dir = dir, json = file.path(dir, "reviews.json"))
  expect_length(res$published, 2)
  expect_equal(res$hidden, 2)
  expect_false(dir.exists(file.path(dir, "old-review")))
  slug <- res$published[[1]]$slug
  expect_true(all(file.exists(file.path(dir, slug, c("index.qmd", "index.es.qmd")))))
  en <- brio::read_lines(file.path(dir, slug, "index.qmd"))
  es <- brio::read_lines(file.path(dir, slug, "index.es.qmd"))
  expect_true(any(grepl("Send review", en)))
  expect_true(any(grepl("btn-send-review", es)))  # empty label -> key
  expect_true(any(grepl("\\[test review", en, fixed = FALSE)))
})

test_that("reviews of unknown books are reported", {
  r <- reviews[1, ]
  r$book <- "Unknown book"
  res <- write_reviews(r, books, strings, langs, list(), dir = withr::local_tempdir(),
                       json = withr::local_tempfile(fileext = ".json"))
  expect_equal(res$unmatched, "Unknown book")
})
