# Book Club Bielefeld — sitio web v1.0

Instrucciones del proyecto para Claude Code. Léelas completas antes de cada sesión de trabajo.

## 1. Objetivo

Sitio web estático y gratuito para un club de lectura de Bielefeld (reuniones mensuales de 20–30 personas; grupo de WhatsApp de 160+ miembros). El sitio sirve para:

1. Publicar la info del grupo (qué es, próxima reunión, libro actual, cómo participar).
2. Permitir que los miembros **manden reviews** de los libros seleccionados y mostrar las que aprueben los organizadores.
3. Visualizar de forma amigable los libros propuestos y seleccionados (sinopsis, portada, género, país del autor, idioma original), con mapas y estadísticas, para que la gente los explore y luego vote en el grupo de WhatsApp.

La votación **no** ocurre en el sitio: el sitio solo facilita votar en WhatsApp. En la v1.0 **no hay comentarios** en el sitio.

## 2. Restricciones y principios

- **Costo cero.** Todo debe funcionar con planes gratuitos. Si algo puede generar costo, avisar antes.
- **Lo mantiene una sola persona que programa en R** (y algo de Python). Preferir R y el ecosistema Quarto. No introducir npm, frameworks JS ni build tools externos sin preguntar. El JavaScript permitido es el que Quarto ya trae (OJS) o el que viene dentro de htmlwidgets de R.
- **Simplicidad antes que features.** Si hay dos formas de hacer algo, elegir la que sea más fácil de entender y mantener en 6 meses.
- **Actualización manual:** un solo comando local reconstruye y deja listo para publicar. No hay GitHub Actions en v1.0.
- **Mobile first:** la mayoría llega desde un link en WhatsApp, en el celular.
- **El repo es público** (requisito de GitHub Pages gratis). Nada privado en el repo: ni secretos ni datos personales que no se vayan a publicar.
- **Los textos los escribe el mantenedor.** Ver §2.1.
- **Trabaja solo dentro de la carpeta del repo.** No leas carpetas vecinas ni superiores. Si falta contexto, pídelo.
- **Este archivo es la única fuente de instrucciones y decisiones.** Cuando se tome una decisión nueva, actualiza este archivo en vez de crear otro.

### 2.1 Textos escritos: solo bullets, nunca prosa

Todos los textos del sitio y del repo los escribe el mantenedor, en todos los idiomas. **No redactes prosa** para:
- páginas (Home, Participate, Data, Privacy, Reviews, etc.);
- leyendas y notas explicativas (incluida la del asterisco, §4.6);
- textos de los formularios;
- README, `CONTRIBUTING.md` y plantillas de issue;
- traducciones de textos fijos a es/de/tr/it.

En su lugar:
1. Deja en cada lugar un **placeholder visible** con un ID, ej. `[PENDING TEXT: home-intro]`, para que el sitio renderice igual y se note qué falta.
2. Mantén un archivo `docs/textos-pendientes.md` con una entrada por texto:
   - ID, página e idioma(s).
   - Propósito del texto (qué tiene que lograr).
   - **Bullets con la información relevante que hay que incorporar** (ej. fuentes de datos, pasos importantes del pipeline, reglas de precedencia, límites de las APIs, cifras, links).
   - Restricciones si las hay (largo aproximado, si debe caber en el celular).
3. Las etiquetas cortas de la interfaz (botones, filtros, ejes, tooltips) van en un archivo de strings, ej. `i18n/strings.yml`, con una clave por etiqueta y los valores vacíos para que el mantenedor los llene. Junto a cada clave, una nota corta de qué debe decir. Si falta un valor, el build muestra la clave y lo lista en el reporte.
4. Cuando una fase agregue o cambie textos pendientes, avísale al mantenedor en tu resumen de la fase qué IDs son nuevos.

Excepciones: los comentarios de código, los mensajes del reporte del build y la tabla de campos de la página Data generada desde `data/schema.yml` (son datos, no prosa). DeepL se usa **solo** para las sinopsis.

## 3. Stack

| Pieza | Herramienta | Notas |
|---|---|---|
| Sitio | Quarto website + `{babelquarto}` | Idioma principal `en`; idiomas adicionales `es`, `de`, `tr`, `it`, con selector de idioma. |
| Hosting | GitHub Pages, `https://rodrigobr1.github.io/uni-bielefeld-book-club/` (repo `RodrigoBR1/uni-bielefeld-book-club`) | Se sirve desde un **subpath**. Leer la vignette de babelquarto "Local rendering and publishing to subpath-based sites" antes de configurar el deploy. |
| Datos de libros | Google Sheets (lista maestra curada por los organizadores), leído con `{googlesheets4}` | Autenticación local con la cuenta del mantenedor. |
| Datos de autores y obras | Wikidata (API/SPARQL pública, sin key) | País del autor, idioma original de la obra y género del autor/a. Ver §4.2. User-Agent: nombre del proyecto + URL del repo (sin email). |
| Sinopsis, portada, metadatos | Google Books API (`/books/v1/volumes`) | API key gratis en `.Renviron` como `GOOGLE_BOOKS_API_KEY`. Si no está disponible, dale al usuario instrucciones para definir la variable de entorno. Cuota por defecto aprox. 1.000 consultas/día: cachear siempre. |
| Traducción de sinopsis | DeepL API (plan gratuito) | Key en `.Renviron` como `DEEPL_API_KEY`. En→es/de/tr/it. El límite gratuito es de caracteres (y en cuentas nuevas puede ser un total que no se reinicia): **traducir cada texto una sola vez y cachear**. |
| Formularios | Google Forms (2) | Propuestas de libros y reviews. Cada uno escribe en su propia hoja. |
| Visualizaciones | Ver §6 | |

Notas de babelquarto:
- Renderizar con `babelquarto::render_website()`, **no** con `quarto render` ni `quarto preview`. Para previsualizar, usar `servr::httw()` sobre la carpeta de salida.
- babelquarto no traduce contenido: los textos fijos de cada página en es/de/tr/it se escriben en archivos `*.es.qmd`, `*.de.qmd`, `*.tr.qmd` y `*.it.qmd`. Crea los archivos con la estructura y los placeholders; el texto lo escribe el mantenedor (§2.1).
- Verificar cómo se comporta babelquarto cuando falta un archivo de traducción (relevante para las reviews, §5).

## 4. Datos

### 4.1 Fuentes

1. **Lista maestra de libros** (Google Sheet existente, curado a mano). Es la única fuente de verdad sobre qué libros aparecen en el sitio. Estructura y mapeo en §4.7. Muestra sin columna `notes`: `tests/testthat/fixtures/master_list_sample.csv` (los `.xlsx` no se suben al repo).
2. **Hoja de propuestas** (respuestas del Google Form de propuestas). Es bruta: los organizadores pasan a mano a la lista maestra lo que corresponda. El pipeline **no** la publica directamente.
3. **Hoja de reviews** (respuestas del Google Form de reviews) con una columna `approved` que marcan los organizadores. Solo se publican las filas con `approved = TRUE`.

### 4.2 Wikidata + columnas manuales (la manual manda)

Tres campos se buscan en Wikidata y cada uno tiene una columna manual en la lista maestra. **Si la columna manual tiene valor, gana siempre sobre Wikidata.**

| Campo | Wikidata | Columna manual |
|---|---|---|
| País del autor | ciudadanía del autor (`P27`) | `country_ref` |
| Idioma original de la obra | idioma de la obra (`P407`) | `language_pub` |
| Género del autor/a | sexo o género (`P21`) | `author_gender` |

- Formatos: país en ISO 3166-1 alpha-2 (`AR`, `DE`) e idioma en ISO 639-1 (`es`, `de`). Si la hoja usa nombres en texto libre, normalizar en el pipeline con una tabla de equivalencias versionada en el repo.
- Género del autor/a: usar todos los valores que trae Wikidata (no solo masculino/femenino) y mostrar "desconocido" cuando falta.
- Wikidata se consulta **en cada build** para tener los datos al día (no tiene cuota estricta, pero hay que identificarse con un User-Agent y no saturar). La caché sirve de respaldo si Wikidata falla.
- Match: libro → obra en Wikidata (título + autor) → autor. Si el match es ambiguo o no existe, dejar vacío y listarlo en el reporte del build para que los organizadores llenen la columna manual. Columna opcional `wikidata_id` para forzar el match.
- `country_ref` es el país que el libro **representa en el club**; la ciudadanía de Wikidata es solo una aproximación (con `*`) cuando la columna está vacía.
- Si el autor tiene varias ciudadanías, se usan **todas**, separadas por `;`.
- Tabla de equivalencias versionada para países (texto libre y países históricos de Wikidata, ej. Imperio ruso → `RU`) e idiomas.
- `language_pub` lo mantiene el mantenedor a mano (es parte del ejercicio del club).

Columnas de override sugeridas (opcionales):
- `google_books_id`: para forzar el match correcto cuando la búsqueda falla.
- `wikidata_id`: ídem para Wikidata.
- `description_override`: para reemplazar una sinopsis mala o vacía.

### 4.3 Enriquecimiento con Google Books

- Buscar siempre la **edición en inglés** (todos los libros tienen una). Prioridad: `google_books_id` → ISBN → `intitle:` + `inauthor:` con `langRestrict=en`.
- Campos a extraer: `description`, portada (`imageLinks`, preferir https), `categories`, `pageCount`, `publishedDate`, `infoLink`.
- Si Wikidata no trae el idioma original, se puede usar Google Books como segunda fuente solo si es confiable (la edición inglesa casi siempre dice `en`, que no es el idioma original). Ante la duda, dejar vacío.
- La sinopsis se muestra en inglés en la versión `en` y traducida con DeepL en es/de/tr/it.
- Cada sinopsis lleva un link a su fuente (Google Books).
- Si no hay match confiable o no hay sinopsis, no inventar: marcar el libro como "sin sinopsis" y listarlo en el reporte del build.

### 4.4 Caché (obligatorio)

- `data/cache/google_books.json`, indexado por `book_id`.
- `data/cache/wikidata.json`, indexado por `book_id` (respaldo; se refresca en cada build).
- `data/cache/translations.json`, indexado por `book_id` + `lang` + hash del texto fuente (si cambia la sinopsis en inglés, se retraduce solo esa).
- Google Books y DeepL nunca se vuelven a consultar si el dato está en caché, salvo con un flag explícito (`--refresh`).
- La caché se versiona en git: así el sitio se reconstruye sin gastar cuota.

### 4.5 Salida

- `data/books.json`: un objeto por libro con todos los campos ya normalizados (incluye `description_en/es/de/tr/it`, país, región, idioma original, género del autor/a, género literario, año de publicación, fecha de selección y estado). Es lo único que leen las visualizaciones.
- **Cada campo guarda su fuente** (`manual`, `wikidata` o `google_books`), por ejemplo en un objeto `sources` por libro. Se usa para el asterisco de §4.6 y para el reporte del build.
- Cada libro tiene un **código corto y estable** (ej. `#12`) para votar en WhatsApp.

### 4.6 Marcar datos automáticos con *

- **Todo valor que venga de Wikidata o Google Books se muestra con un asterisco (`*`)** en cualquier parte del sitio: tarjetas, sinopsis, tooltips, tablas, leyendas y filtros (ej. título, nombre del autor, país, idioma original, género del autor/a, año, sinopsis).
- Si el valor viene de una columna manual (incluidos los overrides), **no** lleva asterisco.
- Las sinopsis traducidas con DeepL llevan asterisco porque el original viene de Google Books.
- En cada página con datos aparece una leyenda corta en los 5 idiomas que explica el asterisco y enlaza a la página Data. El texto lo escribe el mantenedor (§2.1): deja el placeholder y los bullets de lo que debe decir.
- En los gráficos agregados (mapas y estadísticas), la leyenda indica cuántos de los valores usados son automáticos, si es posible (ej. "62 % de los países vienen de Wikidata*").
- Implementarlo en un solo helper (R y/o OJS), no repetido en cada página.

### 4.7 Estructura de la lista maestra

Pestaña `all_suggested_books_meetings`. Una fila = un libro propuesto en una sesión; un libro puede repetirse en varias sesiones.

| Columna | Uso |
|---|---|
| `session` | Número de la junta en que se propuso/votó. |
| `book_id` (nueva, manual) | Número estable que se repite en todas las filas del mismo libro. Es el código de votación (`#12`). |
| `title`, `author` | Manuales, sin `*`. |
| `country_ref` | País que el libro representa en el club. Manual, gana sobre Wikidata `P27`. |
| `language_pub` | Idioma de la publicación original. Manual (texto libre → ISO 639-1). |
| `year_pub` | Año de publicación **original**. |
| `was_selected` | TRUE si el libro fue seleccionado alguna vez (incluye los ya leídos). |
| `date_meeting` | Fecha de la junta. Fecha de selección = `date_meeting` − intervalo medio entre juntas (mismo cálculo que la pestaña `summary`, ≈ 1 mes). |
| `genre` (nueva, manual) | Género literario. Respaldo: `categories` de Google Books (con `*`). |
| `in_uni_bibliothek_lan` (nueva, manual) | Idiomas en que el libro está en la biblioteca de la uni, ISO 639-1 separados por `;` (ej. `en;de`). Se publica. |
| `in_uni_bibliothek_EN/DE/ORIGINAL` | Se publican (decisión abierta §13: ¿las reemplaza `in_uni_bibliothek_lan`?). |
| `notes` | **No se publica** ni se sube al repo. |

- **Varios valores:** separador `;` en toda columna que pueda tener más de un valor (`country_ref`, `language_pub`, `genre`, `in_uni_bibliothek_lan`…).
- **Estado:** seleccionado = `was_selected` TRUE; leído = seleccionado con `date_meeting` pasada; propuesto/recomendado = nunca seleccionado. Candidatos actuales = libros de la sesión más reciente sin seleccionar.
- **Sesión en curso** (ej. la 14): filas incompletas son normales. El build avisa y sigue; solo se detiene si falta `book_id` o `title`.
- Pestaña `summary`: fuente de estadísticas generales para la sección de descriptivos de Explore.
- **Datos erróneos conocidos** (el mantenedor los corrige; el pipeline los ignora y los lista en el reporte; sirven como casos de test): fecha de "Ways of going home" (2026-12-08); "The Dangers of Smoking in Bed" seleccionado sin fecha; títulos duplicados con distinta grafía ("The passion according to GH", "The Master and Margarita"); "England" vs "United Kingdom"; nombres y títulos con errores de tipeo.

## 5. Formularios y reviews

### Form de propuestas
Campos:
- Estatus de quien propone: estudiante o trabajador/a en Bielefeld · externo/a en Bielefeld · miembro honorario · otro (especificar).
- Título recomendado.
- Autor/a.
- Opcionales: país del autor, año de publicación, idioma original, información adicional.

Los datos de quien propone no se publican, ni siquiera como estadísticas agregadas por estatus.

### Form de reviews ("Mandar review")
Campos (confirmados): nombre o seudónimo (se publica) · libro (lista desplegable de libros seleccionados) · nota 1–5 (5 = máximo), que en el sitio se muestra con íconos de libro 📚 en vez de estrellas · texto de la review · casilla "acepto que se publique".

El botón **"Mandar review"** debe estar visible en: el listado de reviews, cada página de review, cada tarjeta de libro seleccionado en la estantería y la página Participate. Si es posible, el link abre el form con el libro ya preseleccionado (Google Forms permite links prellenados).

### Publicación de reviews
- El pipeline genera una página por review aprobada (`reviews/<slug>/index.qmd`), con autor/seudónimo, libro, nota, fecha y texto. Sin comentarios.
- Las reviews **no se traducen**: se muestran en el idioma en que se escribieron, en todas las versiones del sitio (verificar la mejor forma de hacerlo con babelquarto).
- El slug de cada review es estable (no cambia al re-renderizar).

## 6. Estructura del sitio (v1.0)

Navbar (en todos los idiomas):

1. **Home:** qué es el club, próxima reunión, libro actual.
2. **Books (Estantería):** tarjetas con portada, título, autor, código de votación, sinopsis desplegable y estado (propuesto/seleccionado/leído). Disponibilidad en la biblioteca de la uni (idiomas). **Catálogo de todos los títulos filtrable por cualquier característica del dataset** (género, país, región, idioma original, década, estado, sesión, biblioteca…), para responder preguntas como "¿qué libros de terror se han recomendado?" o "¿qué libros de Portugal?". **No** hay botón "Copiar lista para WhatsApp".
3. **Explore (mapas y estadísticas):**
   1. Mapa de frecuencia de libros recomendados según país del autor.
   2. Mapa de géneros literarios predominantes según país del autor leído.
   3. Estadísticas descriptivas del género literario:
      - (a) por año;
      - (b) por región;
      - (c) por estación del año (en Bielefeld) en que fue seleccionado;
      - (d) por género del autor/a (Wikidata, actualizado en cada build);
      - (e) por idioma original de publicación (Wikidata o Google Books, ver §4.3);
      - (f) por quinquenio (5 años) o decenio (10 años) en que fue publicado.
   4. Todas las estadísticas se pueden filtrar con un botón: **"Mostrar: Seleccionados | Recomendados | Todos"** (Seleccionados = `was_selected` TRUE; Recomendados = nunca seleccionados; Todos = ambos).
   5. Descriptivos generales tomados de la pestaña `summary`.
   - Definiciones: (a) año = año de publicación original; (b) regiones ONU M49 (tabla en el repo); (c) estaciones meteorológicas (dic–feb invierno, mar–may primavera, jun–ago verano, sep–nov otoño) sobre la fecha de selección; (f) decenio.
4. **Reviews:** listado de reviews (filtrable por libro), página individual de cada review y botón "Mandar review".
5. **Participate:** links/embeds a los dos formularios y cómo unirse al club: **contacto indirecto por email** (dirección por definir), sin link público al grupo de WhatsApp.
6. **Data (sobre los datos):** página que declara todas las especificaciones del pipeline de datos, en los 5 idiomas. Tú entregas la tabla de campos generada y los bullets de cada punto; el mantenedor escribe el texto (§2.1). Debe cubrir:
   - Fuentes (Google Sheets, Wikidata, Google Books, DeepL) y qué campo sale de cada una, con las propiedades de Wikidata usadas (`P27`, `P407`, `P21`).
   - Reglas de precedencia (manual > Wikidata > Google Books) y significado del asterisco (§4.6).
   - Cómo se hace el match de libros (ISBN, título + autor, IDs forzados) y qué pasa cuando falla.
   - Normalizaciones (ISO de país e idioma, regiones, estaciones, quinquenios/decenios) y cómo se calcula cada estadística de Explore.
   - Caché, frecuencia de actualización y fecha del último build.
   - Limitaciones conocidas (ej. categorías de Google genéricas, huecos en Wikidata, traducción automática).
   - Licencias y atribución (Wikidata CC0, términos de Google Books y DeepL).
   - **Link al repositorio de GitHub** con una invitación a contribuir: reportar un dato erróneo (issue con plantilla), proponer mejoras o mandar un pull request.
   - Para que no se desactualice, la tabla de campos se genera desde un único archivo de especificación (ej. `data/schema.yml`), que también usa la validación del pipeline.
7. **Privacy:** ver §8.

Tecnología de las visualizaciones (recomendación; puedes proponer otra justificando):
- Estantería y estadísticas: OJS + Observable Plot, que leen `books.json` y permiten filtros reactivos (incluido el botón "Mostrar") sin servidor.
- Mapas: Observable Plot con un GeoJSON/TopoJSON mundial liviano incluido en el repo (o `{leaflet}` si se justifica).
- Los textos de la interfaz de cada visualización (filtros, leyendas, tooltips) deben salir en el idioma de la página.
- Las estadísticas deben leerse bien en el celular: preferir pocos gráficos claros (barras apiladas o small multiples) antes que tablas grandes.

## 7. Diseño

- Aún no hay nombre definitivo, logo ni colores. Usar el placeholder **"Bielefeld Book Club"**, configurable en un solo lugar.
- Estilo neutro, cálido y legible (temática de libros), buen contraste, tipografía cómoda para leer en el celular.
- Fuentes **auto-hospedadas** en el repo, no Google Fonts por CDN (ver §8).
- Que sea fácil cambiar colores y tipografía después (variables SCSS en un solo archivo).

## 8. Privacidad (Alemania / RGPD)

El sitio lo usan personas en Alemania; minimizar datos personales y terceros:
- No usar analytics ni trackers en v1.0.
- Fuentes auto-hospedadas; portadas de Google Books: evaluar descargarlas y servirlas desde el repo en vez de enlazarlas.
- Página **Privacy**: entrega los bullets de lo que debe cubrir (qué datos se recogen con Google Forms, para qué, dónde se guardan, qué terceros carga el sitio, cómo pedir que se borre una review). El texto lo escribe el mantenedor (§2.1). No es asesoría legal.
- **Impressum:** no se hace en v1.0 (no hay referencia). Nota para el futuro: si se agrega, usar dirección c/o Universität Bielefeld y enlazarlo desde el footer.
- El form de reviews incluye un checkbox de consentimiento de publicación.

## 9. Flujo de actualización (manual)

Un único punto de entrada, ej. `Rscript build.R`, que:
1. Lee las hojas de Google (lista maestra y reviews).
2. Valida los datos (columnas obligatorias, códigos de país/idioma, fechas, duplicados) y se detiene con un mensaje claro si hay errores.
3. Consulta Wikidata (siempre) y completa en caché lo que falte de Google Books y DeepL.
4. Aplica las columnas manuales por encima de Wikidata y Google Books.
5. Escribe `data/books.json` y genera/actualiza las páginas de reviews aprobadas.
6. Renderiza con `babelquarto::render_website()`.
7. Imprime un reporte: libros nuevos, libros sin sinopsis o con match dudoso (Google Books o Wikidata), campos vacíos que conviene llenar a mano, reviews publicadas y caracteres de DeepL usados.

Publicar = commit + push (documentar el paso exacto en el README según el método de deploy elegido).

## 10. Convenciones

- Código y comentarios en inglés. Los bullets de `docs/textos-pendientes.md` y los resúmenes de cada fase, en español.
- R con `{renv}`. Funciones chicas en `R/`, scripts de entrada en la raíz. Tests con `{testthat}` para la lógica del pipeline (matching, caché, precedencia manual > Wikidata, normalización, validación, cálculo de estación y quinquenio/decenio).
- Secretos solo en `.Renviron` (en `.gitignore`); incluir `.Renviron.example`.
- Respetar cuotas: throttling y reintentos con backoff en las llamadas a las APIs (`{httr2}`).
- Antes de agregar una dependencia fuera de R/Quarto, preguntar.
- El repo incluye un `CONTRIBUTING.md` y plantillas de issue: "Dato incorrecto" (campos: libro, campo, valor correcto, fuente) y "Sugerencia". Tú creas la estructura y los campos; los textos los escribe el mantenedor (§2.1).
- Trabajar por fases con hitos verificables; mostrar el resultado de cada fase antes de seguir.

## 11. Fuera de alcance en v1.0

Comentarios en el sitio · red de conexiones · Sankey de idiomas/géneros, propuestos → seleccionados · GitHub Actions / builds automáticos · dominio propio · logo e identidad visual · traducción de reviews · cuentas de usuario · votación en el sitio · analytics.

## 12. Definición de "terminado" (v1.0)

- [ ] El sitio está publicado en GitHub Pages bajo el subpath y funciona en los 5 idiomas con selector.
- [ ] `build.R` corre de principio a fin desde cero (con la caché versionada) sin errores.
- [ ] La estantería muestra todos los libros de la lista maestra, con el catálogo filtrable por cualquier característica.
- [ ] Los mapas y las estadísticas de §6.3 muestran los datos correctos, responden al botón "Mostrar" y son usables en el celular.
- [ ] Las reviews aprobadas se publican y el botón "Mandar review" está en todos los lugares de §5.
- [ ] Todo valor de Wikidata o Google Books aparece con `*` y la leyenda correspondiente; los valores manuales no lo llevan.
- [ ] La página Data describe el pipeline completo, se genera desde `data/schema.yml` y enlaza al repo de GitHub, a `CONTRIBUTING.md` y a las plantillas de issue.
- [ ] Están los dos formularios enlazados y la página Privacy en borrador.
- [ ] Pasan los tests del pipeline.
- [ ] `docs/textos-pendientes.md` tiene los bullets de todos los textos (incluido el README: setup inicial con keys y auth de Google, cómo actualizar y cómo publicar), y `i18n/strings.yml` tiene todas las claves de la interfaz.
- [ ] No hay prosa redactada por Claude en el sitio ni en el repo (salvo las excepciones de §2.1).

## 13. Decisiones abiertas (preguntar al mantenedor antes de implementarlas)

1. ¿`in_uni_bibliothek_lan` reemplaza a `in_uni_bibliothek_EN/DE/ORIGINAL`?
2. Email de contacto para unirse al club.
3. Acceso al Google Sheet desde el pipeline (OAuth local, o compartir "cualquiera con el link puede ver" + `gs4_deauth()`; en ese caso mover `notes` fuera de la hoja).

## 14. Plan por fases

Cada fase termina con un hito verificable. Al terminar, mostrar cómo verificarla (resumen en español) y esperar la confirmación del mantenedor antes de seguir. Explicar brevemente lo que no sea R.

1. **Esqueleto y deploy:** Quarto + babelquarto (en/es/de/tr/it), `{renv}`, SCSS, fuentes locales, páginas con placeholders y deploy a GitHub Pages bajo el subpath. Hito: el sitio abre en el celular y cambia de idioma.
2. **Pipeline:** `build.R` (Sheet → validación → Wikidata → Google Books → DeepL → caché → `books.json`), `data/schema.yml`, tablas de equivalencias ISO/M49, tests. Hito: el build termina con reporte y los tests pasan.
3. **Estantería y catálogo filtrable** (§6.2). Hito: filtrar en el celular responde preguntas tipo "libros de terror".
4. **Explore:** mapas, estadísticas (a)–(f), descriptivos de `summary`, botón "Mostrar". Hito: cifras coinciden con la hoja.
5. **Reviews y formularios:** páginas de reviews aprobadas, botón "Mandar review" con libro preseleccionado. Hito: una review de prueba aparece publicada.
6. **Cierre:** Data, Privacy, CONTRIBUTING, plantillas de issue, `textos-pendientes.md` y `strings.yml` completos. Hito: checklist de §12.

## 15. Decisiones técnicas tomadas (fase 1)

- **Deploy:** rama `gh-pages`. Publicar = `Rscript build.R` + `quarto publish gh-pages --no-render --no-prompt` (sube `_site/` a `gh-pages`; GitHub Pages la sirve sola, sin GitHub Actions del repo). El código va a `main` con commit + push normal. `docs/` queda para documentos del mantenedor.
- **URL con subpath:** `build.R` pasa `site_url` (sin `/` final) a `babelquarto::render_website()`; con `--preview` pasa `""` para que los links de idioma funcionen en localhost.
- **Menú por idioma:** `build.R` genera `_quarto-<idioma>.yml` desde `i18n/strings.yml` + `R/navbar.R` (no editar esos archivos a mano).
- **babelquarto, traducción faltante:** si una página no tiene `*.<idioma>.qmd`, no existe en ese idioma (404 desde el menú) y el selector oculta ese idioma. Por eso las reviews se escriben una vez por idioma con el mismo texto.
- **Turco:** Quarto trae `_language-tr.yml` (le faltan 5 claves menores, que salen en inglés).
- **Tema:** `cosmo` + `assets/theme.scss`; `$web-font-path: false` evita que cosmo cargue Google Fonts.
- **Placeholders en inglés:** formato `[PENDING TEXT: <id>]` (decisión del mantenedor). Los bullets de `docs/textos-pendientes.md` siguen en español.

## 16. Decisiones técnicas tomadas (fases 3–6, rama de trabajo)

- **Sin APIs por ahora:** `build.R` lee `tests/testthat/fixtures/master_list_sample.csv` y `reviews_sample.csv`. Sin columna `book_id`, asigna ids **provisionales** por título y lo avisa en el reporte. La fase 2 reemplaza esto por Google Sheets + Wikidata + Google Books + DeepL.
- **Sin CDN:** el OJS de Quarto baja Plot/Inputs/d3/marked de `cdn.jsdelivr.net`. Se usan copias locales (`assets/js/vendor/`) cargadas con `_includes/vendor-js.html`, y `assets/js/helpers.js` es un script clásico (`window.bbc`), no un módulo: las celdas OJS `import` hacen que Quarto baje `marked` del CDN.
- **Código OJS compartido:** `_includes/*-app.md` (babelquarto borra los `.qmd` de otros idiomas, pero no los `.md`). Leyenda del asterisco: `_includes/legend-asterisk.<idioma>.md`.
- **Nombres de países e idiomas:** `Intl.DisplayNames` del navegador (sin textos que mantener). Regiones y estaciones: claves en `i18n/strings.yml`.
- **Mapa:** Natural Earth 1:110m simplificado (`data/lookup/world.geojson`, dominio público). Regiones ONU M49 desde la misma fuente (`data/lookup/regions_m49.csv`).
- **Formularios:** URLs en `data/forms.yml`; sin URL, los botones "Mandar review" llevan a Participate.
- **Reviews:** solo `approved` y `consent` TRUE; slug = título + hash CRC32 de fecha y nombre; páginas en `reviews/<slug>/` (generadas, fuera de git); texto escapado (sin Markdown/HTML de los miembros).

## 17. Citas sobre la lectura (nuevo, uso en el sitio por definir)

- Base de citas en `data/quotes.yml` (una entrada por cita: `id`, `text`, `author`, `work`, `creator`, `type`, `year`, `language`, `source`). La cura el mantenedor.
- **Uso:** la cita `ciudad-de-piedra` va en Participate como homenaje y bienvenida (decisión del mantenedor), con crédito y link a la fuente (campo `source`) para escucharla/leerla. Helper: `R/quotes.R` (`quote_block()`); se muestra en su idioma original en todas las versiones.
- Sin embeds (YouTube/Spotify cargan terceros, §8): solo links.
- Derechos de autor: letra completa solo con permiso del artista; si no, un extracto corto con crédito y link.
