# Progreso del proyecto

Registro breve de cambios y próximos pasos. Se actualiza al cerrar cada bloque
de trabajo; no se genera automáticamente mientras los archivos cambian.

**Actualizado:** 2026-12-16

## Estado actual

La demo P0 usa Godot 4.7 y Popochiu 2.2.1. Incluye Dormitorio y Herbolaria,
interacciones y puzle, inventario, guardado/carga, calendario con mapa y una
interfaz de nueve verbos en español e inglés. El estado técnico detallado está
en [IMPLEMENTATION_STATUS.md](IMPLEMENTATION_STATUS.md).

## Registro

### 2026-12-16

- Corregida la asignación de texturas de fondos y props para que permanezcan
  visibles al iniciar las habitaciones.
- Mejorada la interfaz del mapa: los destinos bloqueados aparecen deshabilitados
  y el panel se cierra al descansar.
- Verificado el inicio de la escena y la regresión P0: `P0_REGRESSION=PASS`.
- Siguen pendientes la revisión visual en ventana, la exportación y la revisión
  de los avisos de recursos/RID al cerrar Godot.

## Siguiente

- Probar el juego en ventana y pantalla completa: fondos, HUD, idiomas,
  movimiento, oclusión, diálogos e inventario.
- Anotar aquí el resultado y cualquier cambio relevante al terminar esa prueba.
