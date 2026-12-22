# Instrucciones del proyecto

- Lee `CONTEXTO_IA.md` al comenzar y mantenlo actualizado en cada cambio,
  incluidos estado, decisiones, pruebas reales y pendientes.
- Lee `docs/ARKHANA_CANON.md` y `docs/GAME_DESIGN.md` antes de cambiar narrativa.
- Para el alcance P0 consulta también
  `docs/ARKHANA_GAME_DESIGN_DOCUMENT_V2.md`; implementa por hitos y deja RPG,
  exámenes, combate y calendario canónico fuera del P0.
- Usa GDScript y las APIs reales de Godot 4.7 / Popochiu 2.2.1; consulta el addon
  y su documentación oficial antes de implementar una interacción.
- No conviertas propuestas narrativas ni recursos provisionales en canon o arte
  definitivo sin aprobación del autor.
- No alteres `addons/popochiu/` salvo autorización y necesidad demostrada.
- Registra pruebas ejecutadas y bloqueos reales en `docs/IMPLEMENTATION_STATUS.md`.
- Ejecuta `tests/p0_regression.gd` tras cambios de salas, calendario,
  persistencia o interacciones; no declares aceptación visual a partir de una
  prueba headless.
- Mantén código e identificadores técnicos en inglés; el contenido del juego y
  documentación para el autor, en español de España.

Contexto detallado: `docs/ARCHITECTURE.md`, `docs/ART_STYLE.md` y
`docs/TOOLCHAIN.md`. El prompt maestro original está en
`../ARKHANA_COPILOT_MASTER_PROMPT.md`.
