# Índice de contexto para Copilot

Para el resumen operativo actualizado del proyecto, consulta
[CONTEXTO_IA.md](../CONTEXTO_IA.md) en la raíz.

Entrada principal. Leer primero decisiones, GDD y roadmap; después solo módulos de la tarea.

- [ARKHANA_GDD_V3](design/ARKHANA_GDD_V3.md)
- [CANON_DECISIONS](design/CANON_DECISIONS.md)
- [DESIGN_DECISIONS_001_100](design/DESIGN_DECISIONS_001_100.md)
- [IMPLEMENTATION_ROADMAP](design/IMPLEMENTATION_ROADMAP.md)
- [VERTICAL_SLICE](design/VERTICAL_SLICE.md)
- [Continuidad narrativa V2](canon/ARKHANA_CONTINUIDAD_NARRATIVA_V2.md) —
  actualización oficial de diseño para los asuntos tratados; no sustituye al
  GDD V3 ni al reglamento. Documento interno con revelaciones: no distribuirlo
  con el juego. Distinguir decisiones aprobadas de ejemplos y propuestas.
  La guía V1 de continuidad no se ha localizado en `docs/`; V2 la declara
  histórica, pero no es posible cotejar sus puntos abiertos individualmente.
  Entre las precisiones aprobadas de V2 están la distinción entre el Espejo del
  Alma y los del porche, la consulta gratuita de sus réplicas, la promoción
  cerrada y las reglas de acceso y coste de la trampilla personal. Los detalles
  aún pendientes se conservan en la propia guía.
  - **Aclaración B01:** D026 sigue vigente: las clases ordinarias son
    voluntarias y faltar puede tener consecuencias. Las convocatorias oficiales
    de grupo por el tutor son obligatorias salvo impedimento justificado; no
    extender esa obligación a todas las clases. Véanse
    [decisiones 001–100](design/DESIGN_DECISIONS_001_100.md) y
    [asignaturas](systems/ACADEMY_SUBJECTS.md).
  - **Pendiente de ubicación:** V2, «Dormitorios y Pomos», pide resolver dónde
    va el baúl previsto en D047; [inventario](systems/INVENTORY_SYSTEM.md)
    mantiene el cofre personal ilimitado, sin fijar aquí su ubicación.
  - El cuestionario de Actitudes de V2 es distinto del cuestionario orientativo
    de clan ya integrado. V2 concreta que el reparto de la promoción se calcula
    sobre el total efectivo sin duplicar al protagonista; el catálogo real y su
    composición siguen pendientes de verificar.
- [Regla cromática de Arkhana](integration/character_creation_v2/DIRECCION_ARTISTICA_CANON.md)
- [ACADEMY_LORE](lore/ACADEMY_LORE.md)
- [ACADEMY_MAP](lore/ACADEMY_MAP.md)
- [ARKHANIC_CATALOG](lore/ARKHANIC_CATALOG.md)
- [CHARACTER_DATABASE](lore/CHARACTER_DATABASE.md)
- [CLANS](lore/CLANS.md)
- [Biblia visual de clanes V1](canon/visual_clanes/BIBLIA_VISUAL_CLANES_V1.md) — canon confirmado y propuestas artísticas por validar.
- [Adenda artística aprobada de clanes](integration/clan_field_previews_v1/ADENDA_ARTISTICA_APROBADA.md) — prevalece artísticamente sobre propuestas anteriores cuando haya conflicto.
- [Selector directo de clanes V1](integration/clan_selection_v1/COPILOT_SELECCION_CLAN_V1.md) y [manifiesto de vistas aprobadas](integration/clan_field_previews_v1/clan_field_previews.json).
- [Cuestionario de afinidad V1](integration/clan_questionnaire_v1/COPILOT_CUESTIONARIO_CLAN_V1.md): autorizado para integrar por el autor el 2026-12-19; orientación no vinculante, no reglas oficiales. El JSON y CSV activos están en `assets/ui/character_creation/data/`.
- [Emblemas de clanes V1](integration/clan_emblems_v1/COPILOT_EMBLEMAS_CLANES_V1.md) y [manifiesto](integration/clan_emblems_v1/clan_emblems_manifest.json): diseños aprobados por el autor el 2026-12-19. El catálogo del juego determina los 14 clanes elegibles; los otros cuatro emblemas permanecen reservados.
- [Aspecto V1](integration/character_appearance_v1/COPILOT_ASPECTO_V1.md) y [manifiesto original](integration/character_appearance_v1/appearance_pilot_manifest.json): paquete histórico y recursos conservados; la pantalla fue sustituida por el editor modular.
- [Editor modular V2](integration/character_appearance_modular_v2/COPILOT_EDITOR_MODULAR_V2.md): única pantalla de Aspecto del flujo normal por decisión del autor; la elección permanece en memoria. Consulta [su validación de entrega](integration/character_appearance_modular_v2/VALIDACION.md) y el estado de pruebas del proyecto.
- [B02: características iniciales](integration/B02/ARKHANA_B02.md): cuatro métodos de tirada, modificadores de los 14 clanes y criterio provisional de Base mínima 1. Solo las seis características autorizadas; no confundir con dificultad ni con la futura prueba de Actitudes.
- [B02.1: dados ceremoniales](integration/B02_1/COPILOT.md): presentación D6 de los historiales B02, sin generar resultados propios. El ojo del Muro representa el 1 y el emblema H el 6; el violeta queda limitado a ese símbolo. El paquete de referencia conserva `.gdignore`.
- [B02.1.1: dados ceremoniales HD](integration/B02_1_1/COPILOT.md): actualización visual de B02.1 con geometría redondeada, tapete y luz; mantiene el generador y las cuatro modalidades. Integrada en Godot 4.7; aprobación artística del autor pendiente. Su carpeta de entrega conserva `.gdignore`.
- [B02.2: D20 ceremonial](integration/B02_2/COPILOT.md): componente de presentación y escena de prueba F6. El 1 es el ojo y el 20 la H; recibe resultados ya calculados. Comparte el tapete sin cambiar la cámara D6. La carpeta de entrega conserva `.gdignore`.
- [B03: Corrupción inicial](integration/B03/COPILOT.md): tres D20 naturales, una sola tirada por borrador tras confirmar Características; el resultado base se conserva sin aplicar efectos ni valor actual. La animación se reproduce por defecto y puede omitirse, independientemente del movimiento ambiental del menú. Integrado en Ficha. La carpeta de entrega conserva `.gdignore`.
- [B04: Ventajas y Desventajas](integration/B04/COPILOT.md): sustituye a B04A; dos resultados por tabla, neutralización previa a secundarios y proyección desde las Características confirmadas. La tirada se conserva en el borrador y no altera los PC; la animación se reproduce por defecto y puede omitirse independientemente del movimiento ambiental. Textos ES/EN editables; traducción inglesa pendiente de revisión. No inicia B05. La entrega conserva `.gdignore`.
- [Guía de integración de la biblia](canon/visual_clanes/LEEME_COPILOT.md)
- [Inventario de referencias de alumnos](canon/visual_clanes/alumnos_referencias.csv) — nombres de archivos, no matrículas confirmadas.
- [Láminas de referencia de clanes](canon/visual_clanes/referencias/) — consulta, no recursos jugables.
- [Recursos y arquitectura visual de clanes pendientes](CLAN_ASSETS_PENDING.md)
- [SOURCES](lore/SOURCES.md)
- [ART_BIBLE](production/ART_BIBLE.md)
- [ASSET_REQUESTS](production/ASSET_REQUESTS.md)
- [AUDIO_BIBLE](production/AUDIO_BIBLE.md)
- [LOCALIZATION](production/LOCALIZATION.md)
- [TEST_PLAN](production/TEST_PLAN.md)
- [VOICE_CATALOG](production/VOICE_CATALOG.md)
- [ACADEMY_CALENDAR](systems/ACADEMY_CALENDAR.md)
- [ACADEMY_SUBJECTS](systems/ACADEMY_SUBJECTS.md)
- [COMBAT_SYSTEM](systems/COMBAT_SYSTEM.md)
- [CORRUPTION_SYSTEM](systems/CORRUPTION_SYSTEM.md)
- [EXAM_SYSTEM](systems/EXAM_SYSTEM.md)
- [GAME_RULES](systems/GAME_RULES.md)
- [INVENTORY_SYSTEM](systems/INVENTORY_SYSTEM.md)
- [NPC_SIMULATION](systems/NPC_SIMULATION.md)
- [PUZZLE_SYSTEM](systems/PUZZLE_SYSTEM.md)
- [QUEST_SYSTEM](systems/QUEST_SYSTEM.md)
- [RPG_PROGRESSION](systems/RPG_PROGRESSION.md)
- [SAVE_SYSTEM](systems/SAVE_SYSTEM.md)
- [SOCIAL_SYSTEM](systems/SOCIAL_SYSTEM.md)

Históricos en `reference_v2/`, textos originales en `lore/sources/`. No ejecutar prompts históricos. Los reportes activos del repo prevalecen sobre las copias de estado antiguas.

- [COPILOT_START_PROMPT](design/COPILOT_START_PROMPT.md)
