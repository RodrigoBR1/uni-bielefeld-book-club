# Quotes about reading (data/quotes.yml), shown as a block quote with the
# credit and a link to where the work can be listened to / read / watched.
# Called from an R chunk, e.g. in participate*.qmd:
#   cat(quote_block("ciudad-de-piedra", "es"), sep = "\n")

#' Read data/quotes.yml as a list of quotes.
read_quotes <- function(path = "data/quotes.yml") {
  yaml::yaml.load(brio::read_file(path))
}

#' Markdown lines of one quote. The text is shown exactly as written in
#' quotes.yml (line breaks kept, Markdown characters escaped). The quote
#' block carries the language of the text (lang="es"), not of the page.
quote_block <- function(id, lang, quotes = read_quotes(), strings = read_strings()) {
  q <- Filter(function(x) identical(x$id, id), quotes)
  if (length(q) == 0) stop(sprintf("Quote '%s' not found in data/quotes.yml", id), call. = FALSE)
  q <- q[[1]]
  lines <- strsplit(trimws(q$text), "\n", fixed = TRUE)[[1]]
  body <- paste0("> ", escape_markdown(trimws(lines)), "  ")  # two spaces = line break

  # Credit: author, *work* (creator, year) and the link to the source.
  details <- paste(Filter(nzchar, c(q$creator %||% "", as.character(q$year %||% ""))), collapse = ", ")
  credit <- sprintf("— %s, *%s*%s", escape_markdown(q$author),
                    escape_markdown(q$work), if (nzchar(details)) sprintf(" (%s)", escape_markdown(details)) else "")
  if (nzchar(q$source %||% "")) {
    credit <- sprintf("%s · [%s](%s)", credit, label(strings, "quote-source", lang), q$source)
  }
  c(sprintf("::: {.bbc-quote lang=\"%s\"}", q$language %||% ""), body, ">", paste0("> ", credit), ":::")
}
