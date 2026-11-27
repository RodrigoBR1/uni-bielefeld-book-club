<!--
  Maps and statistics (CLAUDE.md §6.3). Included by explore*.qmd.
  Every chart follows the "Show" switch at the top.
  A book with several countries/languages/genres counts once in each.
-->

```{ojs}
//| echo: false
// Helpers from assets/js/helpers.js (see that file)
d3 = window.bbc.d3
Plot = window.bbc.Plot
Inputs = window.bbc.Inputs
htl = window.bbc.htl
makeT = window.bbc.makeT
autoShare = window.bbc.autoShare
countryName = window.bbc.countryName
languageName = window.bbc.languageName
books = FileAttachment("data/books.json").json()
ui = FileAttachment("data/ui_strings.json").json()
world = FileAttachment("data/lookup/world.geojson").json()
t = makeT(ui)
```

```{ojs}
//| echo: false
viewof show = Inputs.radio(["selected", "recommended", "all"], {
  label: t("show-label"), value: "all", format: (x) => t(`show-${x}`)
})
```

```{ojs}
//| echo: false
// ---- Books after the "Show" switch ----
data = books.filter((b) => show === "all" || (show === "selected" ? b.was_selected : !b.was_selected))

// Genres of a book; books without genre are grouped as "unknown".
unknown = t("value-unknown")
genresOf = (b) => (b.genre.length ? b.genre : [unknown])

// Note under a chart: share of automatic values (*) for the fields used.
autoNote = (...fields) => {
  const parts = fields.map((f) => autoShare(data, f)).filter((p) => p !== null && p > 0);
  return parts.length ? htl.html`<p class="bbc-note">${t("auto-share", {pct: Math.max(...parts)})}</p>` : htl.html`<span></span>`;  // empty: nothing to show
}
noData = () => htl.html`<p class="bbc-muted">${t("no-data")}</p>`

// Chart width: the column width, but not more than 720px.
w = Math.min(width, 720)
```

### `{ojs} t("chart-summary")`

```{ojs}
//| echo: false
htl.html`<div class="bbc-stats">
  ${[["stat-books", data.length],
     ["stat-selected", data.filter((b) => b.was_selected).length],
     ["stat-sessions", new Set(data.flatMap((b) => b.sessions)).size],
     ["stat-countries", new Set(data.flatMap((b) => b.country)).size],
     ["stat-languages", new Set(data.flatMap((b) => b.language)).size]]
    .map(([k, v]) => htl.html`<div class="bbc-stat"><span class="bbc-stat-value">${v}</span><span>${t(k)}</span></div>`)}
</div>`
```

### `{ojs} t("chart-map-count")`

```{ojs}
//| echo: false
// Map 1: number of books per country.
countByCountry = d3.rollup(data.flatMap((b) => b.country), (v) => v.length, (c) => c)
Plot.plot({
  width: w,
  projection: "equal-earth",
  color: {type: "sqrt", scheme: "oranges", legend: true, label: t("axis-books"), unknown: "#e8e0d4"},
  marks: [
    Plot.geo(world, {
      fill: (f) => countByCountry.get(f.properties.iso2),
      stroke: "#fbf7f0", strokeWidth: 0.5,
      title: (f) => `${countryName(f.properties.iso2 ?? "") ?? f.properties.name}: ${countByCountry.get(f.properties.iso2) ?? 0}`,
      tip: true
    }),
    Plot.sphere({stroke: "#cbbfae"})
  ]
})
```

```{ojs}
//| echo: false
autoNote("country")
```

### `{ojs} t("chart-map-genre")`

```{ojs}
//| echo: false
// Map 2: most frequent genre per country (books without genre are ignored).
topGenre = new Map(d3.rollups(
    data.flatMap((b) => b.country.flatMap((c) => b.genre.map((g) => ({c, g})))),
    (v) => d3.greatest(d3.rollups(v, (x) => x.length, (d) => d.g), (d) => d[1])[0],
    (d) => d.c))
topGenre.size === 0 ? noData() : Plot.plot({
  width: w,
  projection: "equal-earth",
  color: {legend: true, label: t("legend-genre"), unknown: "#e8e0d4"},
  marks: [
    Plot.geo(world, {
      fill: (f) => topGenre.get(f.properties.iso2),
      stroke: "#fbf7f0", strokeWidth: 0.5,
      title: (f) => `${countryName(f.properties.iso2 ?? "") ?? f.properties.name}: ${topGenre.get(f.properties.iso2) ?? "–"}`,
      tip: true
    }),
    Plot.sphere({stroke: "#cbbfae"})
  ]
})
```

```{ojs}
//| echo: false
autoNote("country", "genre")
```

```{ojs}
//| echo: false
// ---- One stacked bar chart per question (a)-(f) ----
// keysOf(book) -> categories of the book (e.g. its regions);
// order: categories in the order to show (optional).
genreBars = (keysOf, order) => {
  const rows = data.flatMap((b) => keysOf(b).flatMap((k) => genresOf(b).map((g) => ({k, g}))));
  if (rows.length === 0) return noData();
  return Plot.plot({
    width: w,
    marginLeft: 110,
    x: {label: t("axis-books"), grid: true},
    y: {label: null, domain: order ? order.filter((k) => rows.some((r) => r.k === k)) : undefined},
    color: {legend: true, label: t("legend-genre")},
    marks: [
      Plot.barX(rows, Plot.groupY({x: "count"}, {y: "k", fill: "g", tip: true,
        sort: order ? undefined : {y: "-x"}})),
      Plot.ruleX([0])
    ]
  });
}
```

### `{ojs} t("chart-by-year")`

```{ojs}
//| echo: false
// (a) Year of original publication: one column per year.
yearRows = data.filter((b) => b.year_pub).flatMap((b) => genresOf(b).map((g) => ({year: b.year_pub, g})))
yearRows.length === 0 ? noData() : Plot.plot({
  width: w,
  x: {label: null, tickFormat: "d"},
  y: {label: t("axis-books"), grid: true, tickFormat: (d) => (Number.isInteger(d) ? d : "")},
  color: {legend: true, label: t("legend-genre")},
  marks: [
    // Negative insets make each one-year column a few pixels wide, so it is
    // visible on a phone even when the axis spans several centuries.
    Plot.rectY(yearRows, Plot.binX({y: "count"}, {x: "year", fill: "g", interval: 1, tip: true,
      insetLeft: -1.5, insetRight: -1.5})),
    Plot.ruleY([0])
  ]
})
```

```{ojs}
//| echo: false
autoNote("year_pub", "genre")
```

### `{ojs} t("chart-by-region")`

```{ojs}
//| echo: false
// (b) UN M49 region of the country.
genreBars((b) => b.region.map((r) => t(`region-${r}`)))
```

```{ojs}
//| echo: false
autoNote("country", "genre")
```

### `{ojs} t("chart-by-season")`

```{ojs}
//| echo: false
// (c) Season (meteorological) of the selection date: only selected books.
genreBars((b) => (b.season ? [t(`season-${b.season}`)] : []),
  ["winter", "spring", "summer", "autumn"].map((s) => t(`season-${s}`)))
```

### `{ojs} t("chart-by-gender")`

```{ojs}
//| echo: false
// (d) Gender of the author (Wikidata P21 from phase 2; "unknown" if missing).
genreBars((b) => (b.author_gender.length ? b.author_gender : [unknown]))
```

```{ojs}
//| echo: false
autoNote("author_gender", "genre")
```

### `{ojs} t("chart-by-language")`

```{ojs}
//| echo: false
// (e) Original language of the work.
genreBars((b) => b.language.map(languageName))
```

```{ojs}
//| echo: false
autoNote("language", "genre")
```

### `{ojs} t("chart-by-decade")`

```{ojs}
//| echo: false
// (f) Decade of original publication, oldest first.
genreBars((b) => (b.decade ? [`${b.decade}s`] : []),
  [...new Set(books.map((b) => b.decade).filter((d) => d))].sort(d3.ascending).map((d) => `${d}s`))
```

```{ojs}
//| echo: false
autoNote("year_pub", "genre")
```
