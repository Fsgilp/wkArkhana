# Combate táctico

Estado: especificación funcional inicial. Los contratos técnicos son propuestas reversibles; no equivalen a reglas canónicas.

## Decisiones vinculantes
- D022: Recuperación de partida guardada; sin permadeath.
- D031: Mayormente solo; compañeros en determinadas aventuras controlables en combate.
- D032: Variable por misión.
- D033: Táctico 2D por turnos; presentación cinematográfica.
- D034: Libre o por zonas/nodos según encuentro; distancias oficiales.
- D035: Reglamento oficial.
- D036: C Concentración, T Turno, A Ataque, M Movimiento, I Instantáneo.
- D037: Ocultos, visibles automáticos o manuales; mismas probabilidades.
- D038: Manual, automática o prioridades estratégicas por personaje; siempre legales.
- D039: Distancias y alcances oficiales.
- D040: Perfiles individuales, táctica y dificultad.
- D041: Solo oficiales.
- D042: Reglas naturales oficiales y actividades del juego.
- D043: Según reglas oficiales; sin coste universal inventado.
- D044: PX oficiales, botín coherente y consecuencias narrativas/sociales.
- D045: Objetivos específicos por encuentro, no solo exterminio.
- D085: Exploración/diálogos autónomos; solicitud de acciones; control táctico con límites de personalidad.

## Flujo técnico
EncounterConfig → participantes y objetivos → iniciativa oficial → ronda/turno → validar acciones, alcance y recursos → reacción/defensa → resolver efectos → comprobar objetivo → recompensas/consecuencias → persistir. Movimiento libre o nodos según encuentro, distancia real de reglas. Control del jugador sobre aliados en combate; límites de personalidad pendientes. IA por perfil y dificultad, nunca acciones ilegales.
## Estados
CombatState con actor activo, orden, presupuesto C/T/A/M/I, posiciones, efectos, objetivos y registro. Reacciones deben respetar presupuesto. Muerte del PJ permite cargar; muerte PNJ persistente si procede. No inventar estados ni costes; solo catálogo oficial. Condiciones de victoria incluyen proteger, huir, sobrevivir o rendición si encuentro lo define.
## Pruebas
Iniciativa reproducible, acción rechazada no consume recursos, alcance frontera, defensas en todos los modos, empate, pifia, victoria no letal, derrota y recuperación, efectos y persistencia. Sin canon completo usar arena de test marcada, nunca combate final aprobado.
