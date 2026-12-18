# Prompt operativo — UI-CREATE / vista de ropa de clan aprobada
## Objetivo único
Completar las **vistas previas del selector de clanes existente** con 28 diseños aprobados (14 pares chico/chica), sin reescribir pantallas, lógica de creación, reglas ni guardados. Los atlas NO son sprites ni componentes modulares.

## 1. Lecturas previas y auditoría
- Lee ARKHANA_CONTEXT_INDEX.md, GDD V3, DESIGN_DECISIONS, PROGRESS.md, IMPLEMENTATION_STATUS.md, CLAN_ASSETS_PENDING.md (si existe), BIBLIA_VISUAL_CLANES_V1.md, esta adenda y `clan_field_previews.json`.
- Inspecciona la estructura real del proyecto Godot y el selector que ya existe. Identifica el borrador de identidad (sexo/nombre/dificultad), clan inspeccionado vs clan confirmado, catálogo reglamentario, idioma y modo de vista uniforme/expedición.
- Conserva las escenas y archivos que ya funcionan. NO reemplazar el catálogo de reglas con el manifiesto visual. No cambiar el conjunto de clanes, sus nombres internos ni añadir otros.
- Si no existe todavía selector directo funcional, implementa solo el panel del selector directo según la especificación de selección V1 ya instalada, sin inventar toda la creación del personaje.

## 2. Integración de recursos
- Los 14 WebP de `assets/field_previews/` se encuentran en la carpeta de recepción `docs/integration/clan_field_previews_v1/`. Copiar a la estructura de recursos activos del proyecto, preferentemente dentro de la carpeta de character creation ya existente. Mantener un solo recurso activo por clan; el atlas Phalantas anterior podrá quedar como referencia no activa, no sobrescribirlo sin copia/revisión.
- Reconciliar cada entrada con el ID oficial del catálogo existente, no con traducciones de nombres. Añadir mapa visual de rutas de producción (`res://...`) y regiones, o ampliar el campo `field_preview` existente sin romper su contrato; si el campo solo recibe ruta, utilizar junto a él una tabla de regiones. Registrar los IDs y assets de los 14.
- Usar las regiones explícitas del manifiesto como `Rect2(x,y,w,h)` en el equivalente nativo `AtlasTexture` o selección de región existente. 13 atlas tienen dos mitades de 768×1024; **Irio no**: chico=(0,0,752,1024), chica=(752,0,784,1024). No aplicar corte uniforme en x=768 en Irio. No estirar ni recortar manos, sombreros, instrumentos o armas.
- Mostrar la figura del sexo del borrador; si el usuario vuelve atrás para cambiarlo, refrescar la vista correspondiente. Evitar duplicar la decisión de sexo en el flujo.
- Ajustar la previsualización al mismo alto óptico con preservación de aspecto, base cercana al suelo y espacio suficiente para sombreros, cintas, armas e instrumentos. Fondo, tipografía, colores de interfaz, accesibilidad y opciones de movimiento quedan como están.
- Mantener la vista actual de uniforme común y volver visualizable la expedición de los 14 clanes. Si las variantes de tono de piel no existen para el uniforme de Aldaleon/Portos, no mostrarlas como avatar personalizado válido: etiquetar como referencia genérica del uniforme o dejar en pendiente esa vista personalizada. No modificar por código de manera inventada la tez, ni usar un tinte global que afecte ropa y pelo. Informar al autor.
- Las imágenes son estáticas, con accesorios/poderes dibujados. Si ya existe movimiento ornamental de la UI, mantenerlo y respetar la opción de movimiento reducido. No simular animaciones de combate ni presentar como arma equipada el elemento ilustrado. Las partes no se pueden separar con estos atlas.
- Mantener internacionalización: cualquier nuevo texto de UI pasa por el sistema ES/EN existente. El idioma guardado sigue siendo el del usuario; no introducir etiquetas de prototipo.

## 3. No hacer todavía
- Nada de cambios de características, métodos de generación, cuestionario de clan, ventajas/desventajas, equipo inicial, combate, guardado ni fichas no aprobadas.
- No asumir que una ilustración da un Arkhánico, que la elección del arma depende del sexo, ni que todas las cartas se corresponden con alumnado de primero.
- No generar sprites mediante recortes de brazos/cabello, inventar nuevas imágenes, aplicar recolores globales ni añadir dependencias.
- No reconstruir pantallas ya aprobadas. No modificar el addon Popochiu.

## 4. Pruebas y aceptación
- Los 14 IDs existentes tienen asset de expedición correcto y ambas figuras del atlas son accesibles. Excluir clanes no jugables.
- Vista de expedición: comprobar 28 combinaciones; no mostrar otro clan, regiones incorrectas, corte de accesorios ni restos del otro modelo. Probar específicamente mano de Irio, sombrero y guantelete Orestes, capa y escudo Phalantas, armas de energía Helena y cadenas Orfeo.
- Comprobar Aldaleon V2 moreno y Portos moreno más oscuro, sin intercambio de archivos; V2 Orfeo sin arco/espada.
- Cambiar clan, alternar ropa, volver, conservar el borrador y la navegación. No crear partida ni aplicar modificadores. Teclado, ratón, foco y tooltips, movimiento reducido.
- Validar a 1280×720 y 1920×1080 con span de arte e interfaz suficiente. Comprobar ES/EN y preferencias.
- Ejecutar regresiones headless existentes UI-CREATE, P0, UI0, UI-DEATH cuando existan; informar códigos y resultados reales. La visual manual en Godot es condición independiente; marcar NOT RUN si no se puede realizar, no fingir aprobación. No dar por resueltos los avisos previos del motor.
- Si el proyecto tiene tests de catálogo/recursos, comprobar recursos de 14 clanes, regiones por sexo, dimensiones no nulas, paths existentes y consistencia con el catálogo central. Añadir test del mapa visual si encaja con sus convenciones.

## 5. Informe y cierre
- Actualizar PROGRESS.md, IMPLEMENTATION_STATUS.md, ARKHANA_CONTEXT_INDEX.md y el apartado de arte del GDD mediante referencia a ADENDA_ARTISTICA_APROBADA.md, sin reescribir decisiones previas.
- Actualizar CLAN_ASSETS_PENDING.md: los 28 **estudios conceptuales** están aprobados; comprobar y registrar si cada preview se integra con éxito. Mantener como pendientes los sprites y animaciones modulares, retratos, capas de personalización, variantes de uniforme por rasgos (sobre todo Aldaleon/Portos), equipo independiente y los contratos técnicos de dimensiones/anclajes.
- Al finalizar, entregar lista de cambios, pruebas realizadas, discrepancias y las dimensiones/rutas exactas necesarias para los siguientes recursos. No saltar a otra fase. Esperar instrucciones del autor.
