# Integración documental — Arkhana
Situar esta carpeta (extraída y renombrada a `visual_clanes`) en:
`<raíz de arkhana-academia>/docs/canon/visual_clanes/`

Propuesta de ubicación; si el repositorio ya tiene otra jerarquía oficial, respetarla y relacionar el índice de documentación.
- BIBLIA_VISUAL_CLANES_V1.md — lectura de referencia y reglas de aceptación.
- alumnos_referencias.csv — inventario exacto de nombres de archivo; no es una lista definitiva de matriculados.
- referencias/ — 18 láminas de consulta con miniaturas de todas las cartas.
- Este archivo — guía para Copilot.

Conservar cards.rar original fuera de los recursos de producción de Godot. Las láminas son referencia de dirección artística, no sprites, no recursos jugables ni un nuevo catálogo mecánico. Si `docs/` está dentro de `res://`, el archivo `.gdignore` incluido evita importar esta carpeta; conservar acceso de Copilot a los Markdown, CSV y JPG. No subir el RAR de cientos de megabytes al repositorio de juego sin una decisión explícita.

## Prompt corto para Copilot
Lee docs/canon/visual_clanes/BIBLIA_VISUAL_CLANES_V1.md, alumnos_referencias.csv y el catálogo de clanes existente. Añade la biblia y sus referencias al índice de contexto sin modificar canon, lógica de creación, estadísticas ni guardados. Respeta las categorías seleccionables existentes y la regla de uniforme académico común + atuendo de expedición propio de clan. El morado está prohibido en ropa y rasgos normales. Kali exige vendas y traje marcial; Orestes exige sombrero característico y guantelete. Trata las demás recomendaciones como propuestas de arte pendientes del autor, no como reglas implementadas. No generes sprites sustitutivos ni importes las láminas al motor. Haz inventario de los assets definitivos de cada clan que faltan y espera aprobación de las nuevas ilustraciones antes de cambiar la pantalla de selección. No alteres el prototipo funcional actual ni añadas nuevos clanes. No conviertas los personajes de las cartas en alumnos de primer curso sin confirmación.
