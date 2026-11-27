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

### 2.1 Textos escritos: solo bullets, nunca prosa

Todos los textos del sitio y del repo los escribe el mantenedor, en todos los idiomas. **No redactes prosa** para:
- páginas (Home, Participate, Data, Privacy, Reviews, etc.);
- leyendas y notas explicativas (incluida la del asterisco, §4.6);
- textos de los formularios;
- README, `CONTRIBUTING.md` y plantillas de issue;
- traducciones de textos fijos a es/de/tr/it.

En su lugar:
1. Deja en cada lugar un **placeholder visible** con un ID, ej. `[TEXTO PENDIENTE: home-intro]`, para que el sitio renderice igual y se note qué falta.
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
| Hosting | GitHub Pages, `https://<usuario>.github.io/<repo>/` | Se sirve desde un **subpath**. Leer la vignette de babelquarto "Local rendering and publishing to subpath-based sites" antes de configurar el deploy. |
| Datos de libros | Google Sheets (lista maestra curada por los organizadores), leído con `{googlesheets4}` | Autenticación local con la cuenta del mantenedor. |
| Datos de autores y obras | Wikidata (API/SPARQL pública, sin key) | País del autor, idioma original de la obra y género del autor/a. Ver §4.2. |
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

1. **Lista maestra de libros** (Google Sheet existente, curado a mano). Es la única fuente de verdad sobre qué libros aparecen en el sitio. **El mantenedor te pasará su estructura actual: no asumas columnas, pregunta y propón un mapeo.**
2. **Hoja de propuestas** (respuestas del Google Form de propuestas). Es bruta: los organizadores pasan a mano a la lista maestra lo que corresponda. El pipeline **no** la publica directamente.
3. **Hoja de reviews** (respuestas del Google Form de reviews) con una columna `approved` que marcan los organizadores. Solo se publican las filas con `approved = TRUE`.

### 4.2 Wikidata + columnas manuales (la manual manda)

Tres campos se buscan en Wikidata y cada uno tiene una columna manual en la lista maestra. **Si la columna manual tiene valor, gana siempre sobre Wikidata.**

| Campo | Wikidata | Columna manual |
|---|---|---|
| País del autor | ciudadanía del autor (`P27`) | `author_country` |
| Idioma original de la obra | idioma de la obra (`P407`) | `original_language` |
| Género del autor/a | sexo o género (`P21`) | `author_gender` |

- Formatos: país en ISO 3166-1 alpha-2 (`AR`, `DE`) e idioma en ISO 639-1 (`es`, `de`). Si la hoja usa nombres en texto libre, normalizar en el pipeline con una tabla de equivalencias versionada en el repo.
- Género del autor/a: usar todos los valores que trae Wikidata (no solo masculino/femenino) y mostrar "desconocido" cuando falta.
- Wikidata se consulta **en cada build** para tener los datos al día (no tiene cuota estricta, pero hay que identificarse con un User-Agent y no saturar). La caché sirve de respaldo si Wikidata falla.
- Match: libro → obra en Wikidata (título + autor) → autor. Si el match es ambiguo o no existe, dejar vacío y listarlo en el reporte del build para que los organizadores llenen la columna manual. Columna opcional `wikidata_id` para forzar el match.
- Si el autor tiene varias ciudadanías, **decisión abierta** (§13): ¿se usa la primera o se muestran todas?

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

## 5. Formularios y reviews

### Form de propuestas
Campos:
- Estatus de quien propone: estudiante o trabajador/a en Bielefeld · externo/a en Bielefeld · miembro honorario · otro (especificar).
- Título recomendado.
- Autor/a.
- Opcionales: país del autor, año de publicación, idioma original, información adicional.

Los datos de quien propone no se publican individualmente. **Decisión abierta:** ¿se muestran estadísticas agregadas (ej. propuestas por estatus)?

### Form de reviews ("Mandar review")
Campos propuestos (**confirmar con el mantenedor**): nombre o seudónimo (se publica), libro (lista desplegable de libros seleccionados), nota 1–5, texto de la review, checkbox de consentimiento de publicación.

El botón **"Mandar review"** debe estar visible en: el listado de reviews, cada página de review, cada tarjeta de libro seleccionado en la estantería y la página Participate. Si es posible, el link abre el form con el libro ya preseleccionado (Google Forms permite links prellenados).

### Publicación de reviews
- El pipeline genera una página por review aprobada (`reviews/<slug>/index.qmd`), con autor/seudónimo, libro, nota, fecha y texto. Sin comentarios.
- Las reviews **no se traducen**: se muestran en el idioma en que se escribieron, en todas las versiones del sitio (verificar la mejor forma de hacerlo con babelquarto).
- El slug de cada review es estable (no cambia al re-renderizar).

## 6. Estructura del sitio (v1.0)

Navbar (en todos los idiomas):

1. **Home:** qué es el club, próxima reunión, libro actual.
2. **Books (Estantería):** tarjetas con portada, título, autor, código de votación, sinopsis desplegable y estado (propuesto/seleccionado/leído). Filtros por género, país del autor, idioma original y estado. Botón **"Copiar lista para WhatsApp"**, que genera un texto con los candidatos actuales y sus códigos, listo para pegar en el grupo.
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
   4. Todas las estadísticas se pueden filtrar con un botón: **"Mostrar: Seleccionados | Recomendados | Todos"**.
4. **Reviews:** listado de reviews (filtrable por libro), página individual de cada review y botón "Mandar review".
5. **Participate:** links/embeds a los dos formularios y cómo unirse al club (**decisión abierta:** ¿link público al grupo de WhatsApp o contacto por formulario/email para evitar spam?).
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
- Página **Privacy**: entrega los bullets de lo que debe cubrir (qué datos se recogen con Google Forms, para qué, dónde se guardan, qué terceros carga el sitio, cómo pedir que se borre una review). El texto lo escribe el mantenedor (§2.1). No es asesoría legal. Preguntar si necesitan Impressum.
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
- [ ] La estantería muestra todos los libros de la lista maestra, con filtros y el botón de WhatsApp funcionando.
- [ ] Los mapas y las estadísticas de §6.3 muestran los datos correctos, responden al botón "Mostrar" y son usables en el celular.
- [ ] Las reviews aprobadas se publican y el botón "Mandar review" está en todos los lugares de §5.
- [ ] Todo valor de Wikidata o Google Books aparece con `*` y la leyenda correspondiente; los valores manuales no lo llevan.
- [ ] La página Data describe el pipeline completo, se genera desde `data/schema.yml` y enlaza al repo de GitHub, a `CONTRIBUTING.md` y a las plantillas de issue.
- [ ] Están los dos formularios enlazados y la página Privacy en borrador.
- [ ] Pasan los tests del pipeline.
- [ ] `docs/textos-pendientes.md` tiene los bullets de todos los textos (incluido el README: setup inicial con keys y auth de Google, cómo actualizar y cómo publicar), y `i18n/strings.yml` tiene todas las claves de la interfaz.
- [ ] No hay prosa redactada por Claude en el sitio ni en el repo (salvo las excepciones de §2.1).

## 13. Decisiones abiertas (preguntar al mantenedor antes de implementarlas)

1. Estructura exacta de la lista maestra en Google Sheets (el mantenedor la entregará). Para las estadísticas hace falta, como mínimo, la **fecha (o mes) de selección** de cada libro.
2. Género literario: ¿columna manual en el Sheet, `categories` de Google Books o manual con respaldo de la API? (Las categorías de Google suelen ser genéricas, tipo "Fiction".)
3. Estadística (a) "por año": ¿año en que se propuso/seleccionó el libro o año de publicación? (El de publicación ya está en (f).)
4. Estadística (b) "por región": ¿qué regiones? (continentes, regiones de la ONU u otra agrupación propia).
5. Estadística (c) estaciones: ¿por fechas astronómicas o meteorológicas (dic–feb = invierno, etc.)?
6. Estadística (f): ¿quinquenio, decenio o un selector para elegir?
7. Autores con varias ciudadanías: ¿la primera o todas?
8. Campos finales del form de reviews.
9. ¿Estadísticas agregadas de propuestas por estatus?
10. Cómo unirse: ¿link público a WhatsApp o contacto indirecto?
11. Nombre del repo (define la URL).
12. ¿Necesitan Impressum?
