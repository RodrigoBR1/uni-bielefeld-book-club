# The asterisk rule (CLAUDE.md §4.6), R side. The same rule for the
# browser is in assets/js/helpers.js (fmt / isAuto). Keep both in sync.
#
# A value gets "*" when it comes from an automatic source (Wikidata or
# Google Books, including DeepL translations of Google Books synopses).
# Values from the sheet (manual columns and overrides) never get "*".

auto_sources <- c("wikidata", "google_books")

#' TRUE when the source is automatic.
is_auto <- function(source) {
  !is.na(source) & source %in% auto_sources
}

#' Add "*" to automatic values.
mark_auto <- function(value, source) {
  ifelse(is_auto(source), paste0(value, "*"), value)
}

#' Share (0-1) of books whose `field` has a value from an automatic source,
#' among the books that have a value. NA when no book has a value.
auto_share <- function(books, field) {
  src <- unlist(lapply(books, function(b) b$sources[[field]] %||% NA_character_))
  src <- src[!is.na(src)]
  if (length(src) == 0) return(NA_real_)
  mean(is_auto(src))
}
