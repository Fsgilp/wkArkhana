# Simulación de PNJ

Estado: especificación funcional inicial. Los contratos técnicos son propuestas reversibles; no equivalen a reglas canónicas.

## Decisiones vinculantes
- D054: Asistente personal dinámico con rutinas, ayuda y vínculo.
- D055: Narrativa; identidad, aspecto y personalidad variables, persistentes.
- D056: Personalidad, memoria, reconocimiento, conversación, permisos y puzles canónicos.
- D057: Día, franja, clima, luna, relaciones y eventos.
- D058: Información progresiva mediante observación, diálogo y diario; sin omnisciencia.
- D074: Evolución autónoma y acontecimientos coherentes con edad.
- D075: Identidades iniciales fijas y authored; sin generación procedural de compañeros.
- D076: 70 o más; muchos ambientales, algunos ganarán relevancia después.
- D077: Dinámico según vivencias y afinidades.
- D079: Inicial escrita, evolución dinámica por vivencias y corrupción.
- D080: Híbrida: relevantes detallados, ambientales simplificados.
- D082: Ecosistema autónomo conforme a reglas, incluso posible transformación en loki.
- D083: Muerte, desaparición, abandono y secuelas persistentes; proteger canon.
- D084: Compañeros asignados o invitados; aceptan, rechazan o negocian.
- D085: Exploración/diálogos autónomos; solicitud de acciones; control táctico con límites de personalidad.
- D094: Clanes, decisiones, Peludo, relaciones, eventos y PNJ dinámicos; canon fijo.

## Diseño técnico
Simulación discreta por franja/evento; identidad fija separada de estado dinámico. Tres niveles propuestos: relevantes detallados, secundarios según necesidad, ambientales agregados. No instanciar 70+ actores simultáneamente. Mantener historial al cambiar nivel de detalle. Agenda considera fecha, clima, clase, obligaciones, relaciones, estado y destino; resolver conflictos de forma reproducible. Materializar actores de Room activa. Conocimiento progresivo de rutinas, no mapa omnisciente.
Eventos PNJ-PNJ escritos con condiciones, persistencia e impacto en personalidad, progresión, corrupción y disponibilidad. No asignar destinos protegidos sin validar canon. Al cargar, no repetir ticks/eventos aplicados. Pruebas de determinismo, cambio de franja, ausencia, promoción de relevancia y rendimiento con roster sintético de 70+ etiquetado.
