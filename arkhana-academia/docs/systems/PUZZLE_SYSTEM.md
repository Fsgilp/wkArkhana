# Puzles, interacción y pistas

Estado: especificación funcional inicial. Los contratos técnicos son propuestas reversibles; no equivalen a reglas canónicas.

## Decisiones vinculantes
- D056: Personalidad, memoria, reconocimiento, conversación, permisos y puzles canónicos.
- D066: Puzles, minijuegos y evaluaciones combinan ambas.
- D085: Exploración/diálogos autónomos; solicitud de acciones; control táctico con límites de personalidad.
- D086: Híbridos clásicos, lógica, inventario, RPG, Arkhana, compañeros, Peludos, Pomos y entorno; alternativas cuando proceda.
- D087: Solo integradas en mundo: conversaciones, libros, exploración, diario y personajes; sin botón de solución.
- D088: Nueve verbos y acciones contextuales, inventario, poderes y compañeros.
- D089: Exploración, investigación, puzles, entrenamiento y conversación si efectos oficiales lo permiten.
- D090: Aprendizaje completo mediante clases, profesores, compañeros, manuscritos, investigación y práctica; reglas oficiales.
- D091: Reintentos, complicaciones, cierre de oportunidades y rutas alternativas según contexto.

## Contratos
PuzzleDefinition: id, precondiciones, rutas, acciones, conocimiento/objeto/poder necesario, resultado, consecuencias, pistas diegéticas, posibilidad de reintento, fuente. Separar estados de escena y progreso lógico. Los nueve verbos (Abrir, Cerrar, Dar, Recoger, Mirar, Hablar, Usar, Empujar, Tirar) se combinan con acción contextual y selección de inventario/poder/compañero. Verificar verbos reales existentes antes de tocar GUI.
No botón de pista o solución. Las ayudas provienen del mundo y diario de conocimientos adquiridos. Mantener puzles clásicos y alternativas cuando proceda; garantizar ruta de fin de curso para todos los clanes, no acceso universal a secretos. Pomo exige esencia/permisos, poder respeta efecto oficial. Fallo puede cambiar ruta, no duplicar objetos ni bloquear curso. Tests de rutas, condiciones, pistas, reintento, guardado y regresión Sol→Hoja→Luna.
