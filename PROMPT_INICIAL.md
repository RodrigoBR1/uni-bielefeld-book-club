Hola. Vamos a construir la v1.0 del sitio web de nuestro club de lectura. Todo el contexto, las restricciones y las decisiones tomadas están en `CLAUDE.md`. Léelo completo antes de hacer nada.

Antes de escribir código:

1. Hazme las preguntas de la sección 13 ("Decisiones abiertas") y pídeme la estructura de mi Google Sheet de libros. Te la paso y tú propones el mapeo de columnas.
2. Si al leer `CLAUDE.md` ves contradicciones, riesgos o algo que no sea gratis o que esté desactualizado (por ejemplo, límites de las APIs o el comportamiento de babelquarto), dímelo.
3. Propón un plan por fases, cada una con un hito que yo pueda verificar. Sugerencia de orden:
   - **Fase 1:** esqueleto Quarto + babelquarto (en/es/de/tr/it) + deploy a GitHub Pages bajo subpath, con una página Home de prueba funcionando en línea.
   - **Fase 2:** pipeline de datos en R (Sheet → validación → Wikidata → Google Books → DeepL → caché → `books.json`) con tests.
   - **Fase 3:** estantería con filtros y botón "Copiar lista para WhatsApp". Primero responde a esta pregunta: ¿Cómo se vería ese botón y cuál es el valor que le entrega al usuario?
   - **Fase 4:** mapa mundial y estadísticas que respondan a estas queries: (1) Mapa de frecuencia de libros recomendados según país del autor; (2) Mapa de géneros predominantes según país del autor leído; (3) Estadísticas descriptivas de (a) género por año; (b) género por región; (c) género por estación del año (Bielefeld) en que fue seleccionado; (d) género por género del autor/a (buscar en Wikidata, actualizar cada vez); (e) género por lenguaje de publicación original (buscar en Wikidata o Google Books); (f) género por quinquenio (5 años) o decenio (10 años) en que fue publicado; (4) Todas las estadísticas se pueden filtrar según un botón: "Mostrar: Seleccionados | Recomendados | Todos"
   - **Fase 5:** reviews (generación de páginas + botón "Mandar review") y formularios.
   - **Fase 6:** páginas fijas en los 5 idiomas, Data (especificaciones del pipeline + link al GitHub), Privacy, diseño y README.
4. Espera mi OK al plan antes de empezar la Fase 1. Al terminar cada fase, muéstrame cómo verificarla y espera mi confirmación antes de seguir.

Yo programo en R y algo de Python; explícame brevemente lo que no sea R cuando aparezca.
