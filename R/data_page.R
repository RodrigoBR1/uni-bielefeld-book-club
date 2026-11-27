# Generated parts of the Data page (data*.qmd): the field table from
# data/schema.yml and the links to the repository. Called from an R chunk
# in each language file, e.g. `data_page_table("es")`.

#' Markdown table of the fields in data/schema.yml, headers in `lang`.
data_page_table <- function(lang, schema = read_schema(), strings = read_strings()) {
  t <- function(key) label(strings, key, lang)
  cell <- function(x) if (is.null(x)) "" else paste(x, collapse = " > ")
  code <- function(x) if (is.null(x) || !nzchar(x)) "" else sprintf("`%s`", x)
  rows <- vapply(names(schema), function(name) {
    f <- schema[[name]]
    paste("|", code(name), "|", f$type, "|", code(f$column), "|", cell(f$sources), "|",
          code(f$wikidata), "|", f$format %||% "", "|")
  }, "")
  header <- paste("|", t("table-field"), "|", t("table-type"), "|", t("table-column"), "|",
                  t("table-sources"), "|", t("table-wikidata"), "|", t("table-format"), "|")
  c(header, "|---|---|---|---|---|---|", rows)
}

#' Markdown list of links: repository, CONTRIBUTING.md, issue templates,
#' plus the date of the last build.
data_page_links <- function(lang, strings = read_strings(),
                            site = jsonlite::read_json("data/site.json")) {
  t <- function(key) label(strings, key, lang)
  repo <- site$repo_url
  c(
    sprintf("- [%s](%s)", t("link-repo"), repo),
    sprintf("- [%s](%s/blob/main/CONTRIBUTING.md)", t("link-contributing"), repo),
    sprintf("- [%s](%s/issues/new?template=dato-incorrecto.yml)", t("link-issue-data"), repo),
    sprintf("- [%s](%s/issues/new?template=sugerencia.yml)", t("link-issue-suggestion"), repo),
    "",
    sprintf("%s: %s", t("last-build"), site$last_build)
  )
}
