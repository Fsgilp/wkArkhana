# Calendario y navegación

Estado: especificación funcional inicial. Los contratos técnicos son propuestas reversibles; no equivalen a reglas canónicas.

## Decisiones vinculantes
- D026: Clases voluntarias programadas; consumen visita.
- D027: Todos los días jugables.
- D028: Orden oficial y meteorología fija; sin aleatoriedad.
- D029: Visual, exploración, puzles, PNJ, criaturas y RPG; modificadores pendientes.
- D053: Destino principal cuesta visita; salas vinculadas y consulta mapa gratis; volver a destino cuesta visita; descanso gratis.
- D060: Calendario académico congelado; retorno misma fecha; coste de inicio pendiente.
- D065: Clases/exámenes programados, práctica, estudio y tutorías; orientación 35% clases/evaluaciones, 15% estudio, 50% aventuras/social, no cuotas.

## Calendario
14 estaciones de 15 días, 210 ordinarios + Auguste de un día = 211. Orden: Phalantas, Dominari, Kali, Brisea, Firan, Vessa, Alauri, Orestes, Vendhimia, Hire, Orfeo, Irio, Portos, Helena, Auguste. Semana: Kisve, Orowe, Carcci, Urus, Ende. Quimestres 1–5, 6–10, 11–14; Auguste ritual. La meteorología es fija, tabla exacta por verificar, no aleatorizar. Transición semanal y epílogo post-Auguste pendientes.
## Contrato de jornada
DailySchedule existente: 3 visitas, mañana/mediodía/tarde. Entrada a destino principal consume una; salas conectadas, mapa, interacciones gratuitas. Volver a destino cobra de nuevo. Descanso gratuito devuelve al dormitorio y avanza día según reglas. Cuarta visita rechazada sin cambiar estado. Expedición congela fecha académica, coste de inicio pendiente. 630 visitas ordinarias teóricas; orientación 35/15/50 no obliga al jugador. Tratamiento de las visitas en Auguste depende del ritual, no asumir libertad de movimiento.
## Pruebas
Idempotencia de transición, guardado en visita activa, mapa bloqueado, descanso, fecha lunar, clima de tabla, fin de curso, expedición sin avance. Mantener P0 hasta aprobar calendario completo.
