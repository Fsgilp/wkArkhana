# Mapa de la Academia

Estado: especificación funcional inicial. Los contratos técnicos son propuestas reversibles; no equivalen a reglas canónicas.

## Decisiones vinculantes
- D051: Academia como núcleo, alrededores y expediciones controladas; no mundo abierto.
- D052: Lugares habituales conocidos; secretos y restricciones por permisos/descubrimientos.
- D053: Destino principal cuesta visita; salas vinculadas y consulta mapa gratis; volver a destino cuesta visita; descanso gratis.

Inventario según descripción aportada por el autor. No equivale a grafo de navegación validado.

| ID | Zona |
|---|---|
| LOC-01 | Claustro de Clases — Edificio Principal y Habitaciones del Profesorado |
| LOC-02 | Residencia del Alumnado |
| LOC-03 | Torre de Ganferon / Torre Orestes |
| LOC-04 | Biblioteca Académica |
| LOC-05 | Entrada Norte |
| LOC-06 | Entrada Sur |
| LOC-07 | Puesto de Leónidas |
| LOC-08 | Armería y Ultramarinos |
| LOC-09 | Establos |
| LOC-10 | Puesto de Entrenamiento Marcial |
| LOC-11 | Residencias Orfeo |
| LOC-12 | Cantina |
| LOC-13 | Salones Residenciales |
| LOC-14 | Capilla de Madre Tierra |
| LOC-15 | Residencia Exterior |
| LOC-16 | Residencia Profesorado Externo |
| LOC-17 | Museo Académico |
| LOC-18 | Salas Multiusos |
| LOC-19 | Celdas Exteriores |
| LOC-20 | Torre de Refuerzo Arkhánico |
| LOC-21 | Torre Escudo |
| LOC-22 | Almacenaje Suministros y Casas Trabajadores |
| LOC-23 | Almenas Muro Exterior |
| LOC-24 | Cementerio de los Olvidados |
| LOC-25 | Rutas de la Montaña |

Patio principal y cueva de hielo Dominari: elementos adicionales no numerados. Confirmar discrepancia de numeración 5/6 entre mapa y descripción; no fijar coordenadas ni aristas antes. Armería/Ultramarinos distribuye suministros, no tienda de compra según D049.
Contrato propuesto: location_id, parent_destination_id, room_id real, access_rules, weather_variants, entrances, discovery_state. Cada Room vinculada comparte destino.
Consultar [descripción original](sources/ACADEMY_ZONES_ORIGINAL.md) y [rumores](sources/ACADEMY_RUMORS_ORIGINAL.md).
