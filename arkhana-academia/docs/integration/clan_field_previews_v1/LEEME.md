# ARKHANA · La Academia — 14 clanes aprobados / UI-CREATE
Paquete de recursos gráficos de **vista previa**, aprobado conceptualmente por el autor el 18/12/2026. 14 atlas, 28 figuras. No incluye animaciones, partes corporales ni equipamiento independiente, ni sustituye el reglamento.

## Instalación
1. Descomprimir **el contenido** del ZIP en la raíz del proyecto Godot, dentro de:
   `docs/integration/clan_field_previews_v1/`
2. Mantener `.gdignore` en la carpeta de recepción para que Godot no importe una segunda copia de las imágenes de referencia.
3. En VS Code abrir `COPILOT_INTEGRACION_CLANES.md` y pedir a Copilot que lo ejecute, junto a `clan_field_previews.json` y `ADENDA_ARTISTICA_APROBADA.md`. Copilot debe colocar solo los 14 atlas requeridos en la carpeta de assets de producción ya definida por el proyecto (o una nueva carpeta dedicada si no existe).
4. **No sustituir manualmente** archivos de código, catálogos de reglas, escenas ni guardados. Las rutas del manifiesto se refieren a esta carpeta de recepción; Copilot resolverá rutas de producción `res://` coherentes con el repositorio y las persistirá de forma centralizada.

## Contenido
- `assets/field_previews/`: 14 atlas WebP RGBA con 1536×1024 píxeles. Compresión visual de calidad 92 y alfa idéntico al PNG original. Originales de generación conservados en el chat/espacio de trabajo; el paquete ligero no los duplica.
- `clan_field_previews.json`: identificadores, versiones aprobadas, rutas y regiones exactas de cada figura, notas visuales y hashes de procedencia.
- `inventario_clanes.csv`: inventario legible sin lógica de juego.
- `ADENDA_ARTISTICA_APROBADA.md`: decisiones del autor sobre clanes y límites de estas referencias.
- `COPILOT_INTEGRACION_CLANES.md`: plan de implementación limitado al selector.

No contiene copia del catálogo oficial de reglas: utiliza el que ya tiene el proyecto. El atlas académico común, fondo, tipografía y localización siguen siendo los instalados.

## Limitaciones importantes
- Cada ilustración muestra una pareja en pose estática. Los objetos que se ven están fundidos con la imagen; NO son capas equipables, NO se pueden quitar/poner con este archivo, y NO se convierten en inventario inicial.
- La previa del uniforme común anterior no tiene todavía las variantes de tez de Aldaleon y Portos. Representarla como uniforme genérico (no el avatar actual), avisar de la limitación o dejar pendiente la vista personalizada con uniforme. No aparentar una personalización que no existe.
- Irio tiene una región específica: corte x=752, no 768 (evitar cortar la mano de la chica). El manifiesto declara las regiones de todos los clanes. Respetar relación de aspecto y escala de altura.
- Las dimensiones de futuros PNG de sprites, animaciones, retratos, capas y puntos de anclaje dependen del documento real `CLAN_ASSETS_PENDING.md`; no se ha recibido su contenido completo aquí. No se declaran aprobadas tales dimensiones.
