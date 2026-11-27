# From the master list (one row = one book proposed in one session)
# to data/books.json (one object per book).
#
# Offline version: it only uses the columns of the sheet. Wikidata,
# Google Books and DeepL will be added in phase 2; every field already
# records its source, so the asterisk (*) logic works when they arrive.

# ---- Small helpers --------------------------------------------------------

#' Split a cell with several values separated by ";" (e.g. "AF;US").
split_multi <- function(x) {
  if (length(x) == 0 || is.na(x)) return(character())
  parts <- trimws(strsplit(x, ";", fixed = TRUE)[[1]])
  parts[nzchar(parts)]
}

#' Normalise a title for comparisons: lowercase, letters and digits only.
normalize_title <- function(x) {
  gsub("[^[:alnum:]]", "", tolower(x))
}

#' Words of a title, without very common English words, sorted.
#' Used to spot the same book written differently ("Margarita and the
#' master" vs "The Master and Margarita").
title_words <- function(x) {
  words <- strsplit(gsub("[^[:alnum:] ]", " ", tolower(x)), "\\s+")[[1]]
  sort(setdiff(words[nzchar(words)], c("the", "a", "an", "and", "of")))
}

#' Translate free-text names (or codes) to codes with a lookup table.
#' Returns the codes and the values that could not be matched.
lookup_codes <- function(values, table, code_col, upper = TRUE) {
  codes <- character()
  unmatched <- character()
  valid <- unique(table[[code_col]])
  for (v in values) {
    as_code <- if (upper) toupper(v) else tolower(v)
    if (as_code %in% valid) {
      codes <- c(codes, as_code)
    } else {
      hit <- table[[code_col]][table$name == tolower(v)]
      if (length(hit) > 0) codes <- c(codes, hit[1]) else unmatched <- c(unmatched, v)
    }
  }
  list(codes = unique(codes), unmatched = unmatched)
}

#' Meteorological season in Bielefeld (northern hemisphere).
season_of <- function(date) {
  month <- as.integer(format(as.Date(date), "%m"))
  out <- c("winter", "winter", "spring", "spring", "spring", "summer",
           "summer", "summer", "autumn", "autumn", "autumn", "winter")[month]
  out[is.na(month)] <- NA_character_
  out
}

#' Decade of a year (1957 -> 1950).
decade_of <- function(year) {
  as.integer(floor(as.numeric(year) / 10) * 10)
}

#' Mean number of days between meetings, from the meeting dates that exist.
mean_meeting_interval <- function(dates) {
  dates <- sort(unique(as.Date(dates[!is.na(dates)])))
  if (length(dates) < 2) return(NA_real_)
  mean(as.numeric(diff(dates)))
}

#' Read a TRUE/FALSE column (empty -> NA).
as_flag <- function(x) {
  x <- toupper(trimws(x))
  ifelse(x %in% c("TRUE", "1", "YES"), TRUE, ifelse(x %in% c("FALSE", "0", "NO"), FALSE, NA))
}

# ---- Reading and validation ------------------------------------------------

#' Read the master list from a CSV file (all columns as text).
read_master_list <- function(path) {
  utils::read.csv(text = brio::read_file(path), colClasses = "character",
                  na.strings = c("", "NA"), check.names = FALSE)
}

#' Read the lookup tables versioned in data/lookup/.
read_lookups <- function(dir = "data/lookup") {
  read <- function(f) utils::read.csv(text = brio::read_file(file.path(dir, f)),
                                      colClasses = "character")
  list(
    countries = read("countries.csv"),
    regions = read("regions_m49.csv"),
    languages = read("languages.csv")
  )
}

#' Read data/schema.yml.
read_schema <- function(path = "data/schema.yml") {
  yaml::yaml.load(brio::read_file(path))
}

#' Give every row a book_id.
#' If the column does not exist yet (the sample sheet), provisional ids are
#' assigned by normalised title, in order of first appearance, and a warning
#' is added. If the column exists, empty cells are an error (see validate).
assign_book_ids <- function(master, report) {
  if ("book_id" %in% names(master)) return(list(master = master, report = report))
  keys <- normalize_title(master$title)
  master$book_id <- as.character(match(keys, unique(keys)))
  report$warnings <- c(report$warnings, paste(
    "Column 'book_id' not found: using PROVISIONAL ids by title.",
    "Voting codes are not stable until the column is added to the sheet."
  ))
  list(master = master, report = report)
}

#' Check the master list. Stops on blocking errors; collects warnings.
validate_master <- function(master, schema, lookups, today, report) {
  # Blocking: required fields (per schema.yml) must be present in every row.
  required_cols <- unlist(lapply(schema, function(f) if (isTRUE(f$required)) f$column))
  for (col in required_cols) {
    if (!col %in% names(master)) stop(sprintf("Column '%s' is missing in the master list.", col), call. = FALSE)
    empty <- which(is.na(master[[col]]) | !nzchar(trimws(master[[col]])))
    if (length(empty) > 0) {
      stop(sprintf("Column '%s' is empty in row(s) %s of the master list.",
                   col, paste(empty + 1, collapse = ", ")), call. = FALSE)
    }
  }

  warn <- function(...) report$warnings <<- c(report$warnings, sprintf(...))

  # Codes that cannot be normalised.
  for (i in seq_len(nrow(master))) {
    bad_c <- lookup_codes(split_multi(master$country_ref[i]), lookups$countries, "iso2")$unmatched
    if (length(bad_c)) warn("Unknown country '%s' (%s): add it to data/lookup/countries.csv", bad_c, master$title[i])
    bad_l <- lookup_codes(split_multi(master$language_pub[i]), lookups$languages, "iso639_1", upper = FALSE)$unmatched
    if (length(bad_l)) warn("Unknown language '%s' (%s): add it to data/lookup/languages.csv", bad_l, master$title[i])
  }

  # Years.
  year <- suppressWarnings(as.integer(master$year_pub))
  bad_year <- which(!is.na(master$year_pub) & (is.na(year) | year > as.integer(format(today, "%Y"))))
  for (i in bad_year) warn("Invalid year_pub '%s' (%s)", master$year_pub[i], master$title[i])

  # Dates.
  selected <- as_flag(master$was_selected) %in% TRUE
  date <- suppressWarnings(as.Date(master$date_meeting))
  for (i in which(selected & is.na(date))) warn("Selected without date_meeting: %s (session %s)", master$title[i], master$session[i])
  for (i in which(!is.na(date) & date > today)) warn("date_meeting in the future: %s (%s)", master$title[i], master$date_meeting[i])

  # Same book written differently.
  for (id in unique(master$book_id)) {
    spellings <- unique(master$title[master$book_id == id])
    if (length(spellings) > 1) warn("Same book, different spelling: %s", paste(dQuote(spellings, FALSE), collapse = " / "))
  }
  ids <- unique(master$book_id)
  words <- vapply(ids, function(id) paste(title_words(master$title[master$book_id == id][1]), collapse = " "), "")
  for (w in unique(words[duplicated(words)])) {
    titles <- vapply(ids[words == w], function(id) master$title[master$book_id == id][1], "")
    warn("Possible duplicate (same words, different book_id): %s", paste(dQuote(titles, FALSE), collapse = " / "))
  }

  # Incomplete rows (normal in the current session: warn only).
  incomplete <- which(is.na(master$author) | is.na(master$country_ref) | is.na(master$year_pub))
  if (length(incomplete) > 0) {
    warn("%d row(s) with empty author/country/year (sessions %s)", length(incomplete),
         paste(sort(unique(master$session[incomplete])), collapse = ", "))
  }
  report
}

# ---- Building the book objects ---------------------------------------------

#' First non-empty value, looking at the most recent session first.
latest_value <- function(x, session) {
  x <- x[order(-as.numeric(session))]
  x <- x[!is.na(x) & nzchar(x)]
  if (length(x) == 0) NA_character_ else x[1]
}

#' One list per book, ready for JSON. `sources` says where each value
#' comes from ("manual" here; "wikidata"/"google_books" from phase 2).
build_books <- function(master, lookups, today) {
  interval <- mean_meeting_interval(master$date_meeting)
  latest_session <- max(as.numeric(master$session), na.rm = TRUE)
  cols <- names(master)
  ids <- unique(master$book_id)
  books <- lapply(ids, function(id) {
    rows <- master[master$book_id == id, , drop = FALSE]
    val <- function(col) if (col %in% cols) latest_value(rows[[col]], rows$session) else NA_character_

    country <- lookup_codes(split_multi(val("country_ref")), lookups$countries, "iso2")$codes
    region <- unique(lookups$regions$m49_region[match(country, lookups$regions$iso2)])
    language <- lookup_codes(split_multi(val("language_pub")), lookups$languages, "iso639_1", upper = FALSE)$codes
    library_lan <- lookup_codes(split_multi(val("in_uni_bibliothek_lan")), lookups$languages, "iso639_1", upper = FALSE)$codes
    year <- suppressWarnings(as.integer(val("year_pub")))
    if (!is.na(year) && year > as.integer(format(today, "%Y"))) year <- NA_integer_

    was_selected <- any(as_flag(rows$was_selected) %in% TRUE)
    sel_dates <- suppressWarnings(as.Date(rows$date_meeting[as_flag(rows$was_selected) %in% TRUE]))
    date_meeting <- if (any(!is.na(sel_dates))) max(sel_dates, na.rm = TRUE) else as.Date(NA)
    selection_date <- if (!is.na(date_meeting) && !is.na(interval)) date_meeting - round(interval) else as.Date(NA)
    status <- if (!was_selected) "proposed" else if (!is.na(date_meeting) && date_meeting <= today) "read" else "selected"
    sessions <- sort(unique(as.integer(rows$session)))

    genre <- split_multi(val("genre"))
    gender <- split_multi(val("author_gender"))
    description <- val("description_override")
    flag <- function(col) if (col %in% cols) any(as_flag(rows[[col]]) %in% TRUE) else NA

    # Source of every field that has a value (manual = from the sheet).
    has <- c(title = TRUE, author = !is.na(val("author")), country = length(country) > 0,
             language = length(language) > 0, year_pub = !is.na(year), genre = length(genre) > 0,
             author_gender = length(gender) > 0, description = !is.na(description))
    sources <- as.list(rep("manual", sum(has)))
    names(sources) <- names(has)[has]

    list(
      book_id = as.integer(id),
      code = paste0("#", id),
      title = val("title"),
      author = val("author"),
      country = I(country),
      region = I(region),
      language = I(language),
      author_gender = I(gender),
      year_pub = year,
      decade = decade_of(year),
      genre = I(genre),
      sessions = I(sessions),
      was_selected = was_selected,
      status = status,
      candidate = !was_selected && latest_session %in% sessions,
      date_meeting = if (is.na(date_meeting)) NA else format(date_meeting),
      selection_date = if (is.na(selection_date)) NA else format(selection_date),
      season = season_of(selection_date),
      library_languages = I(library_lan),
      library_en = flag("in_uni_bibliothek_EN"),
      library_de = flag("in_uni_bibliothek_DE"),
      library_original = flag("in_uni_bibliothek_ORIGINAL"),
      description_en = description, description_es = NA, description_de = NA,
      description_tr = NA, description_it = NA,
      sources = sources
    )
  })
  books[order(vapply(books, `[[`, 0L, "book_id"))]
}

#' Write books.json (no pretty-printing: smaller file for phones).
write_books_json <- function(books, path = "data/books.json") {
  jsonlite::write_json(books, path, auto_unbox = TRUE, na = "null", null = "null")
  invisible(path)
}

#' Whole offline data step: master list CSV -> data/books.json + report.
run_books_step <- function(master_path, today = Sys.Date()) {
  report <- list(warnings = character())
  lookups <- read_lookups()
  schema <- read_schema()
  master <- read_master_list(master_path)
  res <- assign_book_ids(master, report)
  report <- validate_master(res$master, schema, lookups, today, res$report)
  books <- build_books(res$master, lookups, today)
  write_books_json(books)
  report$books <- books
  report
}
