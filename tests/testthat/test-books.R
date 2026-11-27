# Tests for R/books.R (master list -> books) and R/asterisk.R.

today <- as.Date("2026-11-27")
lookups <- read_lookups(root("data/lookup"))
schema <- read_schema(root("data/schema.yml"))
fixture <- test_path("fixtures/master_list_sample.csv")

# Runs the same steps as run_books_step() but without writing files.
prepare <- function(master) {
  res <- assign_book_ids(master, list(warnings = character()))
  report <- validate_master(res$master, schema, lookups, today, res$report)
  list(books = build_books(res$master, lookups, today), warnings = report$warnings)
}
sample <- prepare(read_master_list(fixture))
find <- function(title) Filter(function(b) b$title == title, sample$books)[[1]]

test_that("small helpers work", {
  expect_equal(split_multi("AF; US;"), c("AF", "US"))
  expect_equal(split_multi(NA), character())
  expect_equal(normalize_title("The Passion According to G.H."), "thepassionaccordingtogh")
  expect_equal(title_words("Margarita and the master"), title_words("The Master and Margarita"))
  expect_equal(season_of(as.Date(c("2026-01-10", "2026-03-01", "2026-08-31", "2026-11-30", "2026-12-01", NA))),
               c("winter", "spring", "summer", "autumn", "winter", NA))
  expect_equal(decade_of(c(1957, 2000, 1699)), c(1950L, 2000L, 1690L))
  expect_equal(mean_meeting_interval(c("2026-01-01", "2026-01-31", NA, "2026-03-02")), 30)
  expect_equal(as_flag(c("TRUE", "false", "", NA)), c(TRUE, FALSE, NA, NA))
})

test_that("country and language names are normalised to ISO codes", {
  l <- lookup_codes(c("England", "United Kingdom", "USA", "DE", "Atlantis"), lookups$countries, "iso2")
  expect_equal(l$codes, c("GB", "US", "DE"))
  expect_equal(l$unmatched, "Atlantis")
  expect_equal(lookup_codes(c("Spanish", "Urdu", "fr"), lookups$languages, "iso639_1", upper = FALSE)$codes,
               c("es", "ur", "fr"))
  # Every country used in the sample is known and has a UN M49 region.
  all_countries <- unique(unlist(lapply(sample$books, `[[`, "country")))
  expect_true(all(all_countries %in% lookups$regions$iso2))
})

test_that("the sample becomes one object per book", {
  expect_length(sample$books, 65)
  statuses <- table(vapply(sample$books, `[[`, "", "status"))
  expect_equal(as.vector(statuses[c("proposed", "selected", "read")]), c(52, 2, 11))
  ids <- vapply(sample$books, `[[`, 0L, "book_id")
  expect_false(anyDuplicated(ids) > 0)
})

test_that("the same book in several sessions is merged", {
  gh <- find("The Passion According to GH")   # spelling of the latest session wins
  expect_equal(as.vector(gh$sessions), 3:6)
  expect_equal(gh$status, "proposed")
})

test_that("status, dates and seasons follow the rules", {
  pedro <- find("Pedro Paramo")
  expect_equal(pedro$status, "read")
  expect_equal(pedro$season, season_of(as.Date(pedro$selection_date)))
  expect_true(as.Date(pedro$selection_date) < as.Date(pedro$date_meeting))
  # Known data error: meeting date in the future -> selected, not read yet.
  expect_equal(find("Ways of going home")$status, "selected")
  # Known data error: selected without date -> selected, no season.
  smoking <- find("The Dangers of Smoking in Bed")
  expect_equal(smoking$status, "selected")
  expect_true(is.na(smoking$season))
  # Books of the latest session that were not selected are candidates.
  expect_true(find("Nefando")$candidate)
  expect_false(find("Pedro Paramo")$candidate)
})

test_that("country_ref is normalised and gives the region", {
  orlando <- find("Orlando")                  # "England" in the sheet
  expect_equal(as.vector(orlando$country), "GB")
  expect_equal(as.vector(orlando$region), "150")
  expect_true(orlando$library_en)
})

test_that("known data problems are reported, not fatal", {
  w <- paste(sample$warnings, collapse = "\n")
  expect_match(w, "PROVISIONAL ids")
  expect_match(w, "Selected without date_meeting: The Dangers of Smoking in Bed")
  expect_match(w, "date_meeting in the future: Ways of going home")
  expect_match(w, "different spelling")
  expect_match(w, "Possible duplicate.*Margarita")
})

test_that("missing title or empty book_id stops the build", {
  m <- read_master_list(fixture)
  m$title[3] <- NA
  expect_error(prepare(m), "Column 'title' is empty in row\\(s\\) 4")
  m <- read_master_list(fixture)
  m$book_id <- as.character(seq_len(nrow(m)))
  m$book_id[2] <- NA
  expect_error(prepare(m), "book_id")
})

test_that("manual values win and are recorded as manual", {
  pedro <- find("Pedro Paramo")
  expect_equal(pedro$sources$country, "manual")
  expect_null(pedro$sources$genre)          # no value -> no source
})

test_that("the asterisk rule marks only automatic sources", {
  expect_equal(mark_auto(c("1955", "Fiction", "ES"), c("manual", "google_books", "wikidata")),
               c("1955", "Fiction*", "ES*"))
  expect_equal(mark_auto("x", NA), "x")
  books <- list(list(sources = list(country = "manual")),
                list(sources = list(country = "wikidata")),
                list(sources = list()))
  expect_equal(auto_share(books, "country"), 0.5)
  expect_true(is.na(auto_share(books, "genre")))
})

test_that("books.json keeps lists as arrays", {
  path <- withr::local_tempfile(fileext = ".json")
  write_books_json(sample$books[1:2], path)
  json <- jsonlite::read_json(path)
  expect_type(json[[1]]$country, "list")      # ["MX"], not "MX"
  expect_equal(json[[1]]$code, "#1")
  expect_null(json[[1]]$description_es)
})
