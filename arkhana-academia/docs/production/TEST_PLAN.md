# Plan de pruebas y aceptación

Estado: especificación funcional inicial. Los contratos técnicos son propuestas reversibles; no equivalen a reglas canónicas.

## Decisiones vinculantes
- D100: Vertical slice completo antes de producir todo el curso.
- D093: Manual, rápido, automático, ranuras, perfiles e importación/exportación entre cursos.
- D097: Arquitectura multilingüe de textos, interfaz, subtítulos y voces; incorporación progresiva.

| ID | Prueba | Criterio |
|---|---|---|
| T01 | Regresión P0 | Runner existente PASS y salida 0 |
| T02 | Visual | Ratón, fondos, HUD, oclusión, escalado, pantalla completa |
| T03 | Calendario | Tres visitas, cuarta rechazada, descanso, carga sin coste |
| T04 | Puzle | Rutas válidas, fallo, sin duplicación ni pista externa |
| T05 | Social | Aceptar/rechazar, información parcial, persistencia |
| T06 | Académico | Evaluación específica, nota y consecuencias |
| T07 | Combate | Iniciativa, acciones, alcance, defensa, objetivos |
| T08 | Guardado | Perfiles, autosave, migración, archivo corrupto |
| T09 | Localización/audio | es/en, fallback, mezcla, legibilidad |
| T10 | Exportación | Windows x64, arranque y recorrido de build |
| T11 | Recursos | Investigar avisos RID con reproducción y logs |
## Comando reportado P0
```powershell
& ".\tools\.local\godot-4.7\Godot_v4.7-stable_win64_console.exe" --headless --path . --script res://tests/p0_regression.gd
```
Verificar ruta y versión local. Estados PASS/FAIL/NOT RUN/BLOCKED, comando y evidencia. El informe previo PASS no prueba ejecución actual ni calidad visual. No ocultar avisos. Pruebas de dominio con fixtures, integración y aceptación manual; no modificar partidas reales. Definition of Done: requisitos aprobados, regresión, revisión, sin errores críticos, documentación y aprobación autor cuando aplique.
