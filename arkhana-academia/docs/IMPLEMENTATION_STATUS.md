# Estado de implementación

Última actualización: 2026-12-22.

## Resumen

**P0 técnico existente; UI0 implementado, creación V2 integrada y UI-DEATH
integrado como vista de prueba, todos con aceptación visual pendiente; VS0
auditado parcialmente.** El menú V2 nativo es la escena de entrada y Nueva
partida abre la creación V2 aislada. P0 conserva su acceso técnico desde el
launcher sin activarse desde el flujo de creación. Las regresiones headless
UI0, P0 y UI-DEATH pasan. El cierre headless conserva
avisos/errores de recursos/RID. GDD V3 sustituye a V2 como diseño funcional
vigente. No se añadió un motor paralelo ni se inició VS1.

El P0 añade jornada, presupuesto de tres visitas, mapa/selector, descanso y
persistencia del calendario, conservando el recorrido previo entre Dormitorio y
Herbolaria. La prueba headless permanente pasa; al cerrar Godot siguen
apareciendo avisos de recursos/RID pendientes de liberar. No se afirma que el
juego esté validado visualmente, terminado comercialmente ni que la historia
sea canon.

## Implementado

- Proyecto separado en `arkhana-academia`; no se modificó la aplicación Java ni
  otros proyectos existentes del workspace.
- Dormitorio y Sala de Herbolaria como Rooms de Popochiu con fondos SVG
  provisionales y polígonos de navegación.
- Aren controlable por point-and-click y Peludo como personaje interactivo.
- Fondos y props con sus texturas configuradas también en la propiedad exportada
  `PopochiuProp.texture`; sin ella, el setter del addon dejaba vacíos los
  `Sprite2D` al iniciar.
- Y-sort nativo de Popochiu, polígonos de pie/escala y regiones de profundidad
  que interpolan el tamaño del personaje; las plantas de primer plano pueden
  ocluir personajes.
- Diálogo de Peludo con opciones ramificadas; los subtítulos usan
  `PopochiuCharacter.say()`.
- Nota con pista, recogida idempotente de la llave, selección mediante la GUI
  nativa de nueve verbos y uso de la llave sobre la puerta.
- Acertijo Sol → Hoja → Luna: la secuencia errónea se reinicia; la llave no se
  consume hasta que se cumplen ambos requisitos; el acceso abre la segunda sala.
- Interacción final provisional con la planta y hotspot de vuelta al dormitorio.
- Guardado y carga manuales mediante la GUI/mecanismo de Popochiu. Los flags de
  progreso son datos serializables del autoload `Globals`.
- Corrección compatible con el addon sin editarlo: cada recurso de estado de
  habitación omite `interaction_polygon` de la serialización JSON. La geometría
  es parte de la escena, y Popochiu 2.2.1 serializaba sus arrays empaquetados
  anidados como texto, produciendo errores al cargar.
- Calendario provisional P0 en `DailySchedule`: tres visitas por jornada,
  periodos Mañana/Mediodía/Tarde, repetición de destino con coste, visita activa
  entre salas relacionadas, rechazo de una cuarta visita y descanso configurable
  que regresa al Dormitorio sin cobrar una visita.
- HUD con jornada y visitas; popup de mapa/selector accesible por botón o tecla
  M, selector integrado en el HUD, destinos deshabilitados si están bloqueados
  y acción de descanso.
- Localización inicial es/en mediante `TranslationServer`, selector en Ajustes
  y preferencia persistida en `user://settings.cfg`. Incluye los verbos,
  subtítulos, opciones de diálogo, calendario, descripciones e interacciones de
  esta fase; no se han grabado voces.
- Persistencia versionada integrada en `Globals.on_save()`/`on_load()` de
  Popochiu. La carga valida y normaliza índices enteros serializados como
  números JSON, y restaura la visita activa sin cobrar de nuevo.
- Runner headless permanente `tests/p0_regression.gd`, fuera de los autoloads
  de producción. Aísla sus datos de usuario y elimina el guardado temporal.
- `DailySchedule` comprueba la existencia de Rooms en el registro de Popochiu;
  no instancia Rooms desechables solo para validar destinos.
- GDD V3 es la referencia vigente; V2 se conserva como histórico. El puzle de
  runas, Aren y Herbolaria del P0 son provisionales/regresión técnica, no canon.
- Viewport lógico 1920×1080; ventana inicial 1280×720 con escalado canvas-items.
- Menú principal V2 implementado con controles nativos de Godot, fondo y logo
  aprobados, diseño adaptativo, efectos ambientales y navegación por
  teclado/ratón. Las acciones usan una fuente ampliada y escalable, comprobada
  en ES/EN a 1280×720 y 1920×1080 con el escalado del proyecto. El menú es la
  nueva escena principal; `MenuLauncher` conserva la entrada P0 al Dormitorio
  y carga mediante APIs de Popochiu.
- Textos del menú en `menu_strings.csv` con traducciones es/en importadas y
  comprobadas por Godot; créditos y atribuciones se leen de `credits.json`, y
  el texto de la licencia local se muestra desde el archivo OFL incluido.
  Opciones de pantalla, idioma y ambiente se gestionan desde el menú y sus
  preferencias son independientes de las ranuras de guardado.
- Opciones presenta controles y acciones compactos en azul y oro, con fuente
  escalable. Los desplegables de Opciones, Características y la GUI de nueve
  verbos comparten la gestión del cursor nativo y restauran el estado anterior
  al cerrarse. `tests/menu_options_regression.gd` pasó en Godot 4.7 headless y
  con render OpenGL; se revisaron capturas ES/EN a 1280×720 y 1920×1080 y
  ajustes con perfil aislado. La prueba simula selecciones y no sustituye la
  comprobación manual del puntero. Persisten los avisos de recursos al salir.
- Créditos utiliza el mismo diseño compacto de botones y fuente escalable;
  Licencia y Volver aparecen juntos cuando hay una sola licencia. Con varios
  grupos, cada licencia permanece junto a su atribución y el contenido se
  desplaza. La regresión comprueba navegación y geometría ES/EN a ambas
  resoluciones, también con varios créditos y licencias.
- Nueva partida y Cargar partida comparten tipografía escalable y acciones de
  alto contraste. El selector distingue ranuras válidas, incompatibles y
  vacías; las descripciones largas se ajustan y desplazan. Continuar conserva
  la carga directa de la partida válida más reciente. Las pruebas utilizan
  guardados ficticios en un perfil aislado.
- Runner `tests/menu_ui0_regression.gd`: comprueba importación de traducciones,
  cambio es/en, vistas de opciones/créditos/licencia, contenido editable CSV y
  JSON, validación de ranuras y lanzamiento de la partida P0 desde el menú.
- `docs/ASSET_REQUESTS.md` ampliado por categoría y
  `docs/ASSET_MANIFEST.csv` actualizado con los seis placeholders actuales.
- README actualizado con ejecución, controles, recorrido y límites.
- `game/gui/character_creation/` integra la identidad y el método de clan de
  la pantalla V2 con recursos entregados, atlas boy/girl, Cormorant, ayudas
  contextuales y localización ES/EN. Identidad, método y selector de clan
  comparten fondo oscurecido y paleta azul y oro con Aspecto modular; el fondo
  permanece estático y no hay control ni efecto de luz ambiental en creación.
  La preferencia general de movimiento se conserva sin cambios.
  Nueva partida abre esta escena aislada; no crea partidas ni asigna clan
  automáticamente. Los efectos de dificultad permanecen pendientes.
- Cuestionario de afinidad V1 integrado por autorización del autor, como
  orientación editorial, no como regla. Valida el banco frente al catálogo de
  14 clanes, baraja con RNG local una vez por intento y conserva respuestas
  y orden en el borrador temporal. Recalcula resultados con todos los empates.
  Cada recomendación confirma directamente el clan en el borrador y abre
  Aspecto; el catálogo sigue disponible para cualquier clan.
  No altera otros sistemas.
- Aspecto V1 y las variantes aprobadas de Phalantas se conservan como recursos
  históricos, pero su pantalla ya no forma parte del flujo.
- Editor modular V2 es la única pantalla de Aspecto por decisión del autor,
  sin argumento ni compilación de depuración. Usa cabezas, cuerpos y máscaras del paquete;
  perfil cosmético temporal y sin migración; 14 clanes y opciones comunes.
  La Ficha incluye el resumen B01 y las seis características iniciales B02;
  otras reglas de Ficha, capas de indumentaria, accesorios, sprites y aprobación artística final
  siguen pendientes. La vista vertical móvil todavía no tiene scroll adaptado.
  Las dos máscaras adicionales corrigen zonas de piel y puntos claros de la
  moldura del cuello, con un recorte localizado de sus bordes; no se modifican
  las ilustraciones. Se evita teñir como cabello las sombras de la mandíbula
  rodeadas de piel. El teñido preserva las
  sombras y refina los bordes de cabello solo en peinados configurados, sin
  aplicarlo al rapado. La unión cabeza-cuello sigue pendiente de validación
  artística. El retrato tiene marco redondeado y el fondo oscurecido comparte
  estilo con Identidad y Clan; capturas GPU revisadas a 1280×720 y 1920×1080,
  pendiente la revisión interactiva del autor. La fuente de Aspecto usa una
  copia escalable para evitar pixelación al ampliar el panel, sin cambiar las
  fuentes del resto de pantallas.
- Ficha B01 muestra nombre, sexo, dificultad, clan y emblema, selecciones de
  aspecto y el retrato modular existente, sin mostrar color de pelo para
  calvo. Volver conserva el borrador y la ruta; confirmar otro clan reinicia
  el aspecto según la política previa. No crea una partida ni calcula reglas.
  Textos ES/EN editables. Pantalla completa real a 1920×1080 y retorno a
  ventana comprobados para un perfil; aceptación visual interactiva pendiente.
- B02 añade a Ficha la generación explícita de las seis características con
  una o tres series y repetición opcional de unos. Conserva series, historial,
  método, asignación y confirmación en memoria; aplica los ajustes de clan y
  recalcula al cambiarlo. No genera partidas ni aplica otras reglas. La
  asignación por índice distingue resultados iguales y no mezcla series.
  La interfaz usa una fuente escalable propia; serie, foco, interruptor y
  opciones del desplegable tienen estados visuales diferenciados.
  Los desplegables nativos usan temporalmente el puntero del sistema y restauran
  el cursor anterior al cerrarse o salir de la creación.
- B02.1 presenta cada suma B02 con los D6 y seis SVG suministrados en un
  `SubViewport` con mundo propio. La única fuente de resultados sigue siendo
  el motor B02; no hay lanzamiento libre. El ojo morado del Muro es la cara 1,
  la H la 6 y las caras 2–5 llevan números dorados. Los símbolos son cosméticos.
  Los reintentos afectan visualmente solo al dado correspondiente. Velocidad
  ×1/×2, omisión y regreso a Ficha conservan el borrador; un historial inválido
  se conserva y se comunica, sin habilitar su confirmación. El componente de
  presentación tiene un contrato independiente del generador. Los textos y
  ayudas son editables en ES/EN.
- B02.1.1 sustituye solo la presentación visual: seis caras originales sobre
  mallas de cantos redondeados, tapete ilustrado, cámara en perspectiva,
  iluminación cálida, sombras de contacto simuladas y pulso desactivable para
  el ojo y la H. La disposición varía sin consumir azar de juego. Conserva
  generador, historial, cuatro modalidades, traducciones y navegación. La
  aprobación artística sigue pendiente.
- B02.2 añade un D20 de presentación reutilizable, con 20 caras originales,
  ojo para el 1 y H para el 20. Recibe de uno a tres resultados y su suma,
  sin generar azar ni aplicar reglas o cambios a la ficha. Reutiliza el tapete
  en un mundo separado con cámara propia; no modifica el D6. La escena
  `tests/preview_d20/preview.tscn` es solo para desarrollo y se ejecuta con F6.
- B03 reutiliza ese D20 en Ficha: tras confirmar Características se habilita
  Corrupción. Una única tirada de tres D20 y su suma natural se guardan en el
  borrador antes de animar, se muestran en Ficha y se conservan al consultar,
  retroceder o cambiar clan. Un nuevo borrador comienza sin tirada. El dato
  inicial no es un valor actual ni modifica partidas; no se aplican aptitudes,
  efectos o consecuencias posteriores. La velocidad se comparte con los D6,
  la animación se reproduce por defecto y puede omitirse con su botón; no
  depende de la preferencia de movimiento ambiental del menú. El audio usa el
  bus general. Textos y ayudas permanecen editables en ES/EN.
- B04 conjunto añade Ventajas y Desventajas después de Corrupción. El borrador
  guarda cuatro pares D6 y los secundarios activos únicos antes de animar.
  Neutraliza códigos entre tablas antes de resolver secundarios y conserva
  duplicados sin duplicar efectos. La presentación utiliza uno o dos D6
  ceremoniales independientes, el tapete HD, velocidad compartida, omisión
  voluntaria y el bus SFX. La animación se reproduce por defecto,
  independientemente del movimiento ambiental del menú. Cada fila aparece
  cuando se detienen sus dados; la neutralización solo se muestra cuando
  también se ha revelado la tirada opuesta. Ficha muestra la proyección calculada
  desde las características originales y el clan vigente; no modifica los PC.
  Los efectos condicionados y manuales quedan registrados para sus futuros
  sistemas. Los textos son editables en ES/EN; la traducción inglesa y la
  aprobación artística siguen pendientes. No se ha iniciado B05.
- La Ficha incorpora páginas de identidad/aspecto, características,
  corrupción y ventajas/desventajas conforme se completan. Solo permanece
  visible la acción de la siguiente tirada pendiente; los resultados
  completados se consultan sin reabrir su generación. La navegación conserva
  el borrador, los cambios de clan, el retrato y las proyecciones existentes.
  Los efectos, anulaciones y secundarios se leen en la página desplazable,
  con títulos dorados destacados; las cifras de características se amplían.
- La [biblia visual de clanes](canon/visual_clanes/BIBLIA_VISUAL_CLANES_V1.md)
  y sus referencias están indexadas. [CLAN_ASSETS_PENDING.md](CLAN_ASSETS_PENDING.md)
  documenta la arquitectura visual propuesta y los recursos de los 14 clanes,
  distinguiendo uniforme académico común y expedición. El selector directo
  muestra los datos de presentación y 28 conceptos aprobados, sin aplicar
  reglas; guarda la elección solo en memoria. No hay composición de capas ni
  contrato de guardado. La referencia de uniforme usa las cuatro variantes
  entregadas de Aldaleon/Portos por clan y sexo; el resto conserva el atlas
  común. No se modifica la tez por código.
- Emblemas V1 aprobados por el autor: los 14 recursos de creación se comparten
  entre lista, detalle y tarjetas de afinidad mediante una tabla visual por ID.
  Los cuatro restantes se conservan en documentación como reserva, sin
  incorporarlos al catálogo ni inferir equivalencias.

## Pruebas ejecutadas

| Comprobación | Resultado | Evidencia / alcance |
|---|---|---|
| Versión de motor | PASS | `4.7.stable.official.5b4e0cb0f`; ejecutable portable local |
| Importación headless | PASS con avisos | `Godot --headless --path <proyecto> --editor --import --quit`; código 0, sin errores de script |
| Inicio headless | PASS con avisos de cierre | La escena principal inicia; al salir hay avisos/errores de recursos `CanvasItem`, navegación y RIDs pendientes de liberar |
| Texturas y visibilidad de habitaciones/props | PASS headless | La regresión comprueba textura y visibilidad del fondo del Dormitorio y de Herbolaria, el tamaño lógico del fondo del Dormitorio y las texturas de la llave y la planta |
| Regresión de aventura e interacciones | PASS | `tests/p0_regression.gd` ejecuta la recogida de llave, pista, orden erróneo/correcto de runas, transición, planta, salida y movimiento hacia puntos de interacción dentro de las zonas transitables |
| Diálogos/subtítulos | PASS headless | El runner completa las líneas requeridas de la interacción; no es una aceptación visual del estilo o legibilidad |
| Inventario/llave | PASS | Llave añadida una vez, conservada ante requisitos incompletos y consumida al abrir la puerta |
| Calendario y mapa P0 | PASS headless | Inicio gratuito en Dormitorio, panel de mapa que abre/cierra, destino de Herbolaria deshabilitado hasta desbloquearlo, repetición que consume visita, visita activa entre salas, tres visitas, rechazo de la cuarta y reinicio al descansar |
| Guardado/carga de visita activa | PASS | Popochiu guarda y restaura día, franja, cupo e identidad del destino activo; slot 4 y directorio de prueba aislados y eliminados |
| Idiomas del juego | PASS parcial | Traducciones es/en registradas; prueba de cambio en vivo de verbos y botón del mapa. Falta revisión visual/editorial completa de todas las pantallas |
| Menú principal UI0 | PASS headless | `tests/menu_ui0_regression.gd`: escena y acciones nativas, cambio es/en, recursos de traducción CSV, opciones, créditos/JSON/licencia y acceso técnico directo a P0 |
| Texto y créditos editables del menú | PASS headless | Fixtures temporales aislados demuestran lectura de CSV/JSON; se comprueba la licencia OFL incluida. El menú se apoya en recursos importados; no se certifica una build exportada |
| Nueva partida desde el menú | PASS headless | La regresión de creación comprueba que la confirmación abre la escena V2 sin modificar guardados; todavía no inicia P0 |
| Creación V2 y selector | PASS headless | `tests/character_creation_v2_regression.gd`: 14 IDs, hashes y 28 regiones, cuatro variantes académicas y sus transiciones, ES/EN, foco, borrador, navegación y geometría lógica a 1280×720 y 1920×1080; sin aceptación visual interactiva ni prueba de pantalla completa real |
| Emblemas V1 | PASS headless | Las regresiones de creación y cuestionario verifican los 14 archivos, hashes, transparencia, identidad de textura y encaje en lista, detalle y recomendaciones, también con empates y ES/EN. No se ha revisado la composición interactiva en ventana ni pantalla completa. |
| Editor modular V2 | PASS parcial | Pantalla predeterminada sin flag; regresión funcional headless y muestras GPU de ojos, tez, puntas de cabello, rapado, moldura y camisa: PASS. Siguen pendientes revisión interactiva de las combinaciones, pantalla completa, móvil vertical y exportación. |
| Ficha inicial B01 | PASS parcial | `tests/character_sheet_regression.gd`: ambas rutas, cambios y retorno, ambos modelos, calvo, punk, tonos, nombre largo, ES/EN, foco y ausencia de cambios en partidas. Capturas GPU aisladas a 1280×720 y 1920×1080; pantalla completa real a 1920×1080 para un perfil. Aceptación visual interactiva pendiente. |
| Características B02 | PASS parcial | `tests/test_attributes.gd`: 215 comprobaciones del motor suministrado, incluidos los ajustes de los 14 clanes. `tests/character_attributes_regression.gd`: cuatro modalidades, rutas directa/cuestionario, asignación, error de dado deliberado, cambios de clan, idioma, geometría y ausencia de partidas. Capturas GPU ES/EN a 1280×720 y 1920×1080 y pantalla completa real para un perfil; aceptación interactiva pendiente. |
| Dados ceremoniales B02.1 | PASS parcial | `tests/ceremonial_dice_regression.gd`: seis orientaciones y recursos, historial inválido, reintentos, inmovilidad, velocidad y omisión. La regresión B02 comprueba las cuatro modalidades, orden, resultado, idioma, encaje, navegación y borrador; errores deliberados de proveedor e historial. `tests/ceremonial_dice_render_regression.gd`: OpenGL, caras, encaje durante rebotes, inicio de audio y capturas ES/EN a 1280×720 y 1920×1080. También pasan con GPU las regresiones de características y muestras de Aspecto. Pendientes audición, aceptación interactiva, pantalla completa real y exportación. |
| Dados ceremoniales B02.1.1 HD | PASS parcial | Godot 4.7: 215 comprobaciones B02, regresiones D6 y características PASS; `tests/ceremonial_hd_regression.gd` prueba 216 triples, límites proyectados máximos 0,7702 horizontal y 0,9063 vertical y separación mínima 2,8003. `tests/ceremonial_hd_render_regression.gd` comprueba 5-3-2, 4-4-4, repetición 1→5 con otros dados inmóviles y pantalla completa/ventana; render OpenGL y capturas ES/EN a 1280×720 y 1920×1080. Inicio de audio comprobado, escucha pendiente. Aprobación artística interactiva y exportación pendientes; persisten avisos y errores conocidos de recursos/RID al cierre. |
| D20 ceremonial B02.2 | PASS parcial | Godot 4.7: 8.000 ternas por omisión y 60 secuencias animadas, 0 fallos; orientación, caras opuestas, señales, validación y encuadre. Regresiones D6, D6 HD y B02 PASS. En GPU OpenGL se comprobaron escena F6, 1–3 dados, sumas 34 y 29, velocidad, omisión, entrada durante reproducción, sonido, destellos y pantalla completa/ventana; capturas de ambas resoluciones y las 20 caras en `../artifacts/B02_2/`. Se comprobó el inicio de los tres sonidos y el silenciamiento, no su audición. Revisión artística y exportación pendientes. Al cerrar persisten avisos de recursos/RID previos; tanto la ejecución directa de la escena D20 como el runner gráfico informan además de dos `ImageTexture` sin liberar, de origen no determinado. |
| Corrupción inicial B03 | PASS parcial | Godot 4.7: 8.000 combinaciones y ambas rutas de clan; bloqueo, doble pulsación, salida antes/durante/después, reconstrucción del panel, cambio de clan e idioma, nuevo borrador, velocidad compartida, omisión y foco. La animación por defecto y su omisión se comprueban con el movimiento ambiental del menú activo y desactivado; la API también permite omitirla explícitamente. `tests/b03_render_regression.gd` valida encaje, orientación, sonido iniciado/silenciado y capturas ES/EN a 1280×720 y 1920×1080 en `../artifacts/B03/`. Pendientes audición real, revisión interactiva y exportación. Persisten los avisos previos de recursos/RID al cierre. |
| Ventajas y Desventajas B04 | PASS parcial | Godot 4.7: 72 entradas, 1.296 cruces y 36 secundarios, sin errores; 42 casos de dados, límites proyectados 0,5254 horizontal y 0,9181 vertical, separación mínima 3,291. Ambas rutas, duplicados, neutralización, proyección, cambio de clan, reconstrucción, velocidad y omisión pasan. La animación se comprueba por defecto con el movimiento ambiental del menú activo y desactivado; la API también permite omitirla explícitamente. Render OpenGL: encaje ES/EN, nombres y efectos largos, Tab, ayudas, un D6 secundario, bus SFX y silencio; capturas en `../artifacts/B04/` a 1280×720 y 1920×1080. Regresiones previas headless, gráficas y Node pasan. Pendientes revisión de traducción inglesa, audición humana, revisión artística interactiva y exportación; siguen los avisos previos de recursos/RID al cierre. |
| Cuestionario de afinidad | PASS headless | `tests/clan_questionnaire_regression.gd`: validación del banco, 3.000 intentos deterministas, empates y 14 posibles líderes, entradas inválidas, borrador, recreación del control, ES/EN y geometría de preguntas a 1280×720 y 1920×1080. Los errores de validación son casos deliberados. Los dos tests Node facilitados también pasan; no hay revisión visual interactiva ni pantalla completa real. |
| Vistas de clan | PASS parcial | Capturas renderizadas aisladas de Irio a ambas resoluciones y montaje de 28 recortes; interacción manual en Godot NOT RUN. Las imágenes son conceptos estáticos con equipo ilustrativo. |
| Uniformes Aldaleon/Portos | PASS parcial | Cuatro PNG originales cotejados e inspeccionados en capturas renderizadas a 1280×720 y 1920×1080; interacción visual manual y aceptación del autor NOT RUN. |
| Revisión visual del menú V2 | NOT RUN | Pendiente comprobar composición, foco/teclado, mouse y animaciones a 1920×1080, 1280×720, ventana y pantalla completa frente a la referencia HTML |
| Profundidad | PASS parcial | Y-sort, polígonos y regiones de profundidad están configurados; oclusión/escala no revisadas en pantalla |
| Interacción visual con ratón | NOT RUN | No se pudo obtener una captura visual utilizable de la ventana Godot en esta sesión; las llamadas headless no certifican hitboxes percibidos ni presentación |
| Exportación Windows x64 | NOT RUN | No existe preset `Windows Desktop` ni se validó una build exportada |
| Voces y arte final | NOT RUN | No hay grabaciones ni assets aprobados; quedan placeholders |
| Aceptación visual del HUD y de las traducciones | NOT RUN | La regresión comprueba nodos, textos y recursos cargados, pero no sustituye la revisión dentro de una ventana renderizada |

Comando reproducible para la regresión P0 (desde la raíz del proyecto):

```powershell
& ".\tools\.local\godot-4.7\Godot_v4.7-stable_win64_console.exe" --headless --path . --script res://tests/p0_regression.gd
```

Comando reproducible para la regresión UI0:

```powershell
& ".\tools\.local\godot-4.7\Godot_v4.7-stable_win64_console.exe" --headless --path . --script res://tests/menu_ui0_regression.gd
```

La regresión UI0 finalizó con código 0 y `MENU_UI0_REGRESSION=PASS`. Comprueba
las traducciones nativas importadas desde CSV y las vistas del menú dentro del
árbol de escena, y valida el inicio de P0; no sustituye la aceptación visual.
Ambos runners todavía muestran advertencias/errores de recursos y RIDs al
cerrar Godot; no se declaran resueltos.

La suite se ejecutó con código de salida 0 y `P0_REGRESSION=PASS`. Usa un
directorio de usuario único, se niega a sobrescribir un slot preexistente y
elimina su guardado al terminar. El runner también verifica posiciones globales
de `walk_to_point` dentro de la navegación. No verifica la apariencia final del
HUD, el mapa o los textos en una ventana renderizada.

### Avisos conocidos de ejecución

- Popochiu indica que Aseprite no está configurado; no se necesita para estos
  SVG ni para ejecutar la demo.
- La importación muestra advertencias de UID de iconos del addon y usa sus rutas
  de texto como fallback.
- La regresión sigue terminando con código 0, pero Godot informa RIDs/recursos
  pendientes al cerrar. Se corrigió una fuente del runner: `R.get_instance()`
  crea una instancia completa de Room y no era adecuado para comprobar
  existencia; ahora `DailySchedule` consulta el registro de Popochiu. Los
  avisos bajaron, pero no desaparecieron.
- El addon `PopochiuWalkableArea` crea `region_rid_no_obstacles` con
  `NavigationServer2D.region_create()`. Su `_exit_tree()` libera los mapas, pero
  no se encontró una liberación explícita de ese RID en el addon. Esto puede
  explicar los `NavRegion2D` restantes; es una evidencia, no una confirmación de
  la causa de todos los avisos. El addon permanece intacto.
- Un inicio/cierre headless normal también produce avisos de recursos y un RID
  `NavRegion2D`, por lo que no todos los avisos provienen del runner. No se
  determina aquí su impacto durante una sesión visual.

## Arte y narrativa pendientes

- Todos los seis recursos en `assets/provisional/` son provisionales y deben
  reemplazarse según `docs/ASSET_REQUESTS.md`.
- Fondos actuales contienen geometría y etiquetas de demostración; pedir fondos
  limpios y objetos interactivos en capas independientes.
- Aren, la escena «La llave secreta», los diálogos y el acertijo son propuestas
  pendientes de aprobación del autor.
- El calendario, nombres de franjas, reglas de visita repetida y descanso
  temprano están marcados como provisionales/configurables; no se fijaron fechas
  canónicas, equivalencias de meses ni duración de jornada.
- El soporte de cues de voz está disponible en Popochiu, pero no se grabaron ni
  generaron voces; tampoco hay música ni efectos finales.
- No se ha inspeccionado la GUI a 1280×720/1920×1080 con ratón/teclado ni en
  pantalla completa.

## Próximos pasos

1. Aceptación manual con ratón/teclado a 1920×1080 y ventana reducida: fondo,
   HUD, selector de idioma, apertura/cierre del mapa, destinos bloqueados,
   descanso, movimiento, subtítulos, inventario, oclusión y guardado/carga.
2. Investigar los avisos de cierre del motor con una reproducción mínima y
   determinar su impacto; no ocultarlos ni atribuirles una causa sin evidencia.
3. Obtener aprobación de narrativa y recursos; sustituir placeholders y
   actualizar el manifest/licencias.
4. Diseñar P1 (progresión/academia) solo tras acordar reglas y datos canónicos;
   no implementar combate ni fechas oficiales como parte del P0.
5. Revisar la localización completa y preparar cues de voz tras aprobar el guion.
6. Crear preset/plantillas Windows coincidentes y probar una exportación limpia.

## Integración del menú principal UI0 — 2026-12-16

### Alcance realizado

- La entrada del proyecto es ahora `game/gui/main_menu/main_menu.tscn`, una
  escena nativa Godot con los recursos V2 aprobados. `MenuLauncher` abre la sala
  Dormitorio para una partida nueva o carga una ranura válida usando Popochiu.
- El menú construye sus cadenas desde `assets/ui/main_menu/data/menu_strings.csv`
  y registra las traducciones es/en. El archivo CSV también se importa a
  recursos nativos `Translation` de Godot.
- Las secciones y entradas de créditos vienen de
  `assets/ui/main_menu/data/credits.json`; las secciones vacías se omiten, se
  muestra la atribución de Cormorant Garamond y el usuario puede consultar la
  licencia OFL local.
- Las regresiones prueban apertura de opciones, créditos y licencia, recursos
  de traducción importados, fixtures CSV/JSON editables, compatibilidad de
  datos de guardado y la transición Nueva partida → Dormitorio. Se corrigió
  durante la validación un parseo roto en el menú y etiquetas que intentaban
  traducir una clave vacía.

### Validación UI0

| Comprobación | Resultado |
|---|---|
| `Godot --headless --path <proyecto> --script res://tests/menu_ui0_regression.gd` | Código 0, `MENU_UI0_REGRESSION=PASS` |
| `Godot --headless --path <proyecto> --script res://tests/p0_regression.gd` | Código 0, `P0_REGRESSION=PASS` |
| Opciones, créditos y licencia local | PASS headless |
| Traducciones importadas y cambio es/en | PASS headless |
| Lectura de CSV/JSON editables con fixtures | PASS headless |
| Lanzamiento de partida nueva a Dormitorio | PASS headless; no consume visita |
| Revisión visual / comparación con referencia | NOT RUN |
| Build exportada / inclusión de recursos en export | NOT RUN; no existe exportación validada |

Las ejecuciones headless de ambas regresiones terminan con código 0, pero
Godot aún emite avisos de `CanvasItem`, `ObjectDB`, navegación, texturas/fuentes
y recursos pendientes al cerrar. No se atribuye aquí una causa nueva ni se
declaran resueltos los avisos preexistentes. UI0 no completa ni cierra VS0 y no
implementa VS1.

### Condiciones pendientes

1. Aceptación manual del menú en 1920×1080 y 1280×720, ventana y pantalla
   completa; revisar composición, legibilidad, foco, navegación y efectos.
2. Confirmar visualmente los recorridos de créditos/licencia, opciones,
   confirmaciones, carga/continuar y retorno con ratón y teclado.
3. Validar exportación solo cuando exista un preset/plantillas compatibles;
   no reinstalar componentes ni afirmar que los recursos están empaquetados.
4. Mantener pendientes de VS0 —aceptación visual P0 y triaje de cierre— antes
   de considerar condiciones para VS1. VS1 no se inició.

## Corrección de arranque UI0 — 2026-12-17

La captura reportada mostraba la interfaz de verbos/HUD de Popochiu sobre el
menú y el fondo reducido/desplazado. La GUI de Popochiu puede emitir `shown`
durante la sala de arranque, y la `Camera2D` transforma cualquier escena
dibujada en el canvas del mundo. Sin modificar el addon, el menú ahora se
mantiene en un `CanvasLayer` 20, separado del canvas de cámara y por encima de
las capas de GUI/transición. La GUI permanece oculta mientras el menú vive;
`MenuLauncher` la restaura cuando Dormitorio está activo.

| Comprobación | Resultado |
|---|---|
| Menú y fondo cubren el viewport activo | PASS en regresión headless |
| GUI Popochiu permanece oculta al recibir `G.show_interface()` en el menú | PASS en regresión headless |
| Menú permanece en coordenadas de pantalla por encima de las capas Popochiu | PASS estructural en regresión headless (`CanvasLayer` 20 y rect del viewport) |
| Nueva partida entra en Dormitorio y restaura la GUI de Popochiu | PASS en regresión headless; visita inicial gratuita |
| Regresión UI0 | Código 0, `MENU_UI0_REGRESSION=PASS` |
| Regresión P0 | Código 0, `P0_REGRESSION=PASS` |
| Arranque de escena principal | Código 0; quedan avisos de recursos/RID al cierre |
| Inspección visual posterior al arreglo | NOT RUN; las pruebas headless no confirman la presentación final en ventana |

La aceptación visual posterior a este segundo arreglo sigue pendiente. La
prueba headless no reproduce una captura de ventana y no confirma por sí sola el
resultado visual. Las comprobaciones VS0 previamente pendientes siguen abiertas;
no se inició VS1.

## Diálogos adaptables y licencia desplazable — 2026-12-17

La revisión de la vista de licencia encontró que el panel se posicionaba como si
su anclaje fuera superior izquierdo aunque estaba anclado al centro; esto podía
desplazarlo fuera del área utilizable. Además, el texto largo no tenía un área
de scroll externa con una acción Volver fija. Se cambió el panel a anclaje
superior izquierdo y su colocación ahora se calcula en el centro. Opciones,
carga, créditos, licencia y confirmaciones comparten cabecera y pie fijos con
un cuerpo desplazable; rueda del ratón y Page Up/Down/Home/End recorren el
cuerpo, y Escape actúa incluso si un control de texto tenía foco.

| Comprobación | Resultado |
|---|---|
| Panel modal dentro del viewport | PASS en regresión headless |
| Scroll vertical de texto OFL y rueda sobre el área visible | PASS |
| Acción Volver permanece visible al desplazarse | PASS |
| Volver desde licencia y Escape hasta cerrar el modal | PASS |
| Regresión UI0 | Código 0, `MENU_UI0_REGRESSION=PASS` |
| Regresión P0 | Código 0, `P0_REGRESSION=PASS` |
| Inicio headless | Código 0; se mantienen avisos de recursos/RID al cierre |
| Revisión manual en ventana/resoluciones | Pendiente; no afirmada por pruebas headless |

## Centrado de la cámara de juego — 2026-12-17

La captura de Dormitorio mostraba el fondo en la esquina inferior derecha. La
causa era que las salas P0 miden exactamente 1920×1080, por lo que la rutina de
Popochiu que amplía límites para salas grandes no los actualizaba; la cámara
conservaba los límites retro 320×180 definidos por el addon. En `_on_room_entered`
de Dormitorio y Herbolaria, cuando la sala coincide con la resolución lógica,
se restauran los límites de proyecto de la cámara (0,0–1920,1080). No se editó
Popochiu y las salas de mayor tamaño conservan el comportamiento nativo del
plugin.

| Comprobación | Resultado |
|---|---|
| Límites de cámara Dormitorio | PASS: 0,0–1920,1080 |
| Límites de cámara Herbolaria | PASS: 0,0–1920,1080 |
| Regresión P0 completa | Código 0, `P0_REGRESSION=PASS` |
| Aceptación visual del encuadre | Pendiente; el runner headless no valida la ventana renderizada |

## Auditoría VS0 contra V3 — 2026-12-16

### Entorno y pruebas actuales

- **Godot:** `4.7.stable.official.5b4e0cb0f`, verificado con el ejecutable
  portable existente. **Popochiu:** `2.2.1`, verificado en
  `addons/popochiu/plugin.cfg`; addon habilitado en `project.godot`. No se
  reinstaló nada.
- **Runner P0:** `Godot_v4.7-stable_win64_console.exe --headless --path
  <proyecto> --script res://tests/p0_regression.gd`; código 0,
  `P0_REGRESSION=PASS`. Cubre GUI es/en, mapa bloqueado, fondos, llave, runas,
  transiciones, visita diaria y guardado/carga aislados.
- **Inicio de escena:** `Godot_v4.7-stable_win64_console.exe --headless --path
  <proyecto> --quit-after 10`; código 0. No constituye una prueba visual.
- **Cierre verbose:** 14 errores `Cannot get path of node as it is not in a
  scene tree`; además, 13 RIDs `CanvasItem`, 54 instancias `ObjectDB`, 7
  recursos, 1 `NavRegion2D`, 1 textura, 10 recursos de texto y 1 font siguen
  referenciados al salir. Los mensajes ocurren durante el cierre, sin un
  backtrace que identifique la llamada GDScript; impacto durante juego normal
  no establecido.
- **Visual:** `NOT RUN`. Computer Use no pudo capturar la ventana de Godot
  (solo expuso su barra de título). La ejecución de la tarea de VS Code fue
  interrumpida por actividad del usuario; no se forzó foco ni se declaró
  aceptación visual.
- El directorio del proyecto no contiene metadatos Git (`git status` no está
  disponible); no hay diff de control de versiones para comparar.

### Discrepancias y límites frente a V3

- `DailySchedule` aún es el calendario P0 de dos destinos y contador genérico:
  no representa los 14 meses, 210 días ordinarios, día Auguste ni meteorología
  fija especificados en V3. Las franjas actuales son datos técnicos P0, no
  reglas canónicas.
- La demo conserva Dormitorio/Herbolaria, Aren y el puzle Sol→Hoja→Luna como
  fixtures de regresión. V3 los identifica como propuestas; no deben presentarse
  como asignatura, historia o canon aprobados.
- El guardado probado cubre la partida P0 y la visita activa; no implementa aún
  el contrato completo D093 de guardado rápido/automático, perfiles e
  importación/exportación entre cursos.
- La vertical slice completa de V3 (pasillo, patio, Pomo, clase, diario,
  combate, etc.) no está implementada. Es trabajo posterior y queda fuera de
  VS0; no se inició VS1.

### Puerta para VS1

1. Ejecutar y registrar T02 manualmente a 1280×720 y pantalla completa:
   escalado, fondos, movimiento/ratón, oclusión, HUD/mapa, subtítulos,
   localización e inventario/guardado.
2. Triage de los errores/RID de cierre: reproducir y determinar causa o dejar
   aceptación explícita del riesgo; no ocultar los avisos.
3. Mantener el P0 como regresión y definir en VS1 los contratos de perfil,
   calendario y guardado contra V3, sin convertir fixtures P0 en canon.

## Integración UI-DEATH — 2026-12-17

Se integró la propuesta aprobada como una escena nativa e independiente. La
escena principal sigue siendo el menú UI0 y no existe aún un evento oficial de
muerte conectado; no se alteraron reglas, estado P0 ni guardados al mostrar la
pantalla. Para la prueba visual, abrir
`game/gui/death_screen/death_screen_preview.tscn` en Godot y ejecutar la escena
actual (F6).

### Recursos e implementación

- Ilustración de la propuesta copiada sin recomprimir a
  `assets/ui/death_screen/segador_trigal.jpg` (1672×941, JPEG).
- Traducciones editables ES/EN en
  `assets/ui/death_screen/data/death_strings.csv`, cargadas por el helper
  compartido `GameLocale.register_csv_translations`; Cormorant Garamond y la
  paleta se reutilizan desde los recursos/tema de UI0, sin duplicar la fuente.
- La escena combina un lienzo a pantalla completa, velo de aparición,
  resplandor de ojos, dos capas de niebla shader y 48 partículas
  ligeras. Los controles de repetición, movimiento y pantalla completa son
  propios de esta escena; el movimiento y pantalla completa leen/actualizan las
  preferencias ya existentes de UI0. El inicio de la animación se difiere hasta
  que Godot aplica el tamaño final del viewport para evitar el ajuste inicial
  de la ilustración.
- Cargar vuelve al menú y abre su selector real de ranuras de Popochiu/UI0. Si
  no hay una ranura compatible muestra el aviso traducible de UI-DEATH. Volver
  regresa al menú normal. Ninguna acción elimina o sobrescribe una partida.

| Comprobación | Resultado |
|---|---|
| Importación de recursos y escaneo del proyecto | Código 0; JPEG/CSV importados; avisos UID/Aseprite de Popochiu ya conocidos |
| Escena, capa, ilustración y tipografía | PASS en regresión headless |
| Traducciones de muerte ES/EN y aviso de guardados incompatibles | PASS en regresión headless |
| Preferencia UI0 de movimiento reducido | PASS estructural: niebla, partículas y pulsación de ojos quedan desactivados; el fondo permanece fijo |
| Inicio de animación tras aplicar layout | PASS en regresión headless; la apariencia en ventana debe confirmarse manualmente |
| Cargar → selector UI0; volver → menú UI0 | PASS en regresión headless; no se carga ni modifica una ranura |
| Inicio headless normal | Código 0; `project.godot` sigue apuntando al menú UI0 |
| Regresión UI-DEATH | Código 0, `DEATH_SCREEN_REGRESSION=PASS` |
| Regresión UI0 | Código 0, `MENU_UI0_REGRESSION=PASS` |
| Regresión P0 | Código 0, `P0_REGRESSION=PASS` |
| Comparación visual con HTML a 1920×1080 y 1280×720 | NOT RUN; las regresiones headless no validan composición renderizada |
| Evento oficial de muerte y conexión a reglas de juego | No implementado; fuera del alcance autorizado |

Comando para repetir UI-DEATH:

```powershell
& ".\tools\.local\godot-4.7\Godot_v4.7-stable_win64_console.exe" --headless --path . --script res://tests/death_screen_regression.gd
```

La importación y los tres runners aún producen algunos avisos/errores de RID,
ObjectDB y recursos pendientes al cerrar, como las regresiones existentes. No
se investigaron ni atribuyeron a esta integración. La revisión manual en una
ventana gráfica sigue pendiente; no se declara fidelidad visual aceptada.
