# Hoja de ruta incremental

Estado: especificación funcional inicial. Los contratos técnicos son propuestas reversibles; no equivalen a reglas canónicas.

## Decisiones vinculantes
- D100: Vertical slice completo antes de producir todo el curso.
- D012: Primer curso completo; posteriores cursos vendidos por separado; formato comercial pendiente.
- D063: Importación opcional del perfil y mundo entre cursos; inicio independiente posible.

| Hito | Alcance | Dependencia | Puerta de salida |
|---|---|---|---|
| VS0 | Auditoría, P0 y revisión visual | Proyecto existente | Regresión y checklist; registrar avisos |
| VS1 | Contratos de datos, calendario, perfil y guardado | VS0 | Migración y pruebas de estados |
| VS2 | Pasillo, patio, Pomo, Peludo y compañero | VS1, diseño aprobado | Navegación, diálogo y relación persistente |
| VS3 | Una clase, diario, puzle y pistas | VS2, canon de clase | Recorrido verificable y consecuencias |
| VS4 | Combate táctico y poderes de prueba aprobados | VS1–3, reglas vigentes | Turnos, alcance, defensa, victoria/derrota |
| VS5 | Arte, sonido, localización y cinemática | VS2–4 | Aceptación audiovisual y licencias |
| VS6 | Exportación, QA y demo | VS0–5 | Build Windows, pruebas y aceptación autor |
| A1 | Contenido restante año I | VS6 | Calendario completo, 12 materias y rituales |
| A2+ | Cursos siguientes | A1 y contrato de continuidad | Importación verificada, canon correspondiente |
## Trabajo de Copilot
Una tarea por sesión. Leer instrucciones y archivos vinculados. Auditar antes de cambiar. Entregar diff resumido, pruebas ejecutadas con comando y resultado, pendientes, archivos tocados y siguiente tarea. No iniciar siguiente hito automáticamente. Priorizar tareas pequeñas y evitar gastar contexto en todos los documentos a la vez. No instalar, publicar, hacer push ni modificar proyectos vecinos sin autorización.
## Registro
Actualizar PROGRESS.md e IMPLEMENTATION_STATUS.md existentes con hechos verificados, sin reemplazar su historia. No declarar PASS por compilación si la prueba requiere interacción visual.
