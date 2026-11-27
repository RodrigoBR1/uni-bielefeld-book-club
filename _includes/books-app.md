<!--
  Bookshelf / catalogue (CLAUDE.md §6.2). Included by books*.qmd, so the
  code is the same in all languages; labels come from data/ui_strings.json.
  OJS = Observable JavaScript: each cell recalculates by itself when a
  filter it uses changes (like a reactive Shiny app, but in the browser).
-->

```{ojs}
//| echo: false
// Helpers from assets/js/helpers.js (see that file)
d3 = window.bbc.d3
Inputs = window.bbc.Inputs
htl = window.bbc.htl
makeT = window.bbc.makeT
fmt = window.bbc.fmt
display = window.bbc.display
reviewFormUrl = window.bbc.reviewFormUrl
statusOrder = window.bbc.statusOrder
lang = window.bbc.lang
countryName = window.bbc.countryName
languageName = window.bbc.languageName
books = FileAttachment("data/books.json").json()
ui = FileAttachment("data/ui_strings.json").json()
site = FileAttachment("data/site.json").json()
t = makeT(ui)
```

```{ojs}
//| echo: false
// ---- Filter options ----
ALL = "__all__"
// Distinct values of a field (fields with several values are flattened).
values = (field) => [...new Set(books.flatMap((b) => [b[field]].flat().filter((v) => v !== null && v !== undefined)))]
// Library: languages in the uni library + the three TRUE/FALSE columns.
libraryOf = (b) => [...b.library_languages,
  ...(b.library_en ? ["en"] : []), ...(b.library_de ? ["de"] : []), ...(b.library_original ? ["original"] : [])]
select = (label, options, format) => Inputs.select([ALL, ...options], {
  label, format: (x) => (x === ALL ? t("filter-all") : format(x))
})
byName = (f) => (a, b) => d3.ascending(f(a), f(b))
```

```{ojs}
//| echo: false
viewof q = Inputs.text({label: t("filter-search"), type: "search"})
viewof candidates = Inputs.toggle({label: t("filter-candidates")})
```

```{ojs}
//| echo: false
// The other filters go in a block that opens on tap, so on a phone the
// books are visible without scrolling past ten menus.
viewof f = {
  const form = Inputs.form({
    status: select(t("filter-status"), statusOrder, (s) => t(`status-${s}`)),
    genre: select(t("filter-genre"), values("genre").sort(d3.ascending), (g) => g),
    country: select(t("filter-country"), values("country").sort(byName(countryName)), countryName),
    region: select(t("filter-region"), values("region").sort(byName((r) => t(`region-${r}`))), (r) => t(`region-${r}`)),
    language: select(t("filter-language"), values("language").sort(byName(languageName)), languageName),
    decade: select(t("filter-decade"), values("decade").sort(d3.ascending), (d) => `${d}s`),
    session: select(t("filter-session"), values("sessions").sort(d3.ascending), (s) => `${s}`),
    library: select(t("filter-library"), [...new Set(books.flatMap(libraryOf))],
      (l) => (l === "original" ? t("library-original") : languageName(l)))
  });
  const box = htl.html`<details class="bbc-more-filters"><summary>${t("filter-more")}</summary>
    <div class="bbc-filters">${form}</div></details>`;
  // The block's value is the form's value; "input" events bubble up from the form.
  Object.defineProperty(box, "value", {get: () => form.value});
  return box;
}
```

```{ojs}
//| echo: false
// ---- Apply the filters ----
has = (v, wanted) => wanted === ALL || [v].flat().includes(wanted)
filtered = books.filter((b) =>
  (!q || `${b.title} ${b.author ?? ""}`.toLowerCase().includes(q.toLowerCase())) &&
  has(b.status, f.status) && has(b.genre, f.genre) && has(b.country, f.country) &&
  has(b.region, f.region) && has(b.language, f.language) && has(b.decade, f.decade) &&
  has(b.sessions, f.session) && has(libraryOf(b), f.library) &&
  (!candidates || b.candidate))
```

```{ojs}
//| echo: false
// ---- Book cards ----
row = (label, value) => value ? htl.html`<div><dt>${label}</dt><dd>${value}</dd></div>` : ""

card = (b) => {
  const synopsis = b[`description_${lang}`] ?? b.description_en;
  const library = libraryOf(b).map((l) => (l === "original" ? t("library-original") : languageName(l))).join(", ");
  return htl.html`<article class="bbc-card bbc-status-${b.status}">
    ${b.cover ? htl.html`<img class="bbc-cover" src="${b.cover}" alt="" loading="lazy">` : ""}
    <div class="bbc-card-body">
      <div class="bbc-card-top">
        <span class="bbc-code" title="${t("field-code")}">${b.code}</span>
        <span class="bbc-badge">${t(`status-${b.status}`)}</span>
        ${b.candidate ? htl.html`<span class="bbc-badge bbc-badge-candidate">${t("label-candidate")}</span>` : ""}
      </div>
      <h3 class="bbc-title">${fmt(b, "title")}</h3>
      <p class="bbc-author">${fmt(b, "author")}</p>
      <dl class="bbc-fields">
        ${row(t("field-country"), display(b, "country", t))}
        ${row(t("field-language"), display(b, "language", t))}
        ${row(t("field-year"), fmt(b, "year_pub"))}
        ${row(t("field-genre"), display(b, "genre", t))}
        ${row(t("field-library"), library)}
        ${row(t("field-sessions"), b.sessions.join(", "))}
      </dl>
      <details class="bbc-synopsis">
        <summary>${t("synopsis-toggle")}</summary>
        ${synopsis
          ? htl.html`<p>${fmt(b, "description", synopsis)}</p>
                     ${b.info_link ? htl.html`<a href="${b.info_link}" rel="noopener">${t("synopsis-source")}</a>` : ""}`
          : htl.html`<p class="bbc-muted">${t("synopsis-missing")}</p>`}
      </details>
      ${b.was_selected
        ? htl.html`<a class="btn btn-primary btn-sm" href="${reviewFormUrl(site.forms, b)}">${t("btn-send-review")}</a>`
        : ""}
    </div>
  </article>`;
}

htl.html`<p class="bbc-count">${t("results-count", {n: filtered.length})}</p>
<div class="bbc-cards">${filtered.map(card)}</div>`
```
