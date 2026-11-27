// Shared helpers for the OJS pages (Books, Explore, Reviews, Participate).
// Plain JavaScript, loaded with a <script> tag (_includes/vendor-js.html).
// Everything is available as window.bbc (e.g. window.bbc.fmt).
// (Not an ES module on purpose: OJS `import` cells make Quarto fetch
// a Markdown library from a CDN, which we want to avoid.)
(function () {

// ---- Libraries (local copies, loaded by _includes/vendor-js.html) ----
// Re-exported so OJS cells use these instead of fetching them from a CDN.
const d3 = window.d3;
const Plot = window.Plot;
const Inputs = window.Inputs;
const htl = window.htl;

// ---- Language of the current page ("en", "es", "de", "tr", "it") ----
const lang = document.documentElement.lang || "en";

// ---- Interface labels (i18n/strings.yml -> data/ui_strings.json) ----
// t("results-count", {n: 12}) replaces {n} in the label.
// build.R already puts the key when a label is empty.
function makeT(strings) {
  const s = strings[lang] || strings.en || {};
  return (key, vars = {}) =>
    String(s[key] ?? key).replace(/\{(\w+)\}/g, (_, k) => vars[k] ?? "");
}

// ---- The asterisk rule (CLAUDE.md §4.6). Same rule as R/asterisk.R ----
// Values from Wikidata or Google Books (and DeepL translations of
// Google Books synopses) get "*". Values from the sheet do not.
const AUTO_SOURCES = ["wikidata", "google_books"];
const isAuto = (source) => AUTO_SOURCES.includes(source);

// Format one value of one book with its source.
// Example: fmt(book, "year_pub") -> "1955" or "1955*".
function fmt(book, field, value = book[field]) {
  if (value === null || value === undefined || value === "") return "";
  const src = book.sources ? book.sources[field] : undefined;
  return isAuto(src) ? `${value}*` : String(value);
}

// Share (0-100, rounded) of the books with a value in `field` whose value
// is automatic. null when no book has a value.
function autoShare(books, field) {
  const srcs = books.map((b) => b.sources?.[field]).filter((s) => s);
  if (srcs.length === 0) return null;
  return Math.round((100 * srcs.filter(isAuto).length) / srcs.length);
}

// ---- Names of countries and languages in the page language ----
// Uses the browser's built-in translations (no text to maintain).
const regionNames = new Intl.DisplayNames([lang], { type: "region" });
const languageNames = new Intl.DisplayNames([lang], { type: "language" });
const countryName = (code) => {
  try { return regionNames.of(code); } catch { return code; }
};
const languageName = (code) => {
  try { return languageNames.of(code); } catch { return code; }
};

// ---- Display values of a book (with asterisk when automatic) ----
function display(book, field, t) {
  const v = book[field];
  if (Array.isArray(v)) {
    const name = {
      country: countryName,
      language: languageName,
      library_languages: languageName,
      region: (r) => t(`region-${r}`),
    }[field] || ((x) => x);
    return v.map((x) => fmt(book, field, name(x))).join(", ");
  }
  return fmt(book, field, v);
}

// ---- Google Forms links ----
// Review form with the book already selected (pre-filled link), when the
// form URL and the field id are configured in data/forms.yml.
// Without a form URL, it points to the Participate page.
function reviewFormUrl(forms, book) {
  if (!forms.review_form_url) return "participate.html";
  if (!book || !forms.review_form_book_entry) return forms.review_form_url;
  const url = new URL(forms.review_form_url);
  url.searchParams.set("usp", "pp_url");
  url.searchParams.set(`entry.${forms.review_form_book_entry}`, book.title);
  return url.toString();
}

// ---- Order of the statuses in the filters ----
const statusOrder = ["proposed", "selected", "read"];

  window.bbc = {d3, Plot, Inputs, htl, lang, makeT, isAuto, fmt, autoShare, countryName, languageName, display, reviewFormUrl, statusOrder};
})();
