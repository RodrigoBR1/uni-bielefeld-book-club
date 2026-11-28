# Single entry point to rebuild the site.
#
#   Rscript build.R            # render for publishing (links use the public URL)
#   Rscript build.R --preview  # render for local preview and open it in the browser
#
# Steps: master list -> data/books.json -> review pages -> render -> report.
# For now the data comes from the sample CSV files in tests/testthat/fixtures/
# and no API is called. Phase 2 will add Google Sheets, Wikidata,
# Google Books and DeepL (with cache).

# ---- Settings ----
site_url <- "https://rodrigobr1.github.io/uni-bielefeld-book-club"  # no trailing slash
repo_url <- "https://github.com/RodrigoBR1/uni-bielefeld-book-club"
output_dir <- "_site"
master_list_path <- "tests/testthat/fixtures/master_list_sample.csv"  # phase 2: Google Sheet
reviews_path <- "tests/testthat/fixtures/reviews_sample.csv"          # phase 2: Google Sheet

args <- commandArgs(trailingOnly = TRUE)
preview <- "--preview" %in% args

# ---- Load helper functions from R/ ----
for (f in list.files("R", pattern = "\\.R$", full.names = TRUE)) source(f)

langs <- site_languages()
strings <- read_strings()
forms <- yaml::yaml.load(brio::read_file("data/forms.yml"))

# ---- 1. Books: master list -> data/books.json ----
# Stops with a clear message if a required column is missing or empty.
books_step <- run_books_step(master_list_path)
books <- books_step$books

# ---- 2. Reviews: approved reviews -> reviews/<slug>/index*.qmd ----
reviews_step <- write_reviews(read_reviews(reviews_path), books, strings, langs, forms)

# ---- 3. Labels and settings for the browser ----
# Navbar of each language (_quarto-<lang>.yml) and all labels as JSON,
# with the key as fallback for empty labels.
write_navbar_profiles(strings, langs)
ui <- lapply(setNames(langs, langs), function(lang) {
  lapply(setNames(names(strings), names(strings)), function(key) label(strings, key, lang))
})
jsonlite::write_json(ui, "data/ui_strings.json", auto_unbox = TRUE)
jsonlite::write_json(
  list(forms = forms, repo_url = repo_url, last_build = format(Sys.Date())),
  "data/site.json", auto_unbox = TRUE
)

# ---- 4. Render (only with babelquarto, never `quarto render`) ----
# For publishing, babelquarto must know the public URL (with subpath),
# otherwise the language links break online. For local preview it must
# be empty, so links work on localhost.
cat("Rendering the site in 5 languages. This takes a few minutes; the last step\n",
    "(adding the language links) prints nothing for 1-2 minutes. Please wait.\n")
babelquarto::render_website(site_url = if (preview) "" else site_url)

# ---- 5. Report ----
cat("\n==== Build report ====\n")
status <- table(factor(vapply(books, `[[`, "", "status"), levels = c("proposed", "selected", "read")))
cat(sprintf("Books: %d (proposed %d, selected %d, read %d)\n",
            length(books), status[["proposed"]], status[["selected"]], status[["read"]]))
cat("Books without synopsis:", sum(vapply(books, function(b) is.na(b$description_en), TRUE)),
    "(Google Books comes in phase 2)\n")
no_genre <- vapply(books, function(b) length(b$genre) == 0, TRUE)
cat("Books without genre:", sum(no_genre), "\n")
if (length(books_step$warnings) > 0) {
  cat("Warnings (data to check in the sheet):\n")
  cat(paste0("  - ", books_step$warnings), sep = "\n")
}
cat(sprintf("Reviews published: %d (not approved or no consent: %d)\n",
            length(reviews_step$published), reviews_step$hidden))
if (length(reviews_step$unmatched) > 0) {
  cat("Reviews whose book is not in the master list:", paste(reviews_step$unmatched, collapse = "; "), "\n")
}
cat("DeepL characters used: 0 (DeepL comes in phase 2)\n")

missing <- missing_strings(strings, langs)
if (nrow(missing) > 0) {
  cat(sprintf("Empty labels in i18n/strings.yml: %d of %d (the site shows the key instead)\n",
              nrow(missing), length(strings) * length(langs)))
  for (lang in langs) {
    keys <- missing$key[missing$lang == lang]
    if (length(keys)) cat(sprintf("  [%s] %d empty: %s%s\n", lang, length(keys),
                                  paste(utils::head(keys, 8), collapse = ", "),
                                  if (length(keys) > 8) "..." else ""))
  }
}
text_files <- c(list.files(".", pattern = "\\.qmd$", recursive = TRUE),
                list.files("_includes", pattern = "\\.md$", full.names = TRUE))
text <- unlist(lapply(text_files, brio::read_lines))
pending <- unique(unlist(regmatches(text, gregexpr("\\[PENDING TEXT: [a-z0-9-]+\\]", text))))
if (length(pending) > 0) {
  cat(sprintf("Pending text placeholders: %d IDs (see docs/textos-pendientes.md)\n", length(pending)))
}
cat("Output folder:", output_dir, "\n")

if (preview) {
  cat("Preview: open http://127.0.0.1:4321 in your browser (stop with Ctrl+C)\n")
  servr::httw(output_dir, port = 4321, browser = TRUE)
} else {
  cat("To publish: quarto publish gh-pages --no-render --no-prompt\n")
}
