# Progreso del proyecto

Registro breve de cambios y próximos pasos. Se actualiza al cerrar cada bloque
de trabajo; no se genera automáticamente mientras los archivos cambian.

**Actualizado:** 2026-12-17

## Estado actual

UI0 integra el menú principal nativo V2 como entrada del proyecto; P0 sigue
accesible desde Nueva partida. Las regresiones UI0 y P0 pasan en headless, pero
la aceptación visual del menú sigue pendiente. GDD V3 es la referencia actual;
el detalle está en [IMPLEMENTATION_STATUS.md](IMPLEMENTATION_STATUS.md).

## Registro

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

## Siguiente

- Revisar visualmente el menú V2 a 1920×1080, 1280×720, ventana y pantalla
  completa; comprobar navegación/foco y guardar evidencia antes de aceptar UI0.
- Completar la revisión visual P0 en 1280×720 y pantalla completa, y registrar
  resultados antes de cerrar VS0.
- Triar los avisos de cierre con evidencia. No empezar VS1 hasta cerrar o
  aceptar explícitamente las comprobaciones pendientes de VS0.
