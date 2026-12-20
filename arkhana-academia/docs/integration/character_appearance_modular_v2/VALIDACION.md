# Validación — Editor modular V2
20/12/2026

- PASS: 420 pruebas de composición independientes con Node Canvas (12 variantes × [32 opciones de paletas + 3 formas oculares]), preservación de alfa durante cambios cromáticos y no cambio de píxeles fuera de la máscara relevante.
- PASS: se construyen y revisan visualmente 12 retratos (6 peinados × 2 modelos) y 12 cuerpos de ejemplo, con combinaciones de piel, iris, cabello y formas oculares. Se adjuntan las muestras obtenidas del compositor real. No se afirma que todas las combinaciones se hayan renderizado ni revisado individualmente.
- PASS: lógica HTML en DOM simulado con Canvas real: 14 clanes, 6 peinados, 3 formas oculares, independencia de opciones, defaults editables, calvo, ambos modelos, ambas vistas, confirmación, restablecer y aleatorio.
- PASS: comprobación matemática de la geometría del viewport para 1280×720, 1920×1080, 1917×926, 1366×768, 2560×1440 y 3840×2160. La interfaz desktop usa un artboard 1280×720 con escala uniforme. Esta prueba no sustituye la comprobación visual en navegador.
- NOT RUN: Chromium ejecutable no disponible en este entorno; no se ha ejecutado un navegador real ni Godot. La interfaz y pantalla completa requieren revisión interactiva del autor. No modificar el proyecto ni integrar sin aprobación.
- PENDIENTE: evaluación artística final de todos los grupos de rasgos, refinamiento de máscaras si se observan halos, cambios completos de forma facial y corporal, ropas intercambiables, accesorios y animación.
- Los scripts test_render.cjs y test_ui.cjs son opcionales; requieren Node y @napi-rs/canvas. El HTML no necesita instalación. Desde la carpeta del paquete: `node test_render.cjs` y `node test_ui.cjs ARKHANA_EDITOR_MODULAR_V2.html` si esa dependencia ya está instalada.
