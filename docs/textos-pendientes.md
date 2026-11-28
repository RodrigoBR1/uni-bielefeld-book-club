# Textos pendientes

Una entrada por texto. El mantenedor escribe el texto; Claude solo deja el placeholder `[PENDING TEXT: <id>]` y estos bullets (CLAUDE.md §2.1).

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
- Debajo del texto aparecen los botones a los dos formularios (links en `data/forms.yml`).

### participate-join
- Página: Participate · Idiomas: en, es, de, tr, it.
- Propósito: cómo unirse al club.
- Bullets: contacto indirecto por email (dirección por definir, CLAUDE.md §13.2); sin link público al grupo de WhatsApp.

### data-title / data-intro
- Página: Data · Idiomas: en, es, de, tr, it.
- Propósito: título e introducción de la página sobre los datos (las secciones están más abajo, fase 6).
- Bullets: los datos vienen de la lista maestra del club + Wikidata + Google Books + DeepL; el código es abierto y se puede contribuir.

### privacy-title
- Página: Privacy · Idiomas: en, es, de, tr, it.
- Propósito: título de la página de privacidad.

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
  - Tests: `Rscript tests/run-tests.R`.

---

## Fases 3–6

### legend-asterisk
- Archivos: `_includes/legend-asterisk.<idioma>.md` (uno por idioma, se incluye en Books, Explore y Data) · Idiomas: en, es, de, tr, it.
- Propósito: leyenda corta que explica el asterisco (CLAUDE.md §4.6).
- Bullets:
  - `*` = el valor viene de una fuente automática: Wikidata o Google Books.
  - Las sinopsis traducidas con DeepL también llevan `*` (el original viene de Google Books).
  - Sin `*` = dato escrito a mano por los organizadores en la lista maestra.
  - Si un dato está mal, se puede avisar (ver Data).
- Restricciones: 1 frase; ya va seguida de un link `(*)` a la página Data.

### data-sources-title / data-sources
- Página: Data · Idiomas: en, es, de, tr, it.
- Propósito: fuentes de los datos y qué campo sale de cada una.
- Bullets:
  - Lista maestra en Google Sheets (pestaña `all_suggested_books_meetings`), curada a mano por los organizadores: única fuente sobre qué libros aparecen.
  - Wikidata (sin key, consultado en cada build): país del autor (`P27`), idioma original (`P407`), género del autor/a (`P21`).
  - Google Books (`/books/v1/volumes`, edición en inglés): sinopsis, portada, categorías, páginas, fecha, link.
  - DeepL (plan gratuito): traducción de las sinopsis en→es/de/tr/it.
  - Hoja de reviews (Google Form) con columna `approved`.
- Debajo del texto va la tabla de campos, generada desde `data/schema.yml` (no se escribe a mano).

### data-fields-title
- Página: Data · Idiomas: en, es, de, tr, it.
- Propósito: título de la sección con la tabla de campos (generada automáticamente).

### data-precedence-title / data-precedence
- Página: Data · Idiomas: en, es, de, tr, it.
- Propósito: reglas de precedencia.
- Bullets:
  - Orden: manual (lista maestra) > Wikidata > Google Books.
  - Columnas manuales que ganan sobre Wikidata: `country_ref`, `language_pub`, `author_gender`.
  - Overrides opcionales: `google_books_id`, `wikidata_id`, `description_override`.
  - `country_ref` es el país que el libro representa en el club; la ciudadanía de Wikidata es solo una aproximación.
  - Significado del `*` (ver legend-asterisk).

### data-matching-title / data-matching
- Página: Data · Idiomas: en, es, de, tr, it.
- Propósito: cómo se encuentra cada libro en las APIs.
- Bullets:
  - Google Books: `google_books_id` → ISBN → título + autor (`intitle:` + `inauthor:`, `langRestrict=en`).
  - Wikidata: `wikidata_id` → obra por título + autor → autor.
  - Si el match es dudoso o no existe: el campo queda vacío, el libro sale en el reporte del build y los organizadores llenan la columna manual.
  - Sin sinopsis confiable: se marca "sin sinopsis" (no se inventa).
  - El mismo libro en varias sesiones se une por `book_id` (código de votación `#N`).

### data-normalization-title / data-normalization
- Página: Data · Idiomas: en, es, de, tr, it.
- Propósito: normalizaciones.
- Bullets:
  - País: ISO 3166-1 alpha-2 con tabla de equivalencias (`data/lookup/countries.csv`; ej. "England" → `GB`, Imperio ruso → `RU`).
  - Idioma: ISO 639-1 (`data/lookup/languages.csv`).
  - Región: ONU M49 (África, Américas, Asia, Europa, Oceanía; `data/lookup/regions_m49.csv`, de Natural Earth).
  - Varios valores en una celda: separados por `;`.
  - Fecha de selección = `date_meeting` − intervalo medio entre juntas (≈ 1 mes).
  - Estaciones meteorológicas sobre la fecha de selección: dic–feb invierno, mar–may primavera, jun–ago verano, sep–nov otoño.
  - Decenio = año de publicación original redondeado hacia abajo (1957 → 1950).
  - Estado: seleccionado (`was_selected`), leído (seleccionado y junta pasada), propuesto (nunca seleccionado).

### data-stats-title / data-stats
- Página: Data · Idiomas: en, es, de, tr, it.
- Propósito: cómo se calcula cada estadística de Explore.
- Bullets:
  - Botón "Mostrar": Seleccionados = `was_selected` TRUE; Recomendados = nunca seleccionados; Todos.
  - Un libro con varios países/idiomas/géneros cuenta una vez en cada uno.
  - Mapa 1: número de libros por país. Mapa 2: género más frecuente por país (los libros sin género no cuentan).
  - (a) año de publicación original; (b) región ONU M49; (c) estación de la fecha de selección (solo seleccionados); (d) género del autor/a ("desconocido" si falta); (e) idioma original; (f) decenio.
  - Debajo de cada gráfico: % de valores automáticos (`*`), si hay.

### data-cache-title / data-cache
- Página: Data · Idiomas: en, es, de, tr, it.
- Propósito: caché y actualización.
- Bullets:
  - Google Books y DeepL se consultan una sola vez por libro; el resultado se guarda en `data/cache/` (en git).
  - Wikidata se consulta en cada build; la caché es respaldo.
  - Si cambia la sinopsis en inglés, solo esa se vuelve a traducir.
  - El sitio se actualiza a mano (`Rscript build.R`), sin frecuencia fija.
  - Debajo de la sección "contribute" aparece la fecha del último build (automática).

### data-limitations-title / data-limitations
- Página: Data · Idiomas: en, es, de, tr, it.
- Propósito: limitaciones conocidas.
- Bullets:
  - Categorías de Google Books muy genéricas (ej. "Fiction").
  - Huecos o errores en Wikidata (autores poco conocidos, países históricos).
  - La edición inglesa de Google Books no sirve para saber el idioma original.
  - Traducción automática de las sinopsis.
  - Mapa de baja resolución (Natural Earth 1:110m): países muy pequeños pueden no verse.

### data-licenses-title / data-licenses
- Página: Data · Idiomas: en, es, de, tr, it.
- Propósito: licencias y atribución.
- Bullets:
  - Wikidata: CC0.
  - Google Books: términos de la API de Google Books; cada sinopsis enlaza a su fuente.
  - DeepL: términos del plan gratuito.
  - Mapa: Natural Earth (dominio público).
  - Fuentes tipográficas: Literata y Source Sans 3 (SIL Open Font License, en `assets/fonts/`).
  - Librerías JS: d3, Observable Plot, Observable Inputs, htl (ISC, en `assets/js/vendor/`).

### data-contribute-title / data-contribute
- Página: Data · Idiomas: en, es, de, tr, it.
- Propósito: invitar a contribuir.
- Bullets:
  - El código es público en GitHub.
  - Reportar un dato erróneo: issue con plantilla (libro, campo, valor correcto, fuente).
  - Proponer mejoras: issue "Sugerencia" o pull request.
- Debajo del texto aparecen automáticamente los links: repo, `CONTRIBUTING.md`, las dos plantillas de issue y la fecha del último build.

### privacy-intro
- Página: Privacy · Idiomas: en, es, de, tr, it.
- Propósito: introducción. No es asesoría legal.
- Bullets: el sitio minimiza datos personales; sin analytics ni trackers; sin cookies propias.

### privacy-forms-title / privacy-forms
- Página: Privacy · Idiomas: en, es, de, tr, it.
- Propósito: qué datos se recogen con los formularios.
- Bullets:
  - Form de propuestas: estatus de quien propone, título, autor/a y datos opcionales del libro. No se publican datos de quien propone, ni como estadística.
  - Form de reviews: nombre o seudónimo (se publica), libro, nota, texto, casilla de consentimiento.
  - Solo se publican reviews aprobadas por los organizadores y con consentimiento.
  - Los datos se guardan en Google Forms / Google Sheets (cuenta de los organizadores); Google es el proveedor.

### privacy-third-parties-title / privacy-third-parties
- Página: Privacy · Idiomas: en, es, de, tr, it.
- Propósito: qué terceros carga el sitio.
- Bullets:
  - Hosting: GitHub Pages (GitHub registra IPs en sus logs).
  - Fuentes tipográficas y librerías JS: servidas desde el mismo sitio (no Google Fonts ni CDN).
  - Portadas de Google Books: pendiente decidir si se descargan al repo (fase 2) o se enlazan (en ese caso, Google recibe la IP).
  - Links a Google Forms y Google Books: solo si la persona hace clic.

### privacy-delete-title / privacy-delete
- Página: Privacy · Idiomas: en, es, de, tr, it.
- Propósito: cómo pedir que se borre una review.
- Bullets: escribir al email de contacto (por definir, CLAUDE.md §13.2) indicando la review; se borra de la hoja y desaparece en el siguiente build.

### privacy-contact-title / privacy-contact
- Página: Privacy · Idiomas: en, es, de, tr, it.
- Propósito: contacto de los responsables.
- Bullets: email de contacto (por definir). Impressum: no en v1.0 (CLAUDE.md §8).

### contributing-title / contributing-intro / contributing-wrong-data(-title) / contributing-suggestion(-title) / contributing-pr(-title)
- Archivo: `CONTRIBUTING.md` · Idioma: el que prefiera el mantenedor.
- Propósito: cómo contribuir al repo.
- Bullets:
  - Dato incorrecto → issue con la plantilla "dato-incorrecto" (libro, campo, valor correcto, fuente). Los organizadores corrigen la columna manual de la lista maestra.
  - Sugerencia → plantilla "sugerencia".
  - Pull requests: código en inglés, R + Quarto, sin npm; correr los tests (`Rscript tests/run-tests.R`); renderizar solo con `Rscript build.R`.
  - No subir secretos (`.Renviron`) ni exportaciones `.xlsx`.

### issue-data-name / issue-data-description / issue-data-book(-help) / issue-data-field / issue-data-correct-value / issue-data-source(-help)
- Archivo: `.github/ISSUE_TEMPLATE/dato-incorrecto.yml` · Idioma: el que prefiera el mantenedor (o varios en el mismo texto).
- Propósito: nombre, descripción y etiquetas de los campos de la plantilla "Dato incorrecto".
- Bullets: campos libro, campo (lista con los nombres de `data/schema.yml`), valor correcto, fuente (link opcional).
- Restricciones: etiquetas muy cortas.

### issue-suggestion-name / issue-suggestion-description / issue-suggestion-text
- Archivo: `.github/ISSUE_TEMPLATE/sugerencia.yml`.
- Propósito: nombre, descripción y etiqueta del campo de la plantilla "Sugerencia".

### readme (añadidos de las fases 3–6)
- Bullets extra para el README:
  - Links de los formularios: `data/forms.yml` (URL del form de reviews, número `entry.` de la pregunta "libro" para el link prellenado, URL del form de propuestas).
  - Lookup tables: `data/lookup/countries.csv` (agregar alias de países), `languages.csv`, `regions_m49.csv`.
  - Campos de los datos: `data/schema.yml` (también genera la tabla de la página Data).
  - Las librerías JS y las fuentes están copiadas en el repo (sin CDN) por privacidad.
  - Las páginas de reviews (`reviews/<slug>/`) se generan en cada build y no se suben a `main`.

### participate-quote-intro
- Página: Participate · Idiomas: en, es, de, tr, it.
- Propósito: presentar la cita de bienvenida (homenaje) que aparece justo debajo.
- Bullets:
  - La cita sale de `data/quotes.yml` (id `ciudad-de-piedra`): Matiah Chinaski, "CIUDAD DE PIEDRA", La Brígida Orquesta (2026).
  - Se muestra en su idioma original (español) en todas las versiones del sitio.
  - Debajo va el crédito y un link para escucharla (etiqueta `quote-source` en `i18n/strings.yml`; link en el campo `source`).
- Restricciones: 1 frase corta.
