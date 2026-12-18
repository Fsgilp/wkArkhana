# ARKHANA — UI-CREATE / Selección directa del clan V1

## Alcance y aprobación
El autor confirmó el sistema C de vestimenta: uniforme académico común durante las clases y ropa propia de clan en aventuras/expediciones. Registrar la decisión como adenda del GDD y enlazar `DIRECCION_ARTISTICA_CANON.md` en el índice de contexto; no modificar numeración D001–D100 ni decisiones previas no afectadas. Esta propuesta permite revisar el diseño visual y los datos del clan. Integrarla tras la aprobación visual del autor. No es el flujo de creación completo.

## Fuentes normativas
- Notion, JdR / 2. Creación de personaje / Clanes: https://app.notion.com/p/e4c31faed66d4d489d36fb761afc4a4b
- Resumen de Clanes: https://app.notion.com/p/2adffd3facc98071a0cafa571598e4f3
- Decisiones D001–D018, D023; GDD V3; estado actual del proyecto.
- Las descripciones breves son paráfrasis y traducciones propuestas de las fuentes. Los valores reglamentarios se muestran sin reinterpretar ni aplicar. Nomenclatura inglesa pendiente de validación.
- El JSON `clans_catalog.json` es un catálogo de presentación, no implementación del motor de reglas. Los colores RGB de las muestras son aproximaciones artísticas, no códigos canónicos.
- 14 clanes autorizados en Año I: 7 Clásicos (Phalantas, Helena, Kali, Irio, Orfeo, Alauri, Vessa), 4 Elementales (Aldaleon, Brisea, Portos, Dominari), 2 Natura (Vendhimia, Firan), 1 Oscuro (Orestes). Excluir Hire, Auguste, Chronos y Sentimiento de la selección y del futuro cuestionario.
- No hay emblemas oficiales en este paquete. No inventarlos ni atribuir significado mecánico a colores. El morado queda prohibido según la regla artística.

## Integración propuesta
1. Leer primero el índice de contexto, GDD, PROGRESS.md e IMPLEMENTATION_STATUS.md; revisar la implementación local UI-CREATE V2 y la localización existente. No recrear UI0, UI-DEATH, P0 ni escenas de creación ya funcionales.
2. El HTML representa la pantalla de selección directa, no debe incrustarse en el juego. Crear una escena/control nativo Godot o reutilizar el panel de paso Clan, conservando el borrador de identidad (nombre, sexo, dificultad) y el estado de navegación. La vista independiente permite alternar chico/chica para inspeccionar arte; en el juego el sexo proviene del borrador y se modifica en Identidad, no mediante un segundo contrato.
3. En «Elegir directamente», abrir la pantalla de catálogo. Los clanes se agrupan por tipo y son seleccionables. Mostrar apodo, tipo Arkhana, descripción, bonificadores, penalizadores y colores según los datos. Mantener claro el clan explorado frente al confirmado. Al pulsar Elegir clan, actualizar solamente el borrador con su ID estable; no aplicar modificadores ni persistir una partida todavía. Volver conserva identidad y elección. No conectar a ficha/aspecto definitivo hasta contar con sus contratos; no inventar cuestionario.
4. Si ya hay catálogo central, reconciliarlo con los datos de este JSON; evitar fuentes paralelas, reglas duplicadas o IDs divergentes. Localización a través de `clan_selection_strings.csv` (es/en). Respetar idioma guardado; si no existe preferencia, español por defecto. No traducir los identificadores internos ni las abreviaturas de características sin validación del autor.
5. Conservar la estética de salón, oro y azul pizarra, tipografía Cormorant y animación ambiental. Sin texto de prototipo, etiquetas de versión ni debug en pantalla. El diseño muestra una vista del uniforme común y una alternativa de ropa Phalantas como prueba. Para otros clanes mostrar uniforme común y deshabilitar la vista de ropa de clan con explicación contextual. No simular vestimentas mediante una imagen equivocada. Revisar la regla cromática.
6. Reutilizar los recursos V2 instalados; no duplicar fondo, atlas académico o fuente. Importar únicamente el atlas nuevo de Phalantas si se aprueba; ambas texturas son 1536×1024 RGBA, región chico (0,0,768,1024), chica (768,0,768,1024). Mantener transparencia; no crear capas de armas ficticias. Arte generativo de prueba, no sprites animados finales.
7. Ayudas de campos y penalizadores accesibles por ratón y foco de teclado, respetar Escape, no bloquear las acciones. Mantener accesibilidad y opciones de resolución/movimiento existentes. El selector ES/EN y el de sexo del HTML sirven para revisar la referencia; evitar duplicarlos si el juego ya controla estos valores.
8. No enlazar con guardado de perfil definitivo ni aplicar los modificadores. Futura ficha debe consumirlos de forma validada y una sola vez (característica base cuando proceda). Los detalles sobre la reserva de Arkhana, acción M, elección de una habilidad de Arte/Música, resistencias, doble daño y particularidades sociales son reglas, no simples multiplicadores genéricos.

## Validación
- Pruebas a 1280×720 y 1920×1080; mantener los 14 clanes accesibles, textos sin cortes, selección clara y múltiples idiomas.
- Cambiar clan, volver y preservar borrador. Confirmar no crea partida; rutas sin implementar siguen explícitamente pendientes.
- Comprobar ambos atlas de Phalantas, mantener ropa académica común; la vista de ropa del resto no muestra un arte incorrecto.
- Excluir los cuatro clanes no disponibles; no inventar poderes iniciales, nombres de emblemas, rasgos ni reglas de ropa.
- Verificar movimiento reducido, teclado, ratón, foco y tooltips. Ejecutar regresiones P0/UI0/UI-DEATH/UI-CREATE si existen. Informar resultados reales y actualizar PROGRESS.md e IMPLEMENTATION_STATUS.md. La demo HTML no equivale a una ejecución validada en Godot.

## Siguientes trabajos
Aprobar estilo de la ropa de expedición Phalantas y el diseño de pantalla. Resolver los emblemas oficiales desde materiales de autor. Producir ropa de expedición de los otros 13 clanes (26 variantes chico/chica), con sus rasgos canónicos; después abordar cuestionario, personalización y ficha.
