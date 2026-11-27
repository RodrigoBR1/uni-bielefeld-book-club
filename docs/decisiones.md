# Decisiones tomadas (complementa CLAUDE.md §13)

Registro en bullets. Fecha: 2026-11-27.

## Infraestructura
- Repo: `uni-bielefeld-book-club` → URL `https://<cuenta>.github.io/uni-bielefeld-book-club/`.
- User-Agent de Wikidata: nombre del proyecto + URL del repo (sin email).
- Cómo unirse: contacto indirecto por email (dirección por definir).
- Sin estadísticas por estatus de quien propone (no hay esos datos).
- Impressum: sí, con la Universität Bielefeld (c/o). El mantenedor pasará una página de referencia.
- **Sin botón "Copiar lista para WhatsApp"** (reemplaza CLAUDE.md §6.2 y §12). En su lugar: catálogo de todos los títulos filtrable por cualquier característica del dataset (género, país, idioma, década, estado, biblioteca…), para responder preguntas como "¿qué libros de terror se han recomendado?" o "¿qué libros de Portugal?".
- Si este archivo contradice CLAUDE.md, manda este archivo.

## Lista maestra (Google Sheet, pestaña `all_suggested_books_meetings`)
- Una fila = un libro propuesto en una sesión. Un libro puede repetirse en varias sesiones.
- `session`: número de la junta en que se propuso/votó.
- `book_id` (nueva, manual): número estable que se repite en todas las filas del mismo libro. Es el código de votación (`#12`).
- `title`, `author`: manuales, sin `*`.
- `country_ref`: país que el libro **representa en el club** (no necesariamente la ciudadanía del autor). Manual, gana sobre Wikidata `P27`.
- `language_pub`: idioma de la publicación original. Lo mantiene el mantenedor (texto libre → ISO 639-1 con tabla de equivalencias).
- `year_pub`: año de publicación **original**.
- `was_selected`: TRUE si el libro fue seleccionado alguna vez (incluye los ya leídos).
- `date_meeting`: fecha de la junta. Fecha de selección = `date_meeting` − intervalo medio entre juntas (cálculo de la pestaña `summary`, ≈ 1 mes).
- `genre` (nueva, manual): género literario. Respaldo: `categories` de Google Books (con `*`).
- `in_uni_bibliothek_lan` (nueva, manual): idiomas en que el libro está en la biblioteca de la uni. Formato sugerido: códigos ISO 639-1 separados por `;` (ej. `en;de`). Se publica.
- `in_uni_bibliothek_EN/DE/ORIGINAL`: se publican (pendiente: ¿se reemplazan por `in_uni_bibliothek_lan`?).
- `notes`: **no se publica**.
- Pestaña `summary`: se usa para las estadísticas generales de la sección de descriptivos.

## Campos con varios valores
- Separador `;` en todas las columnas que puedan tener varios valores: `country_ref`, `language_pub`, `genre`, `in_uni_bibliothek_lan`, etc. Ej. `AF;US`.
- Autores con varias ciudadanías en Wikidata: se usan todas (mismo formato).

## Form de reviews
- Campos: nombre o seudónimo (se publica) · libro (lista de seleccionados) · nota 1–5 (5 = máximo), mostrada como libros 📚 en vez de estrellas · texto · casilla "acepto que se publique".

## Estado de cada libro
- Seleccionado: `was_selected = TRUE` (pasado o presente).
- Leído: seleccionado y `date_meeting` ya pasó.
- Propuesto/recomendado: nunca seleccionado.
- Sesión en curso (hoy: 14): filas incompletas son normales. El build avisa, no se detiene. Libros de la sesión más reciente sin seleccionar = candidatos actuales.

## Explore
- (a) por año = año de publicación original.
- (b) regiones = ONU M49 (tabla en el repo).
- (c) estaciones meteorológicas (dic–feb invierno, mar–may primavera, jun–ago verano, sep–nov otoño), sobre la fecha de selección.
- (f) decenio.
- Tabla de equivalencias de países (incluye países históricos de Wikidata, ej. Imperio ruso → RU).

## Datos a revisar en la hoja (el pipeline los ignora/avisa; los corrige el mantenedor)
- Fecha errónea: "Ways of going home" `date_meeting` = 2026-12-08.
- "The Dangers of Smoking in Bed": `was_selected = TRUE` sin `date_meeting`.
- Mismo libro escrito distinto: "The passion according to GH" / "The Passion According to GH"; "Margarita and the master" / "The Master and Margarita".
- `country_ref` mezcla "England" y "United Kingdom" (ISO solo tiene GB).
- `year_pub` dudoso: "Manto, selected stories" (2003 parece año de antología).
- Probables errores de autor: Clarisa → Clarice Lispector · Ursula LeGuin → Le Guin · Marjane Satrapie → Satrapi · Fyodor Dostoievski → Dostoevsky · Leanne Betasamosake → Leanne Betasamosake Simpson · Alia Trabuco → Trabucco Zerán · Sheridan LeFanu → Le Fanu · Lucy Rosa → Lucy Rose · Eliot Batuman → Elif Batuman · Jeff Von der Meer → VanderMeer · Geliarda Sap... → Goliarda Sapienza.
- Probables errores de título: Midnight Children → Midnight's Children · An Akward Age → An Awkward Age · Siddharta → Siddhartha · The temple of the Golden Pavillion → Pavilion · The Lost Wish → The Last Wish · The Hitchhikers Guide → Hitchhiker's · The Underground {Rutroad} → The Underground Railroad (Colson Whitehead) · Dolli Mini Walking Practice → "Walking Practice" de Dolki Min.
- Sin identificar: "Our Cut of Salt".
