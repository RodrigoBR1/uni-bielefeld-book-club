<!-- Buttons to the two Google Forms (links in data/forms.yml). Included by participate*.qmd. -->

```{ojs}
//| echo: false
// Helpers from assets/js/helpers.js (see that file)
htl = window.bbc.htl
makeT = window.bbc.makeT
reviewFormUrl = window.bbc.reviewFormUrl
ui = FileAttachment("data/ui_strings.json").json()
site = FileAttachment("data/site.json").json()
t = makeT(ui)
htl.html`<p class="bbc-buttons">
  <a class="btn btn-primary" href="${reviewFormUrl(site.forms, null)}">${t("btn-send-review")}</a>
  ${site.forms.proposal_form_url
    ? htl.html`<a class="btn btn-outline-primary" href="${site.forms.proposal_form_url}">${t("btn-propose-book")}</a>`
    : htl.html`<span class="btn btn-outline-secondary disabled">${t("btn-propose-book")}</span>`}
</p>`
```
