# Helpers for the short interface labels stored in i18n/strings.yml.
# Rule (CLAUDE.md §2.1): if a label is empty, show its key instead,
# and list it in the build report.

#' Languages of the site, read from _quarto.yml (main language first).
site_languages <- function(config_path = "_quarto.yml") {
  cfg <- yaml::yaml.load(brio::read_file(config_path))$babelquarto
  c(cfg$mainlanguage, unlist(cfg$languages))
}

#' Read i18n/strings.yml as a named list (one element per key).
read_strings <- function(path = "i18n/strings.yml") {
  yaml::yaml.load(brio::read_file(path))
}

#' Get one label in one language. Falls back to the key itself.
label <- function(strings, key, lang) {
  value <- strings[[key]][[lang]]
  if (is.null(value) || !nzchar(trimws(value))) key else value
}

#' Data frame of the labels that are still empty (key + lang).
missing_strings <- function(strings, langs) {
  rows <- list()
  for (key in names(strings)) {
    for (lang in langs) {
      if (identical(label(strings, key, lang), key)) {
        rows[[length(rows) + 1]] <- data.frame(key = key, lang = lang)
      }
    }
  }
  if (length(rows) == 0) return(data.frame(key = character(), lang = character()))
  do.call(rbind, rows)
}
