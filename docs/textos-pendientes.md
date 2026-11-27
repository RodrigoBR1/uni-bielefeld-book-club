# Textos pendientes

Una entrada por texto. El mantenedor escribe el texto; Claude solo deja el placeholder `[TEXTO PENDIENTE: <id>]` y estos bullets (CLAUDE.md §2.1).

Las etiquetas cortas de la interfaz (menú, botones, filtros) no van aquí: están en `i18n/strings.yml`.

---

## Fase 1

### home-title
- Página: Home (`index*.qmd`) · Idiomas: en, es, de, tr, it.
- Propósito: título de la página de inicio.
- Bullets: puede ser el nombre del club o un saludo corto.
- Restricciones: muy corto (1 línea en el celular).

### home-intro
- Página: Home · Idiomas: en, es, de, tr, it.
- Propósito: explicar en pocas líneas qué es el club.
- Bullets:
  - Club de lectura intercultural en Bielefeld.
  - Reuniones mensuales de 20–30 personas.
  - Grupo de WhatsApp de 160+ miembros.
  - Se votan los libros en WhatsApp (no en el sitio).
- Restricciones: 2–4 frases; la mayoría llega desde el celular.

### home-next-meeting
- Página: Home · Idiomas: en, es, de, tr, it.
- Propósito: fecha, hora y lugar de la próxima reunión.
- Bullets: fecha, hora, lugar (con link a mapa si se quiere), libro que se discute.
- Restricciones: se actualiza cada mes a mano.

### home-current-book
- Página: Home · Idiomas: en, es, de, tr, it.
- Propósito: presentar el libro actual.
- Bullets: título, autor/a, código de votación (`#N`), link a la Estantería.

### books-title / books-intro
- Página: Books · Idiomas: en, es, de, tr, it.
- Propósito: título e introducción de la Estantería / catálogo.
- Bullets:
  - Todos los libros propuestos y seleccionados.
  - Se puede filtrar por cualquier característica (género, país, idioma, década, estado, biblioteca…).
  - Cada libro tiene un código (`#N`) para votar en WhatsApp.
  - Los valores con `*` vienen de fuentes automáticas (ver Data).

### explore-title / explore-intro
- Página: Explore · Idiomas: en, es, de, tr, it.
- Propósito: título e introducción de mapas y estadísticas.
- Bullets: qué muestran los mapas; botón "Mostrar: Seleccionados | Recomendados | Todos"; los `*`.

### reviews-title / reviews-intro
- Página: Reviews · Idiomas: en, es, de, tr, it.
- Propósito: título e introducción del listado de reviews.
- Bullets:
  - Reviews escritas por miembros, aprobadas por los organizadores.
  - Se muestran en el idioma original (no se traducen).
  - Cómo mandar una review (botón "Mandar review").

### participate-title / participate-intro
- Página: Participate · Idiomas: en, es, de, tr, it.
- Propósito: título e introducción de cómo participar.
- Bullets: proponer un libro (form de propuestas); mandar una review (form de reviews).

### participate-join
- Página: Participate · Idiomas: en, es, de, tr, it.
- Propósito: cómo unirse al club.
- Bullets: contacto indirecto por email (dirección por definir, CLAUDE.md §13.2); sin link público al grupo de WhatsApp.

### data-title / data-intro
- Página: Data · Idiomas: en, es, de, tr, it.
- Propósito: título e introducción de la página sobre los datos. El resto de la página se detalla en la fase 6.
- Bullets: los datos vienen de la lista maestra del club + Wikidata + Google Books + DeepL; el código es abierto y se puede contribuir.

### privacy-title / privacy-draft
- Página: Privacy · Idiomas: en, es, de, tr, it.
- Propósito: título y borrador de la página de privacidad (los bullets completos se detallan en la fase 6).
- Bullets: sin analytics ni trackers; fuentes auto-hospedadas; no es asesoría legal.

### readme
- Archivo: `README.md` · Idioma: el que prefiera el mantenedor.
- Propósito: instrucciones para mantener el sitio.
- Bullets:
  - **Setup inicial:**
    - Instalar R y Quarto CLI.
    - `renv::restore()` instala los paquetes (babelquarto viene de `https://ropensci.r-universe.dev`).
    - Copiar `.Renviron.example` a `.Renviron` y llenar `GOOGLE_BOOKS_API_KEY` y `DEEPL_API_KEY` (necesarias desde la fase 2). `.Renviron` nunca se sube.
    - Auth de Google Sheets: se define en la fase 2 (CLAUDE.md §13.3).
  - **Actualizar el sitio:** `Rscript build.R` (renderiza con `babelquarto::render_website()`, nunca con `quarto render` ni `quarto preview`).
  - **Previsualizar:** `Rscript build.R --preview` (abre el sitio local con `servr::httw()`; los links de idioma funcionan en localhost).
  - **Publicar:** `Rscript build.R` y luego `quarto publish gh-pages --no-render --no-prompt`. Sube la carpeta `_site/` a la rama `gh-pages`; GitHub Pages la sirve en `https://rodrigobr1.github.io/uni-bielefeld-book-club/` en 1–2 minutos.
  - El código (rama `main`) se sube aparte con commit + push normal.
  - Cambiar nombre del sitio: `website: title` en `_quarto.yml`.
  - Cambiar colores y fuentes: `assets/theme.scss`.
  - Etiquetas del menú y botones: `i18n/strings.yml` (si falta una, el sitio muestra la clave).
  - Tests: `Rscript -e 'testthat::test_dir("tests/testthat")'`.
