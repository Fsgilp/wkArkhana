# Persistencia, diario y continuidad

Estado: especificación funcional inicial. Los contratos técnicos son propuestas reversibles; no equivalen a reglas canónicas.

## Decisiones vinculantes
- D022: Recuperación de partida guardada; sin permadeath.
- D063: Importación opcional del perfil y mundo entre cursos; inicio independiente posible.
- D078: Cualitativa; no cifras ni sentimientos secretos.
- D083: Muerte, desaparición, abandono y secuelas persistentes; proteger canon.
- D092: Crónicas, misiones, relaciones, calendario, apuntes, investigación, enciclopedia, rumores y notas; persistente.
- D093: Manual, rápido, automático, ranuras, perfiles e importación/exportación entre cursos.
- D094: Clanes, decisiones, Peludo, relaciones, eventos y PNJ dinámicos; canon fijo.

## Diseño
Extender mecanismo nativo Popochiu/Globals, no sustituirlo sin necesidad. Guardado manual/rápido/auto, perfiles y ranuras. Propuesta: envelope schema_version, game_version, ruleset_version, profile_id, timestamp, payload; escrituras atómicas y backup, migraciones idempotentes, validación antes de aplicar. Persistir estado de calendario, visita activa, inventario, perfil, PNJ, relaciones, conocimiento, misiones, puzles, eventos y diario. No serializar nodos, recursos ni geometría; P0 ya omite interaction_polygon de estado JSON.
Diario: crónicas, misiones, personajes, Academia, Arkhana, investigaciones, calendario, lugares, bestiario, recetas, rumores, notas del jugador; visibilidad según conocimiento. Exportación entre años opcional, con perfil y hechos persistentes, importación validada; comenzar curso posterior sin importación también permitido. Steam Cloud pendiente de validación. Tests: roundtrip, fallo de escritura, versión antigua, slot corrupto, perfiles aislados, no repetir efectos, reentrada sin visita adicional.
