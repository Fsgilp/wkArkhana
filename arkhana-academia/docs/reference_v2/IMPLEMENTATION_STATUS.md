# Estado de implementación

Última actualización: 2026-12-16.

## Resumen

**Demo original y el incremento P0 del GDD v2 implementados; aceptación visual
y exportación pendientes.** La fase ejecuta con Godot 4.7 Standard y utiliza
las Rooms, Characters, Hotspots, Props, navegación, diálogos, inventario, GUI y
save/load nativos de Popochiu 2.2.1. Conserva la interfaz de nueve verbos y
ofrece español e inglés. No se añadió un motor paralelo.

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
- GDD v2 conservado en `docs/ARKHANA_GAME_DESIGN_DOCUMENT_V2.md`; arquitectura,
  alcance y solicitudes de assets actualizados para el P0.
- Viewport lógico 1920×1080; ventana inicial 1280×720 con escalado canvas-items.
- `docs/ASSET_REQUESTS.md` ampliado por categoría y
  `docs/ASSET_MANIFEST.csv` actualizado con los seis placeholders actuales.
- README actualizado con ejecución, controles, recorrido y límites.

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
| Profundidad | PASS parcial | Y-sort, polígonos y regiones de profundidad están configurados; oclusión/escala no revisadas en pantalla |
| Interacción visual con ratón | NOT RUN | No se pudo obtener una captura visual utilizable de la ventana Godot en esta sesión; las llamadas headless no certifican hitboxes percibidos ni presentación |
| Exportación Windows x64 | NOT RUN | No existe preset `Windows Desktop` ni se validó una build exportada |
| Voces y arte final | NOT RUN | No hay grabaciones ni assets aprobados; quedan placeholders |
| Aceptación visual del HUD y de las traducciones | NOT RUN | La regresión comprueba nodos, textos y recursos cargados, pero no sustituye la revisión dentro de una ventana renderizada |

Comando reproducible para la regresión P0 (desde la raíz del proyecto):

```powershell
& ".\tools\.local\godot-4.7\Godot_v4.7-stable_win64_console.exe" --headless --path . --script res://tests/p0_regression.gd
```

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
