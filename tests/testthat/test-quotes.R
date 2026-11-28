# Tests for R/quotes.R

quotes <- list(list(id = "q1", text = "Line *one*\nLine two\n", author = "A. Author",
                    work = "Song", creator = "Band", year = 2026L, language = "es",
                    source = "https://example.org/listen"))
strings <- list(`quote-source` = list(en = "Listen", es = ""))

test_that("a quote keeps its lines, language and credit", {
  md <- quote_block("q1", "en", quotes, strings)
  expect_equal(md[1], '::: {.bbc-quote lang="es"}')
  expect_equal(md[2:3], c("> Line \\*one\\*  ", "> Line two  "))
  expect_match(md[5], "A\\\\. Author, \\*Song\\* \\(Band, 2026\\)")
  expect_match(md[5], "\\[Listen\\]\\(https://example.org/listen\\)")
  expect_match(quote_block("q1", "es", quotes, strings)[5], "\\[quote-source\\]")  # empty label -> key
})

test_that("no link without source, and unknown ids stop", {
  quotes[[1]]$source <- ""
  expect_false(any(grepl("](", quote_block("q1", "en", quotes, strings), fixed = TRUE)))
  expect_error(quote_block("nope", "en", quotes, strings), "not found")
})

test_that("the real quotes file is valid", {
  q <- read_quotes(root("data/quotes.yml"))
  expect_true(all(vapply(q, function(x) all(c("id", "text", "author", "work") %in% names(x)), TRUE)))
  expect_false(anyDuplicated(vapply(q, `[[`, "", "id")) > 0)
})
