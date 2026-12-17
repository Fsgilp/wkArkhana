# Motor de reglas

Estado: especificación funcional inicial. Los contratos técnicos son propuestas reversibles; no equivalen a reglas canónicas.

## Decisiones vinculantes
- D009: Reglamento oficial.
- D010: Tres métodos oficiales disponibles; verificar variantes exactas.
- D011: No aplicar modificadores por edad al protagonista.
- D013: Reglas oficiales.
- D014: Reglas oficiales.
- D015: Reglas oficiales.
- D035: Reglamento oficial.
- D036: C Concentración, T Turno, A Ataque, M Movimiento, I Instantáneo.
- D037: Ocultos, visibles automáticos o manuales; mismas probabilidades.
- D038: Manual, automática o prioridades estratégicas por personaje; siempre legales.
- D039: Distancias y alcances oficiales.
- D041: Solo oficiales.
- D043: Según reglas oficiales; sin coste universal inventado.

## Reglas y límites
Características FUE, AGI, CON, INT, ITC, PRE. En versiones previas: generación 3D6, base y final 2×base; PC inicial 3D20, habilidades básicas a partir de atributos. Son referencias de trabajo, verificar fórmulas, mínimos, variantes y versión oficial antes de implementar. Terminología actual: Resistencia (no Cansancio), TR Arkhana; verificar equivalencias históricas. C Concentración, T Turno, A Ataque, M Movimiento, I Instantáneo. No asumir que acción C es acción completa genérica.
## Contratos técnicos
RuleSet versionado, DiceService inyectable y semilla para pruebas, RollRequest/Result, Modifier con fuente, ActionBudget, EffectResolver, ValidationResult. El modo de dados cambia presentación, no distribución ni resultados. Tiradas manuales usan el mismo motor y validación. Evitar duplicar reglas en UI. Pruebas deterministas de límites, pifias, empates, acciones, modificadores y efectos; fixtures no canónicas separadas.
## Bloqueos
Texto vigente completo, tablas de rasgos, TR, estados, costes y aprendizaje aún por importar. Los datos numéricos no aprobados no son valores por defecto de producción.
