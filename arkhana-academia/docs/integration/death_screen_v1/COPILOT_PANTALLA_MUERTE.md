# UI-DEATH — Pantalla del Segador (propuesta artística V1)

Implementar exclusivamente después de la aprobación del diseño por Fernando y autorización expresa de la integración. Conservar UI0 y P0; no inventar un sistema de muerte ni combate si todavía no existe.

## Recursos y aspecto
- `segador_trigal.jpg`: fondo 16:9 sin textos; copiar a la ruta de assets correspondiente del proyecto. Mantener proporción y encuadre; el Segador a la derecha y el texto a la izquierda.
- Reutilizar Cormorant Garamond y el tema dorado de UI0, sin duplicar la fuente.
- `death_strings.csv`: incorporar al sistema de localización existente, con claves estables ES/EN. Textos completamente editables, no hardcodear.
- Usar el HTML como referencia exclusiva; implementar una escena Control nativa de Godot. La escena muestra una aparición suave de la ilustración, niebla, partículas de trigo y un leve acercamiento cinematográfico. Respetar el ajuste de movimiento ambiental de UI0.

## Flujo
- Disparar la pantalla solo desde el evento real de muerte cuando ese contrato exista; hasta entonces ofrecer una escena de prueba aislada que no modifique reglas de juego ni partidas.
- Cargar partida: conectar con el selector de partidas real de UI0/VS1 cuando esté operativo. Si no existen partidas válidas, mostrar mensaje localizable y no simular recuperación. No guardar sobre una partida tras muerte, ni borrar archivos.
- Volver al menú principal: regresar al menú UI0 sin modificar partidas de forma destructiva.
- No añadir penalizaciones, muerte permanente ni efectos RPG fuera de las reglas acordadas.
- No asumir como canon una relación del Segador con un clan, el Muro o Chronos. El reloj de arena y espirales son motivos visuales propuestos.

## Aceptación
Comparar con la maqueta a 1920×1080 y 1280×720. Verificar texto legible, foco por teclado, acciones reales o limitaciones documentadas, retorno al menú, ajuste de movimiento, localización y regresiones P0/UI0. Actualizar registros de proyecto sin declarar pruebas visuales que no se hayan ejecutado.
