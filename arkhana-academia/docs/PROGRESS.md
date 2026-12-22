# Progreso del proyecto

Registro breve de cambios y próximos pasos. Se actualiza al cerrar cada bloque
de trabajo; no se genera automáticamente mientras los archivos cambian.

**Actualizado:** 2026-12-22

## Estado actual

UI0 integra el menú principal nativo V2 como entrada del proyecto; Nueva partida
abre la creación V2 aislada. P0 conserva su acceso técnico desde el launcher,
pero todavía no se inicia desde el flujo incompleto de creación.
La Ficha muestra el borrador cosmético y permite generar las seis características
iniciales de B02 en memoria; permite volver a Aspecto y no guarda el personaje.
UI-DEATH está integrado como escena de prueba
aislada, sin evento de muerte oficial ni cambios al arranque. Las regresiones
UI0, P0 y UI-DEATH pasan en headless; la aceptación visual sigue pendiente.
GDD V3 es la referencia actual; el detalle está en
[IMPLEMENTATION_STATUS.md](IMPLEMENTATION_STATUS.md).

## Registro

### 2026-12-22 — B02.2 D20

- Integrado el D20 de presentación, sus 20 SVG y la licencia DejaVu; reutiliza
  el tapete existente con cámara independiente. Recibe resultados externos y
  no modifica el D6, las características ni la ficha. La escena de desarrollo
  `tests/preview_d20/preview.tscn` se abre con F6; no está en el juego normal.
- Godot 4.7: 8.000 ternas y 60 animaciones D20 sin fallos; regresiones D6,
  HD y características PASS. La prueba GPU cubre controles, sonidos,
  pantalla completa, ejemplos y capturas a 1280×720 y 1920×1080 en
  `../artifacts/B02_2/`; también pasan las dos pruebas gráficas D6.
- Pendientes la escucha real y aprobación artística. Persisten avisos de
  recursos/RID al cerrar; la escena D20 y su runner gráfico informan además de
  dos `ImageTexture` sin liberar, de origen no determinado. B03 no implementado.

### 2026-12-22 — B02.1.1 HD

- Integrado el parche visual suministrado: D6 de cantos curvos, tapete
  ilustrado, sombras simuladas y pulso para el ojo y la H. Se conservan el
  motor B02, los SVG, las traducciones, la navegación y los controles.
- Godot 4.7: 215 comprobaciones del motor, regresiones D6 y características,
  y prueba HD de 216 triples PASS. También pasan Ficha, creación,
  cuestionario y Aspecto. Render OpenGL y capturas ES/EN a 1280×720 y
  1920×1080; comprobados 5-3-2, repetición 1→5, modo de pantalla completa
  y vuelta a ventana mediante pruebas automatizadas. El inicio de audio se
  comprueba, pero falta escucharlo. Persisten los avisos previos de recursos
  y RID al cerrar los runners. Aprobación artística interactiva pendiente.

### 2026-12-22 — B02.1

- Integrada la presentación tridimensional de los dados suministrados en
  Características: reproduce en orden los historiales B02, muestra el resultado
  al detenerse y anima solo los dados que se repiten. Velocidad ×1/×2, omisión
  y regreso a Ficha no modifican ni regeneran tiradas. No se ha implementado B03.
- Godot 4.7: regresiones D6, motor B02, cuatro modalidades, Ficha, creación,
  cuestionario y Aspecto PASS. Render OpenGL y capturas ES/EN a 1280×720 y
  1920×1080 PASS; el sonido sintético inicia la reproducción, pero falta
  comprobarlo auditivamente. Pendientes aceptación interactiva y pantalla
  completa real de esta presentación. Persisten los avisos previos de recursos
  y RID al cerrar los runners.

### 2026-12-22 — Cursor en desplegables

- Los desplegables de características muestran el puntero del sistema mientras
  están abiertos, sin duplicar el cursor de Popochiu. Al cerrarlos o salir de
  creación se recupera el estado anterior del cursor.
- Regresiones de características, Ficha, creación, cuestionario y Aspecto:
  PASS en Godot 4.7. Apertura y cierre del desplegable comprobados también con
  render real, incluido Escape; pendiente revisión interactiva del autor.

### 2026-12-22 — Legibilidad de características

- Mejorada la nitidez de la fuente de B02 y de sus desplegables. Los botones
  distinguen acciones, foco y serie seleccionada; el interruptor y los
  indicadores de selección muestran estados diferenciados. Al abrir un
  desplegable se oculta la ayuda para no superponerla.
- Regresiones de características, Ficha, creación, cuestionario y Aspecto:
  PASS en Godot 4.7. Capturas GPU ES/EN a 1280×720 y 1920×1080 y contenido
  del desplegable revisados; pendiente aceptación interactiva del autor.

### 2026-12-22 — B02

- Integrado el motor suministrado para las cuatro combinaciones de series y
  repetición de unos, historial de dados, reparto por índice y los ajustes de
  características de los 14 clanes. La Base provisional tiene mínimo 1 y el
  Final inicial es el doble. No se aplica edad, dificultad ni otros sistemas.
- Las tiradas y asignaciones se mantienen en el borrador; cambiar de clan
  recalcula sin volver a tirar. No se ofrece regeneración voluntaria, guardado
  ni inicio de partida.
- Motor: 215 comprobaciones PASS; integración de las cuatro modalidades,
  Ficha B01, creación, cuestionario y Aspecto: PASS en Godot 4.7 headless.
  Capturas GPU ES/EN a 1280×720 y 1920×1080 y pantalla completa real para un
  perfil: comprobadas. La aceptación interactiva del autor sigue pendiente.
  El error de dado inválido en la regresión es deliberado; persisten avisos y
  errores de recursos/RID al cierre ya registrados.

### 2026-12-22 — B01

- Implementada la Ficha inicial, accesible desde selección directa o
  cuestionario de clan. Reutiliza el retrato modular y conserva identidad,
  dificultad, clan y aspecto en memoria al volver. Cambiar de clan mantiene
  la política previa de valores iniciales; no inicia P0 ni crea partidas.
- Aclarada D026 en el índice: clases ordinarias voluntarias y convocatorias de
  grupo por el tutor obligatorias salvo impedimento justificado.
- Regresiones de Ficha, creación, cuestionario y Aspecto: PASS en headless;
  muestras GPU de Aspecto y capturas aisladas de Ficha en ES/EN a 1280×720 y
  1920×1080: PASS. Pantalla completa real a 1920×1080 y retorno a ventana:
  PASS para un perfil; aceptación visual interactiva pendiente. Persisten los
  avisos previos de RID al salir.

### 2026-12-21 (actualización)

- Corregida la nitidez de los textos de Aspecto mediante una copia escalable
  de la fuente, sin modificar las otras pantallas. Regresiones y capturas GPU
  a 1280×720 y 1920×1080: PASS; pendiente revisión del autor.
- Por decisión del autor, Aspecto modular V2 es la única pantalla de creación
  para los 14 clanes, sin flag de desarrollo. Se conservan las ilustraciones
  anteriores; Ficha y el guardado del aspecto siguen pendientes.

### 2026-12-21

- Unificado el estilo de Identidad, método y selector de clan con Aspecto
  modular, con fondo oscuro, dorados, textos ampliados y botones coherentes.
  Eliminados el botón y efecto de luz ambiental solo en creación; la preferencia
  general se conserva. Oculto el aviso de cuestionario no disponible cuando
  este sí está operativo. Regresiones y capturas GPU: PASS; revisión del autor
  pendiente.
- Editor modular experimental: retrato con marco redondeado y detalle dorado,
  placa de clan y uniforme, controles de vista destacados y fondo oscurecido
  inspirado en el HTML. Regresiones de creación y aspecto: PASS; capturas GPU
  a 1280×720 y 1920×1080. Pendiente revisión interactiva del autor.

### 2026-12-20

- Afinadas las sombras de mandíbula y los bordes del cuello del editor modular:
  no se tiñen como cabello las sombras rodeadas de piel y se recortan zonas
  puntuales de las máscaras complementarias. Las ilustraciones originales no
  cambian. Pruebas de píxeles GPU y revisión de capturas de ambos modelos y
  seis peinados en dos tonos; pendiente validación artística interactiva.
- Afinado el borde claro sobre la moldura dorada y el teñido de puntas del
  cabello en el editor modular, protegiendo los peinados rapados. Las
  ilustraciones originales no se modifican. Regresiones funcionales y muestras
  GPU: PASS; capturas de ambos modelos revisadas con máscaras importadas. La
  revisión interactiva y la aceptación artística siguen pendientes.
- Revisión del editor modular tras observaciones del autor: mayor contraste de
  etiquetas, protección de la esclerótica y ajuste parcial de la máscara del
  iris. Render real y muestras de píxeles: PASS en dos modelos; revisión
  interactiva y todas las combinaciones: pendientes. La línea de mandíbula y
  el encaje con el cuello siguen pendientes de validación artística.
  El control de luz ambiental se identifica como tal; no anima al personaje.
- Corregida la piel sin máscara en el cuello de ambos uniformes del editor
  modular, con dos máscaras de datos complementarias; los recursos originales
  permanecen intactos. Revisadas composiciones de los 12 peinados con tez muy
  oscura y de los diez tonos con ambos modelos mediante diagnóstico de imágenes;
  no equivale a una revisión del render interactivo de Godot.
- Integrado el editor modular V2 como candidato exclusivamente experimental:
  activación explícita de desarrollo, 14 clanes, dos modelos, seis peinados,
  paletas, tres formas de ojos y vistas de cuerpo/retrato sincronizadas. El
  Aspecto aprobado sigue siendo el predeterminado; no hay migración ni guardado.
  Los recursos del candidato no tienen aprobación artística final.
- Verificados hashes y dimensiones de 28 recursos, máscaras importadas sin
  pérdida, anclajes y geometría lógica en cuatro resoluciones ES/EN. Las siete
  regresiones Godot relacionadas pasan en headless; persisten avisos previos
  de recursos/RID al cierre. Las capturas renderizadas posteriores no sustituyen
  la revisión visual interactiva ni la comprobación en pantalla completa.
- El autor ha aprobado mediante revisión visual interactiva la pantalla Aspecto
  y las dos variantes de Phalantas. Sus tres presets por sexo quedan habilitados
  también para producción, con uniforme y expedición, textos ES/EN y ayudas.
  La disponibilidad, el preset inicial, rasgos, regiones y recursos se configuran
  por clan; solo Phalantas está configurado. No se sustituye arte entre clanes.
  Ficha, guardado y personalización modular siguen pendientes; la elección de
  aspecto existe solo en memoria.
- Importación y regresiones headless de Aspecto, creación, cuestionario, UI0,
  UI-DEATH y P0: PASS, código 0; persisten avisos previos de recursos/RID al
  cierre. Probadas las 12 combinaciones, hashes, retorno, cambios de identidad,
  recursos ausentes, configuración y geometría lógica ES/EN. La aceptación
  visual procede del autor; no se ha validado una exportación de producción.

### 2026-12-19

- Incorporados los 14 emblemas oficiales aprobados en el selector y los
  resultados; los otros cuatro permanecen reservados. La lista usa una columna
  para conservar legibles nombres y símbolos. Pasan las regresiones headless de
  cuestionario, creación, UI0, UI-DEATH y P0; verificados hashes, transparencias
  y geometría ES/EN a 1280×720 y 1920×1080. La presentación interactiva en
  ventana y pantalla completa no se ha revisado. Persisten los avisos previos
  de recursos/RID al cierre.
- Ajustadas las afinidades para destacar clan y mote, con rasgos más compactos.
  Elegir una recomendación confirma el clan sin abrir el catálogo; un aviso fijo
  indica que Aspecto aún no está disponible. Se conserva «Ver los 14 clanes».
  Las regresiones de cuestionario y creación pasan en headless; la revisión
  visual interactiva sigue pendiente.
- Por solicitud del autor, integrado el cuestionario orientativo V1 como
  controles nativos, con banco y traducciones ES/EN editables. Conserva el
  intento en memoria, incluye empates y permite elegir cualquiera de los 14
  clanes mediante el selector existente. No aplica reglas ni guarda partida;
  aspecto y ficha siguen pendientes.
- Pruebas Godot headless de cuestionario, creación, UI0, UI-DEATH y P0: PASS,
  código 0; también pasan los dos tests Node de referencia. Se verificó
  geometría lógica de preguntas ES/EN a 1280×720 y 1920×1080, no una revisión
  visual en ventana ni pantalla completa. Persisten avisos/errores previos de
  recursos y RID al cerrar; los errores de entradas inválidas de la prueba del
  cuestionario son deliberados.

### 2026-12-18

- Integradas las cuatro vistas académicas entregadas de Aldaleon y Portos,
  según clan inspeccionado y sexo. Al volver a Identidad se muestra la variante
  del clan confirmado; expedición y demás clanes conservan sus recursos. Las
  cuatro regresiones headless pasan (código 0) con avisos previos de RID; se
  revisaron capturas aisladas de las cuatro variantes a 1280×720 y 1920×1080.
  La aceptación visual interactiva y la pantalla completa real siguen pendientes.
- Integrado el selector directo nativo V1 con el catálogo de 14 clanes y las
  28 vistas de expedición aprobadas; Irio utiliza sus regiones particulares.
  La elección permanece en el borrador y no aplica modificadores ni guarda
  partida; en esa etapa el cuestionario y aspecto seguían pendientes. El uniforme
  era una referencia genérica sin variantes de tez Aldaleon/Portos.
  La adenda artística está indexada; las cuatro regresiones headless pasan
  con código 0 y persisten los avisos previos de recursos/RID. Revisadas
  capturas renderizadas aisladas y montaje de los 28 recortes; la interacción
  manual en Godot y la pantalla completa real quedan pendientes.
- Indexada la biblia visual de clanes, sus 141 referencias y láminas. Revisada
  la creación actual y preparada la arquitectura documental de apariencia y el
  [inventario de recursos pendientes](CLAN_ASSETS_PENDING.md): uniforme común
  separado de expedición, variantes y animación por aprobar. Sin cambios en
  pantallas, lógica, guardados ni recursos jugables.
- Integrada la creación V2 como escena nativa aislada: identidad, chico/chica,
  dificultades temporales y elección del método directo/cuestionario. Se
  conserva el borrador al volver de Clan a Identidad sin crear partida ni
  asignar clan.
- Importados el fondo y el atlas entregados, con dos regiones `768×1024`,
  Cormorant, movimiento reducido y textos ES/EN editables. Nueva partida pasa
  por esta escena antes de cualquier inicio P0 futuro.
- Registrada la regla cromática vinculante: el morado queda prohibido en
  ropajes, telas, ojos y rasgos ordinarios ajenos al Muro y sus lokis.
  En esa fase el catálogo aún estaba pendiente; preguntas, atributos y efectos
  concretos siguen pendientes.
- Corregidos errores de inicialización de la vista previa y del runner V2.
  Con Godot 4.7 pasan las regresiones headless de creación, UI0, P0 y UI-DEATH;
  arranque principal y vista previa también terminan con código 0. Persisten
  los avisos previos de recursos/RID al cierre. La geometría lógica se comprobó
  a 1280×720 y 1920×1080; la revisión renderizada y la pantalla completa real
  siguen pendientes.
- Ampliados textos, campos, botones y ayudas de creación, conservando Cormorant
  y la paleta azul y oro. Comprobadas capturas renderizadas de Identidad y Clan
  en un viewport aislado y geometría ES/EN a ambas resoluciones. Las regresiones
  de creación, UI0, P0 y UI-DEATH pasan en headless; siguen pendientes la
  aceptación visual del autor y la prueba de pantalla completa real.
- Equilibrado el espacio vertical del formulario junto a sus ayudas. Eliminado
  el zoom continuo de los fondos de creación y muerte; se conservan una luz
  ambiental suave en creación y la niebla, partículas y ojos del Segador.
  Las regresiones comprueban fondos inmóviles y movimiento reducido; una prueba
  renderizada comparó los píxeles de los fondos durante 1,2 s en ambas
  resoluciones lógicas. La pantalla completa real sigue pendiente.
- Ampliadas verticalmente las opciones de elección de clan. La ayuda no se
  abre por el foco automático al entrar o volver: aparece al interactuar y se
  muestra en un espacio propio sin ocultar el título ni las opciones. Se
  mantiene disponible mediante foco de teclado.

### 2026-12-16

- Corregida la asignación de texturas de fondos y props para que permanezcan
  visibles al iniciar las habitaciones.
- Mejorada la interfaz del mapa: los destinos bloqueados aparecen deshabilitados
  y el panel se cierra al descansar.
- Verificado el inicio de la escena y la regresión P0: `P0_REGRESSION=PASS`.
- Siguen pendientes la revisión visual en ventana, la exportación y la revisión
  de los avisos de recursos/RID al cerrar Godot.

### Auditoría VS0 — 2026-12-16

- Confirmadas las versiones locales Godot 4.7 y Popochiu 2.2.1; regresión P0
  `PASS`, código 0.
- Inicio headless correcto, pero el cierre registra errores de rutas de nodos y
  recursos/RID sin causa confirmada.
- Revisión visual `NOT RUN`: no fue posible obtener una captura utilizable y
  VS Code detectó interacción del usuario; no forcé el foco.
- El calendario P0 no modela todavía los 14 meses, 210 días ordinarios ni el
  día Auguste de V3. Aren, Herbolaria y el puzle de runas siguen siendo
  provisionales, no canon.

### Integración UI0 — 2026-12-16

- Integrado el menú V2 como escena principal nativa de Godot. Nueva partida
  transiciona al Dormitorio P0; las escenas y mecánicas P0 se conservaron.
- Añadidas pruebas headless de vistas de opciones/créditos/licencia,
  traducciones CSV importadas y editables, créditos JSON y entrada real a P0.
- Corregidos el parseo de una línea del menú y la creación de etiquetas de
  créditos/partidas sin clave de localización.
- Verificado `MENU_UI0_REGRESSION=PASS` y `P0_REGRESSION=PASS`, ambos con
  código 0. Godot aún informa recursos/RID pendientes al cerrar.
- Revisión visual a 1920×1080, 1280×720, ventana y pantalla completa:
  `NOT RUN`. No se declara aceptación visual ni build exportada. No se inició
  VS1.

### Corrección de arranque UI0 — 2026-12-17

- Corregido el solapamiento de la GUI de Popochiu sobre el menú: Popochiu puede
  solicitar que su GUI se muestre durante la inicialización de la primera sala;
  ahora el menú la mantiene oculta hasta que se inicia P0.
- El launcher muestra la GUI de juego solo después de confirmar que Dormitorio
  está activo; la prueba confirma que el menú queda limpio y P0 recupera su GUI.
- La regresión comprueba que la escena y el fondo aprobado ocupen el viewport.
  UI0 y P0 pasan; el arranque headless conserva avisos de recursos/RID.
- La validación visual posterior al arreglo sigue pendiente; no se afirma que
  la captura esté aceptada ni que VS0 haya quedado cerrado.

### Corrección de composición en pantalla UI0 — 2026-12-17

- La nueva captura mostró que ocultar la GUI no bastaba: `Camera2D` transformaba
  la escena de menú al compartir el canvas del mundo con la sala de Popochiu.
- Aislada la escena de menú en `CanvasLayer` 20, por encima de las capas GUI y
  transición de Popochiu, para mantener el fondo y los controles en coordenadas
  de pantalla.
- Regresiones UI0 y P0: `PASS`. La prueba confirma `CanvasLayer`, viewport
  completo, GUI de Popochiu oculta en menú y restaurada en P0.
- Aún pendiente la confirmación visual del usuario tras volver a ejecutar.

### Ventanas de menú y licencia — 2026-12-17

- Corregida la colocación de paneles: el diálogo usa anclaje superior izquierdo
  con posición calculada en el centro del viewport, evitando que el anclaje
  centrado desplace el rectángulo fuera de pantalla.
- Todas las vistas modales comparten área de contenido desplazable y una zona
  fija para acciones principales; la licencia admite rueda, Page Up/Down,
  Home/End, Escape y botón Volver.
- `MENU_UI0_REGRESSION=PASS`: prueba geometría del panel, rueda en licencia,
  acción fija al desplazarse, volver a créditos y salir con Escape.
- `P0_REGRESSION=PASS`; el arranque headless funciona. La revisión manual de
  todas las vistas a distintas resoluciones aún está pendiente.

### Centrado de salas P0 — 2026-12-17

- Corregida la cámara de Dormitorio y Herbolaria: las dos salas tienen el mismo
  tamaño que el viewport lógico, por lo que Popochiu no reemplazaba sus límites
  retro predeterminados de 320×180. Ahora recuperan los límites de proyecto
  1920×1080 para centrar la cámara en toda la sala.
- La regresión P0 verifica límites completos en ambas salas y pasa. No se
  modificó el addon Popochiu; revisión visual final del encuadre pendiente.

### Integración UI-DEATH — 2026-12-17

- Implementada la escena nativa del Segador en `game/gui/death_screen/`, con
  CanvasLayer de pantalla, ilustración aprobada, Cormorant Garamond reutilizada,
  paleta de UI0, texto editable ES/EN, entrada cinematográfica, ojos, niebla y
  partículas.
- Los botones de carga abren el selector real de ranuras de UI0; el retorno
  vuelve al menú sin modificar partidas. Si no hay ranuras compatibles, el
  selector muestra el aviso localizable de la pantalla de muerte.
- El movimiento ambiental y el modo de pantalla completa reutilizan las
  preferencias `main_menu_settings.cfg` de UI0. La escena no se conecta a P0
  ni altera la escena principal; `death_screen_preview.tscn` permite probarla
  de forma aislada desde Godot (F6).
- La entrada ahora espera a que Godot aplique el tamaño final del viewport
  antes de iniciar el zoom y el velo cinematográfico, evitando animar durante
  el ajuste inicial de anclajes.
- La regresión `DEATH_SCREEN_REGRESSION=PASS`; también pasan las regresiones
  UI0 y P0. Las tres se ejecutaron headless; la comparación visual manual a
  1920×1080 y 1280×720 sigue pendiente.

## Siguiente

- Revisar visualmente el menú V2 a 1920×1080, 1280×720, ventana y pantalla
  completa; comprobar navegación/foco y guardar evidencia antes de aceptar UI0.
- Abrir `game/gui/death_screen/death_screen_preview.tscn` y comparar el
  encuadre, texto y animaciones con la maqueta a 1920×1080 y 1280×720.
- Completar la revisión visual P0 en 1280×720 y pantalla completa, y registrar
  resultados antes de cerrar VS0.
- Triar los avisos de cierre con evidencia. No empezar VS1 hasta cerrar o
  aceptar explícitamente las comprobaciones pendientes de VS0.
