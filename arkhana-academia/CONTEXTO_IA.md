# ARKHANA: La Academia — contexto de trabajo para IA

**Instantánea:** 22-12-2026. **Proyecto Godot:** directorio que contiene este
archivo y `project.godot`. El repositorio Git contiene además otros directorios:
no confundir su raíz con la raíz de este proyecto.

Esta guía permite orientarse sin depender de conversaciones anteriores. Resume
el funcionamiento, las decisiones y las limitaciones conocidas, pero no
sustituye el código, las instrucciones del encargo vigente ni las fuentes de
canon enlazadas: antes de modificar algo, contrasta el área afectada. Si solo
se entrega este archivo fuera del repositorio, no incluye el código ni los
recursos y no permite verificar su estado o ejecutar el proyecto.

## Mantenimiento obligatorio

Después de cada cambio del proyecto, actualiza este archivo en la misma tarea:
estado efectivo, arquitectura y rutas afectadas, decisiones relevantes, pruebas
realmente ejecutadas y pendientes. Corrige o sustituye información obsoleta en
vez de acumular contradicciones. Actualiza también los documentos específicos
exigidos por `AGENTS.md` o el encargo. No anotes como ejecutada una prueba que
no se haya ejecutado ni conviertas una propuesta en decisión aprobada.

Consulta `git status` antes de editar y conserva el trabajo ajeno. No hagas
commits, push, instalaciones ni avances al siguiente bloque sin autorización.
El encargo actual puede acotar qué se modifica; no ejecutes automáticamente los
prompts de paquetes históricos.

## 1. Qué es y dónde está

- Aventura gráfica 2D point-and-click del universo original Arkhana, para
  Windows, con Godot Standard 4.7, GDScript y Popochiu 2.2.1.
- El proyecto está en `arkhana-academia/`; su entrada es
  `game/gui/main_menu/main_menu.tscn`. Godot usa GL Compatibility.
- Viewport lógico 1920×1080, ventana inicial solicitada de 1280×720 y escalado
  `canvas_items`, aspecto `expand`.
- En el equipo documentado el Godot portable está en
  `tools/.local/godot-4.7/`; no se presupone que exista en otra máquina.
  `addons/popochiu/` es una dependencia incluida y habilitada.
- Código e identificadores técnicos en inglés; documentación para el autor y
  contenido español en español de España. La interfaz admite español e inglés.

## 2. Fuentes y decisiones

1. `AGENTS.md`: instrucciones técnicas y de trabajo del proyecto.
2. `docs/ARKHANA_CONTEXT_INDEX.md`: índice del canon, decisiones y paquetes
   relevantes. Consulta los documentos pertinentes a la tarea concreta.
3. `docs/design/ARKHANA_GDD_V3.md`, `docs/design/CANON_DECISIONS.md` y
   `docs/design/DESIGN_DECISIONS_001_100.md`: diseño vigente y decisiones;
   V2 se conserva como histórico. No asumir que una propuesta es canon.
4. `docs/IMPLEMENTATION_STATUS.md`: implementación, evidencia y límites;
   `docs/PROGRESS.md`: historial. Sus entradas antiguas describen el momento
   en que se escribieron y pueden decir que un bloque posterior no existía.
5. `docs/ARCHITECTURE.md`, `docs/ART_STYLE.md`, `docs/TOOLCHAIN.md` y
   `tests/README.md`: arquitectura, dirección visual, entorno y pruebas.
6. `docs/integration/`: especificaciones y paquetes históricos de cada bloque.
   Sus `.gdignore` impiden importar demos como parte del juego. No quitarlos ni
   utilizar las demos como fuente de verdad del runtime.

Ante una contradicción, comprueba decisiones aprobadas, fecha, código y estado
vigente; pregunta al autor cuando no haya una resolución fundada. No inventes
reglas, efectos de dificultad, características de clanes o contenido narrativo.
Las clases ordinarias son voluntarias (D026); las convocatorias oficiales de
grupo del tutor son obligatorias salvo impedimento justificado. No extrapolar.

### Identidad visual y reglas

- Fantasía pictórica con personajes anime 2D; UI azul noche, oro y crema,
  tipografía Cormorant, ayudas contextuales y estados de control claros.
- Agrupar acciones relacionadas, con botones visualmente diferenciados,
  legibles y coherentes con Opciones/Licencia. Mantener navegación por ratón
  y teclado, foco visible y escalado en 1280×720 y 1920×1080.
- Regla cromática del autor: el morado y sus variantes se reservan al Muro de
  Oscuridad y sus lokis. No utilizarlos en telas, uniformes, accesorios
  textiles, ojos, cabello ni rasgos ordinarios ajenos a ellos. No inventar
  consecuencias por el color. Véase
  `docs/integration/character_creation_v2/DIRECCION_ARTISTICA_CANON.md`.
- Arkhana usa exclusivamente D6 y D20: no añadir D4, D8, D10, D12 ni D100.
  Los dados ceremoniales son presentación de resultados ya calculados.
- No sustituir `project.godot`, no alterar `addons/popochiu/`, no duplicar el
  generador de características ni crear un segundo motor point-and-click.

## 3. Estado real del proyecto

| Área | Estado y límites |
|---|---|
| Menú UI0 | Integrado como escena principal. Nueva partida abre la creación; Continuar carga directamente la partida válida más reciente; Cargar permite elegir. Opciones, créditos y licencia tienen textos escalables y controles agrupados. |
| Creación | Identidad, selección directa o cuestionario de clan, Aspecto modular V2 y Ficha están integrados. El cuestionario es orientativo, no vinculante. Hay 14 clanes elegibles. La creación todavía no inicia P0 ni crea una partida. |
| Ficha | Páginas progresivas de identidad/aspecto, características, corrupción y ventajas/desventajas. Cada resultado confirmado se consulta en solo lectura; desaparece su botón y queda disponible la siguiente tirada. Los títulos de rasgos son dorados y mayores que sus descripciones, y las cifras de características están ampliadas. |
| B02 | Seis características, cuatro modalidades de 3D6, ajustes de clan y asignación. Los resultados se conservan en el borrador y se recalculan si cambia el clan, sin volver a tirar. |
| B02.1 / B02.1.1 | D6 ceremoniales y presentación HD integrados. La matemática B02 es la única fuente de resultados; la aprobación artística interactiva sigue pendiente. |
| B02.2 | D20 ceremonial reutilizable y escena de ensayo F6. Solo visualiza valores recibidos; no incorpora reglas adicionales. |
| B03 | Corrupción inicial: una única tirada de tres D20 naturales por borrador y su suma. No es el valor actual ni aplica consecuencias posteriores. |
| B04 | Dos ventajas y dos desventajas, neutralizaciones, duplicados, secundarios y proyección. Los efectos dependientes de sistemas futuros quedan registrados, no inventados. Inglés y arte pendientes de revisión del autor. |
| P0 técnico | Demo provisional de Dormitorio y Herbolaria, con navegación y guardado de Popochiu, inventario, diálogo, puzle y calendario técnico. No es la historia canónica ni está conectado al final de la creación. |
| UI-DEATH | Escena de prueba independiente; no está conectada a un evento oficial de muerte. |
| Resto | No se ha iniciado B05 ni la vertical slice completa/VS1. No hay exportación Windows validada, voces finales ni aceptación visual global. |

El estado de cada bloque no implica que todo su arte, inglés, audio o UX haya
sido aprobado. Las capturas automáticas no sustituyen la revisión interactiva
del autor ni una audición real.

## 4. Estructura y componentes

```text
project.godot                 Escena principal, autoloads, viewport y plugins
AGENTS.md                     Instrucciones permanentes del proyecto
game/gui/main_menu/           Menú UI0, partículas y MenuLauncher
game/gui/character_creation/  Flujo, clan, cuestionario, aspecto y ficha
game/gui/ceremonial_dice/     D6 HD, tapete, D6 de rasgos y D20
game/gui/death_screen/        Pantalla de muerte y vista previa
game/gui/popup_cursor.gd      Puntero para desplegables nativos
game/gui/                    HUD, mapa y GUI de nueve verbos de Popochiu
game/systems/                Reglas B02, B03, B04, idioma y calendario
game/rooms/                  Dormitorio y Herbolaria P0
game/characters/             Aren y Peludo provisionales
game/dialogs/                Diálogos P0
game/inventory_items/        Llave P0
assets/ui/                   Recursos editables, datos y traducciones de UI
assets/provisional/          Arte P0 provisional, no aprobado
content/year_01/             Organización narrativa del primer curso
docs/                        Canon, diseño, estado y paquetes de integración
tests/                       Runners y escenas independientes del juego
tools/                       Automatización; portable local si está disponible
addons/popochiu/             Dependencia de terceros: no modificar
```

### Arranque, menús y opciones

- `game/gui/main_menu/main_menu.gd` construye UI0; los textos y créditos están
  en `assets/ui/main_menu/data/menu_strings.csv` y `credits.json`.
- `game/gui/main_menu/main_menu_launcher.gd` abre creación, carga partidas y
  conserva `launch_new_game()` como entrada técnica al P0. No conectar
  automáticamente el final de creación al P0 sin una decisión explícita.
- `game/systems/game_locale.gd` registra traducciones, cambia idioma mediante
  `TranslationServer` y emite `locale_changed`; guarda el idioma en
  `user://settings.cfg`. Las preferencias de UI0 se guardan por separado en
  `user://main_menu_settings.cfg`.
- `game/gui/popup_cursor.gd` muestra el cursor del sistema sobre `PopupMenu`,
  oculta temporalmente el de Popochiu y restaura el estado anterior. Se usa en
  Opciones, Características y la GUI de nueve verbos. Reutilizarlo al añadir
  desplegables; comprobar apertura, cierre y Escape.
- La escena de muestra de muerte es
  `game/gui/death_screen/death_screen_preview.tscn`, ejecutable con F6.

### Creación y propiedad del borrador

`game/gui/character_creation/character_creation.gd` coordina etapas, navegación,
ayudas y cambio de idioma. Mantiene el estado temporal y crea una instancia de
los registros de Corrupción y rasgos; no guarda todavía el personaje en una
partida. Un borrador nuevo comienza sin tiradas. No generar dados desde un
refresco, una traducción, un cambio de clan ni una animación.

- `clan_selector.gd`, `clan_questionnaire.gd` y
  `clan_questionnaire_engine.gd`: selección y afinidad; el orden y las
  respuestas del cuestionario se conservan por intento. `clan_emblems.gd`
  comparte los 14 emblemas; hay cuatro recursos adicionales reservados que no
  son clanes jugables.
- `character_appearance_modular_v2.gd`, `modular_preview.gd` y
  `modular_material.gdshader`: editor cosmético, retrato y materiales. Es la
  única pantalla normal de Aspecto. Mantener sus máscaras y originales.
  Cambiar clan conserva la política existente de reinicialización cosmética.
- `character_sheet.gd`: páginas, retrato, lectura y proyección. Las páginas
  completadas no vuelven a abrir la generación desde la interfaz; las tiradas
  pendientes permanecen accesibles. Ventajas/desventajas tienen texto
  desplazable, títulos destacados y resumen de proyección.
- `character_attributes.gd`: controles de método, tirada, asignación,
  confirmación y conexión con los dados D6.
- `initial_corruption_panel.gd` y `traits_panel.gd`: controles, presentación
  y ayudas B03/B04. Regresando durante la animación se concluye la presentación
  sin alterar el resultado ya generado.

Datos editables de creación: `assets/ui/character_creation/data/`, en
particular `clans_catalog.json`, `clan_questionnaire.json`,
`clan_field_previews.json`, los CSV de creación, clan, cuestionario, aspecto y
`traits_strings.csv`. `GameLocale.register_csv_translations()` registra los
CSV con columnas `keys,es,en`. Mantener claves estables, actualizar ES/EN y
comprobar importación y textos mostrados; no fijar textos traducibles en código.

### Reglas B02, B03 y B04

- `game/systems/attribute_generation.gd`: `generate(d6, three, repeat_ones)`
  y `calculate(...)`; los dados se inyectan. Una serie asigna seis sumas en
  orden; tres series permiten elegir una completa y asignarla por índice.
  Repetir unos afecta solo al dado correspondiente. Base provisional =
  `max(1, tirada + ajuste de clan)`; Final inicial = `2 × Base`. El mínimo
  aplicado a clan es criterio de integración, no una regla adicional inventada.
  La dificultad no cambia estos cálculos.
- `game/systems/initial_corruption.gd`: evalúa tres valores 1–20 y su suma;
  `generate()` conserva una única tirada válida y `snapshot()` devuelve una
  copia. Navegación o cambio de clan nunca deben generar otra.
- `game/systems/traits/catalog.gd` contiene las tablas y
  `traits/traits.gd` resuelve cuatro pares, neutraliza códigos entre tablas
  antes de secundarios y aplica una sola vez duplicados de una misma tabla.
  `snapshot()` conserva el historial. `project()` parte de una copia limpia de
  los valores B02 confirmados y el clan vigente; no acumular una proyección
  anterior ni modificar los puntos de Corrupción. Los campos condicionales y
  manuales se reservan a los sistemas futuros. Véase
  `docs/integration/B04/COPILOT.md` para el contrato y excepciones concretas.

### Dados ceremoniales

- `game/gui/ceremonial_dice/ceremonial.gd`: tres D6 con caras
  `f1.svg`–`f6.svg`; `stage_hd.gd` y `velvet.png` aportan escenario.
  El 1 muestra exclusivamente el ojo morado del Muro, el 6 la H y 2–5 números
  dorados. Los dados no repetidos permanecen inmóviles durante un relanzamiento.
- `game/gui/ceremonial_dice/trait_dice.gd`: uno o dos D6 de B04; decenas a
  la izquierda y unidades a la derecha; un D6 para secundarios.
- `game/gui/ceremonial_dice/d20/d20.gd` y sus SVG: 1–3 D20, ojo en el 1 y
  H en el 20, escenario compartido con cámara propia. Vista de desarrollo:
  `tests/preview_d20/preview.tscn`, F6.
- Los modelos de reglas deciden y conservan los resultados antes de animar.
  Velocidad y omisión solo afectan a la presentación. B03/B04 animan por defecto;
  su omisión es voluntaria y no depende del movimiento ambiental del menú.
  B04 revela cada fila al terminar su dado y no anticipa una neutralización.
  Conservar sonidos, ayudas, foco y traducciones existentes.

### Aventura y persistencia P0

Popochiu es la única capa de Rooms, personajes, hotspots, navegación, diálogos
e inventario. `DailySchedule` (`game/systems/daily_schedule.gd`) coordina el
calendario provisional: tres visitas, mapa y descanso. `Globals.on_save()` y
`on_load()` adaptan su snapshot al guardado nativo de Popochiu; no añadir otro
sistema paralelo. El guardado P0 **no** equivale a persistencia de la creación.
El recorrido técnico incluye pista, llave, runas Sol → Hoja → Luna y acceso a
Herbolaria. Aren, puzle, escenas, arte y calendario son provisionales, no canon.

## 5. Ejecutar y validar

Abre `project.godot` con Godot 4.7 Standard, espera la importación y pulsa F5.
La entrada es el menú. El portátil Windows documentado usa
`tools/.local/godot-4.7/Godot_v4.7-stable_win64_console.exe` para pruebas; si
no está disponible, utiliza un ejecutable Godot 4.7 compatible ya autorizado.
`tools/check-environment.ps1` comprueba el entorno.

Desde PowerShell, en la raíz del proyecto, ejemplo de pruebas **aisladas**.
Usa una sesión de terminal dedicada: cambiar `APPDATA` y `LOCALAPPDATA` evita
que pruebas con preferencias o guardados toquen el perfil habitual.

```powershell
$godot = ".\tools\.local\godot-4.7\Godot_v4.7-stable_win64_console.exe"
$testRoot = Join-Path $env:TEMP ("arkhana-tests-" + [guid]::NewGuid())
$env:APPDATA = Join-Path $testRoot "appdata"
$env:LOCALAPPDATA = Join-Path $testRoot "localappdata"
New-Item -ItemType Directory -Force -Path $env:APPDATA, $env:LOCALAPPDATA | Out-Null
& $godot --headless --path . --script res://tests/character_sheet_regression.gd
& $godot --headless --path . --script res://tests/character_attributes_regression.gd
& $godot --headless --path . --script res://tests/b03_regression.gd
& $godot --headless --path . --script res://tests/b04_flow_regression.gd
```

Ejecuta las pruebas pertinentes al cambio; el inventario, opciones de aislamiento
y comandos completos están en `tests/README.md`:

| Área | Runners principales en `tests/` |
|---|---|
| Aventura y guardado | `p0_regression.gd` tras cambios de salas, calendario, persistencia o interacciones |
| Menú y cursor | `menu_ui0_regression.gd`, `menu_options_regression.gd` |
| Muerte | `death_screen_regression.gd` |
| Creación y clanes | `character_creation_v2_regression.gd`, `clan_questionnaire_regression.gd` |
| Aspecto y ficha | `character_appearance_modular_v2_regression.gd`, `character_appearance_modular_render_regression.gd`, `character_sheet_regression.gd` |
| B02 y D6 | `test_attributes.gd`, `character_attributes_regression.gd`, `ceremonial_dice_regression.gd`, `ceremonial_hd_regression.gd` y sus `*_render_regression.gd` |
| D20 y B03 | `d20_regression.gd`, `d20_render_regression.gd`, `b03_regression.gd`, `b03_render_regression.gd` |
| B04 | `b04_regression.gd`, `b04_flow_regression.gd`, `trait_dice_regression.gd`, `b04_render_regression.gd` |

Las pruebas gráficas necesitan render real, no `--headless`. Para guardar
capturas, crea un directorio de prueba y configura `ARKHANA_CAPTURE_DIR`:

```powershell
$env:ARKHANA_CAPTURE_DIR = Join-Path $testRoot "capturas"
New-Item -ItemType Directory -Force -Path $env:ARKHANA_CAPTURE_DIR | Out-Null
& $godot --rendering-method gl_compatibility --path . --script res://tests/b04_render_regression.gd
```

Para ajustes o ranuras ficticias, consulta antes `tests/README.md`: los flags
`ARKHANA_TEST_SETTINGS=isolated` y `ARKHANA_TEST_SAVES=isolated` requieren
perfil aislado; nunca sobrescribas datos del jugador. No borres directorios
ajenos ni presupongas que una prueba aislada valida los guardados reales.
Revisa el código de salida **y** los mensajes `SCRIPT ERROR`/`Parse Error`;
Godot puede devolver 0 pese a errores de análisis. Algunas pruebas provocan
errores de entrada inválida intencionados: distingue esos casos de fallos.

Última comprobación de los cambios de legibilidad de Ficha: regresiones de
Ficha, Características, B03, B04 y flujo B04 aprobadas; render B04 ES/EN a
1280×720 y 1920×1080 aprobado y capturas revisadas. No es una prueba manual
completa. En ejecuciones anteriores las suites específicas de D6 y D20 también
pasaron; consulta el informe de estado para su alcance exacto.

## 6. Pendientes y precauciones

- Persisten avisos/errores de recursos, ObjectDB y RID al cerrar Godot o los
  runners; hay casos `ImageTexture` adicionales documentados en D20. No
  ocultarlos ni atribuirles una causa general sin diagnóstico. No equivalen por
  sí solos a una regresión funcional, pero tampoco están resueltos.
- Falta revisión interactiva de ventanas, pantalla completa, puntero, foco,
  todas las combinaciones cosméticas, unión cabeza/cuello, audio y aprobación
  artística. Aspecto no tiene scroll adaptado para una vista vertical móvil.
- Revisar editorialmente el inglés de B04 y el resto de traducciones. Los
  efectos futuros/manuales y los efectos de dificultad no deben inventarse.
- No existe un preset Windows Desktop probado ni una exportación validada.
  No afirmar que hay build distribuible; consultar `docs/TOOLCHAIN.md`.
- Las pantallas, dados y reglas autorizados deben conservarse al desarrollar
  nuevos bloques. No iniciar B05 u otros hitos por iniciativa propia.
- Aceptación visual, narrativa y licencias son independientes de que una
  prueba headless pase. Conserva créditos, licencias y originales del autor.

## 7. Lista de comprobación para la siguiente IA

1. Leer este archivo y `AGENTS.md`; inspeccionar Git, el encargo y los módulos
   afectados. Respetar cambios locales y no sobrescribir recursos.
2. Consultar canon y especificaciones correspondientes; resolver discrepancias
   o preguntar. No asumir que registros históricos describen el estado actual.
3. Implementar únicamente el alcance autorizado, reutilizando modelos,
   traducciones, componentes, estilo, foco y persistencia existentes.
4. Probar resultados y navegación, cambios de idioma, regresiones relevantes y,
   para UI, render real en ambas resoluciones. Aislar preferencias y partidas.
5. Registrar comandos, resultados reales, avisos y límites; actualizar este
   archivo y la documentación directamente afectada. No declarar aprobación
   visual, sonora o narrativa sin comprobación y aceptación correspondientes.
