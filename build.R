# Single entry point to rebuild the site.
#
#   Rscript build.R            # render for publishing (links use the public URL)
#   Rscript build.R --preview  # render for local preview and open it in the browser
#
# Phase 1: it only prepares the navbar labels and renders the site.
# The data pipeline (Google Sheets, Wikidata, Google Books, DeepL) comes in phase 2.

# ---- Settings ----
site_url <- "https://rodrigobr1.github.io/uni-bielefeld-book-club"  # no trailing slash
output_dir <- "_site"

args <- commandArgs(trailingOnly = TRUE)
preview <- "--preview" %in% args

# ---- Load helper functions from R/ ----
for (f in list.files("R", pattern = "\\.R$", full.names = TRUE)) source(f)

# ---- 1. Interface labels -> navbar of each language ----
langs <- site_languages()
strings <- read_strings()
write_navbar_profiles(strings, langs)

# ---- 2. Render (only with babelquarto, never `quarto render`) ----
# For publishing, babelquarto must know the public URL (with subpath),
# otherwise the language links break online. For local preview it must
# be empty, so links work on localhost.
cat("Rendering the site in 5 languages. This takes a few minutes; the last step\n",
    "(adding the language links) prints nothing for 1-2 minutes. Please wait.\n")
babelquarto::render_website(site_url = if (preview) "" else site_url)

# ---- 3. Report ----
cat("\n==== Build report ====\n")
cat("Languages:", paste(langs, collapse = ", "), "\n")
missing <- missing_strings(strings, langs)
if (nrow(missing) > 0) {
  cat("Empty labels in i18n/strings.yml (the site shows the key instead):\n")
  for (key in unique(missing$key)) {
    cat(sprintf("  - %s [%s]\n", key, paste(missing$lang[missing$key == key], collapse = ", ")))
  }
}
qmd_text <- unlist(lapply(list.files(".", pattern = "\\.qmd$", recursive = TRUE), brio::read_lines))
pending <- unlist(regmatches(qmd_text, gregexpr("\\[PENDING TEXT: [a-z0-9-]+\\]", qmd_text)))
if (length(pending) > 0) {
  cat(sprintf("Pending text placeholders: %d IDs (see docs/textos-pendientes.md)\n", length(unique(pending))))
}
cat("Output folder:", output_dir, "\n")

if (preview) {
  cat("Preview: open http://127.0.0.1:4321 in your browser (stop with Ctrl+C)\n")
  servr::httw(output_dir, port = 4321, browser = TRUE)
} else {
  cat("To publish: quarto publish gh-pages --no-render (see README / docs/textos-pendientes.md)\n")
}
