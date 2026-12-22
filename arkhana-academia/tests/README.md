# Pruebas

## Regresión P0

Desde la raíz del proyecto, ejecuta el runner independiente con Godot 4.7
portable:

```powershell
& ".\tools\.local\godot-4.7\Godot_v4.7-stable_win64_console.exe" --headless --path . --script res://tests/p0_regression.gd
```

Desde VS Code, ejecuta **Terminal → Ejecutar tarea… → ARKHANA: Pruebas de
regresión P0**. También está registrada como la tarea de pruebas predeterminada
del workspace, accesible con **Tasks: Run Test Task** desde la paleta de
comandos.

El runner no es un autoload y no se ejecuta en el juego normal. Comprueba las
interacciones de la aventura, navegación a puntos transitables, texturas de los
props, cambio en vivo de idioma en la GUI de nueve verbos y el HUD del mapa,
calendario de tres visitas, rechazo de una cuarta, descanso y guardado/carga
durante una visita activa. Configura un directorio de usuario temporal único,
rechaza sobrescribir slots preexistentes y elimina el guardado de prueba al
terminar.

La suite headless no prueba ratón, legibilidad, layout, oclusión en pantalla ni
la apariencia a distintas resoluciones. Los comandos, resultados y límites
están en [`../docs/IMPLEMENTATION_STATUS.md`](../docs/IMPLEMENTATION_STATUS.md).

## Regresión del menú UI0

Desde la raíz del proyecto, ejecuta el runner headless:

```powershell
& ".\tools\.local\godot-4.7\Godot_v4.7-stable_win64_console.exe" --headless --path . --script res://tests/menu_ui0_regression.gd
```

Comprueba la escena nativa del menú, el cambio de idioma es/en, las vistas de
opciones, créditos y licencia, la lectura editable de CSV/JSON con fixtures,
la validación de partidas y el lanzamiento técnico directo de P0. Usa
fixtures temporales y no requiere borrar ni sobrescribir ranuras personales.
Es una prueba lógica headless; no valida composición, animación ni legibilidad
visual. Los resultados y pendientes están en
[`../docs/IMPLEMENTATION_STATUS.md`](../docs/IMPLEMENTATION_STATUS.md).

## Opciones y cursor de desplegables

```powershell
& ".\tools\.local\godot-4.7\Godot_v4.7-stable_win64_console.exe" --headless --path . --script res://tests/menu_options_regression.gd
```

Comprueba el tamaño y encaje del texto del menú principal con el escalado del
proyecto y la geometría ES/EN a 1280×720 y 1920×1080. Comprueba estados visuales
y restauración del cursor en Opciones y en la GUI de nueve verbos, además de la
disposición y navegación de Créditos, el desplazamiento con más contenido y
varias licencias, además de la geometría y navegación de Nueva partida y
Cargar partida. Con render comprueba Escape y puede guardar capturas si
`ARKHANA_CAPTURE_DIR` apunta a un directorio existente. Para comprobar ranuras
válidas, incompatibles y descripciones largas, `ARKHANA_TEST_SAVES=isolated`
crea dos guardados ficticios que después elimina; requiere un perfil aislado y
rechaza sobrescribir ranuras existentes. La interacción con ajustes persistidos solo se ejecuta con
`ARKHANA_TEST_SETTINGS=isolated`: requiere configurar previamente `APPDATA` y
`LOCALAPPDATA` como directorios de prueba, ya que modifica las preferencias del
perfil utilizado. Simula clics en interruptores y botones, y selección por
señales de los desplegables; no reemplaza una prueba manual del puntero.

## Regresión de la pantalla UI-DEATH

Desde la raíz del proyecto, ejecuta:

```powershell
& ".\tools\.local\godot-4.7\Godot_v4.7-stable_win64_console.exe" --headless --path . --script res://tests/death_screen_regression.gd
```

Comprueba carga de la escena y la ilustración, fuente y textos ES/EN, preferencia
de movimiento reducido de UI0, fondo estable con efectos ambientales activos,
apertura del selector real de ranuras y retorno al menú. No carga, borra ni
sobrescribe partidas. Es una regresión headless y
no confirma la composición visual. Para verla en Godot, abre
`game/gui/death_screen/death_screen_preview.tscn` y ejecuta la escena actual
con F6; no está conectada a un evento oficial de muerte.

## Regresión de creación de personaje V2

```powershell
& ".\tools\.local\godot-4.7\Godot_v4.7-stable_win64_console.exe" --headless --path . --script res://tests/character_creation_v2_regression.gd
```

Comprueba el arranque, las selecciones, la navegación desde UI0 y el retorno,
el borrador, la ausencia de cambios en guardados, ES/EN, fondo estático y
ayudas mediante señales de ratón y foco. Verifica la geometría lógica a
1280×720 y 1920×1080, el encaje ES/EN y el tamaño de texto al escalar a
720p, el centrado del formulario, los 14 IDs y hashes de atlas, las 28 regiones
de expedición, las cuatro variantes académicas y transiciones, navegación,
los 14 emblemas, localización, ayudas y la estabilidad del fondo; no
sustituye la revisión visual interactiva ni prueba pantalla completa real.
La elección del clan y el aspecto se conservan solo en el borrador.

## Ficha inicial B01

```powershell
& ".\tools\.local\godot-4.7\Godot_v4.7-stable_win64_console.exe" --headless --path . --script res://tests/character_sheet_regression.gd
```

Comprueba ambas rutas de clan, resumen y retrato, conservación del borrador y
del intento, cambio real de clan, modelos, calvo, punk, colores, nombre largo,
localización ES/EN, foco y geometría a 1280×720 y 1920×1080; verifica que no se
inicia P0 ni se modifican partidas. No sustituye una revisión visual con
render real ni prueba pantalla completa.

## Características iniciales B02

```powershell
& ".\tools\.local\godot-4.7\Godot_v4.7-stable_win64_console.exe" --headless --path . --script res://tests/test_attributes.gd
& ".\tools\.local\godot-4.7\Godot_v4.7-stable_win64_console.exe" --headless --path . --script res://tests/character_attributes_regression.gd
```

El primero adapta el runner suministrado y verifica tiradas inyectadas,
reintentos, límites, reparto y modificadores. El segundo comprueba las cuatro
modalidades en las rutas directa y cuestionario, asignación incompleta,
conservación, recalcular al cambiar clan, ES/EN, geometría, foco y estados
seleccionados de los controles, y el cambio y restauración del cursor al abrir
y cerrar los desplegables. Con render real también comprueba Escape. El error de dado
inválido es deliberado. No se modifica ninguna partida. Las pruebas headless
no sustituyen la revisión visual ni la interacción real.

## Dados ceremoniales B02.1 y B02.1.1 HD

```powershell
& ".\tools\.local\godot-4.7\Godot_v4.7-stable_win64_console.exe" --headless --path . --script res://tests/ceremonial_dice_regression.gd
& ".\tools\.local\godot-4.7\Godot_v4.7-stable_win64_console.exe" --headless --path . --script res://tests/ceremonial_hd_regression.gd
& ".\tools\.local\godot-4.7\Godot_v4.7-stable_win64_console.exe" --headless --path . --script res://tests/character_attributes_regression.gd
```

La primera comprueba las seis caras, orientaciones, reintentos individuales,
inmovilidad, velocidad, omisión, pulso desactivable y validación de historiales.
La prueba HD recorre 216 triples y comprueba límites proyectados y separación.
La de características cubre las cuatro modalidades B02, orden de presentación,
conservación del borrador, regreso durante la animación, localización y
geometría. Sus errores de proveedor e historial inválidos son deliberados.

Para comprobar el render real y guardar capturas fuera del proyecto Godot:

```powershell
New-Item -ItemType Directory -Force -Path "..\artifacts\B02_1_1" | Out-Null
$env:ARKHANA_CAPTURE_DIR = (Resolve-Path "..\artifacts\B02_1_1").Path
& ".\tools\.local\godot-4.7\Godot_v4.7-stable_win64_console.exe" --rendering-method gl_compatibility --path . --script res://tests/ceremonial_dice_render_regression.gd
& ".\tools\.local\godot-4.7\Godot_v4.7-stable_win64_console.exe" --rendering-method gl_compatibility --path . --script res://tests/ceremonial_hd_render_regression.gd
```

Comprueba caras renderizadas, límites de los rebotes, resultado e inicio del
sonido y crea capturas ES/EN a 1280×720 y 1920×1080. La prueba HD captura
5-3-2, 4-4-4 y las etapas de 1→5, comprueba los otros dados inmóviles y
activa pantalla completa antes de regresar a ventana. No sustituyen una escucha
real ni la revisión interactiva del autor.

## D20 ceremonial B02.2

Para probarlo en Godot, abre `tests/preview_d20/preview.tscn` y pulsa **F6**.
Es una escena independiente de desarrollo, no está en el menú ni genera reglas
de juego. Sus botones permiten probar 1–3 dados, ejemplo, omisión, velocidad,
sonido y destellos.

```powershell
& ".\tools\.local\godot-4.7\Godot_v4.7-stable_win64_console.exe" --headless --path . --script res://tests/d20_regression.gd
New-Item -ItemType Directory -Force -Path "..\artifacts\B02_2" | Out-Null
$env:ARKHANA_CAPTURE_DIR = (Resolve-Path "..\artifacts\B02_2").Path
& ".\tools\.local\godot-4.7\Godot_v4.7-stable_win64_console.exe" --rendering-method gl_compatibility --path . --script res://tests/d20_render_regression.gd
```

La regresión headless recorre las 8.000 ternas y 60 secuencias animadas,
verifica las caras, señales, entradas inválidas, omisión, encuadre y controles.
La prueba gráfica captura los ejemplos, las 20 caras y los valores 6/9;
comprueba controles, audio iniciado y silenciado, y pantalla completa/ventana.
No sustituye una audición ni una revisión artística interactiva.

## Corrupción inicial B03

```powershell
& ".\tools\.local\godot-4.7\Godot_v4.7-stable_win64_console.exe" --headless --path . --script res://tests/b03_regression.gd
New-Item -ItemType Directory -Force -Path "..\artifacts\B03" | Out-Null
$env:ARKHANA_CAPTURE_DIR = (Resolve-Path "..\artifacts\B03").Path
& ".\tools\.local\godot-4.7\Godot_v4.7-stable_win64_console.exe" --rendering-method gl_compatibility --path . --script res://tests/b03_render_regression.gd
```

La prueba lógica cubre las 8.000 ternas, ambas rutas de clan, persistencia
del borrador y reconstrucción del panel, navegación, animación por defecto,
omisión, velocidad, idioma y foco. La animación es independiente del ajuste
de movimiento ambiental del menú. La prueba GPU captura Ficha y
Corrupción en ES/EN a ambas resoluciones, y comprueba encaje, orientación,
ayudas y que el audio se inicia y puede silenciarse. No sustituye una escucha
real ni la revisión visual interactiva.

## Ventajas y Desventajas B04

```powershell
& ".\tools\.local\godot-4.7\Godot_v4.7-stable_win64_console.exe" --headless --path . --script res://tests/b04_regression.gd
& ".\tools\.local\godot-4.7\Godot_v4.7-stable_win64_console.exe" --headless --path . --script res://tests/b04_flow_regression.gd
& ".\tools\.local\godot-4.7\Godot_v4.7-stable_win64_console.exe" --headless --path . --script res://tests/trait_dice_regression.gd
New-Item -ItemType Directory -Force -Path "..\artifacts\B04" | Out-Null
$env:ARKHANA_CAPTURE_DIR = (Resolve-Path "..\artifacts\B04").Path
& ".\tools\.local\godot-4.7\Godot_v4.7-stable_win64_console.exe" --rendering-method gl_compatibility --path . --script res://tests/b04_render_regression.gd
```

Las pruebas cubren reglas, neutralizaciones, duplicados, secundarios, mínimo
de Base y proyección, ambas rutas de clan, persistencia, reconstrucción,
revelación progresiva sin anticipar neutralizaciones, animación por defecto,
velocidad y omisión. La animación es independiente del
ajuste de movimiento ambiental del menú. La prueba de dados examina las 42
combinaciones de uno o dos D6. La prueba gráfica comprueba encaje, traducciones,
foco y capturas de Ficha y rasgos a ambas resoluciones. Comprueba también las
páginas de resultados, la desaparición gradual de las acciones completadas,
el cambio de idioma y clan y la conservación de las tiradas. No sustituye una
audición real ni la revisión artística interactiva.

## Regresión del cuestionario de afinidad

```powershell
& ".\tools\.local\godot-4.7\Godot_v4.7-stable_win64_console.exe" --headless --path . --script res://tests/clan_questionnaire_regression.gd
```

Valida el banco, puntuaciones, empates, exclusiones, navegación, conservación
del intento, elección directa desde resultados, emblemas y geometría lógica
de preguntas y tarjetas en ES/EN. Los mensajes de
error por respuestas incompletas e inválidas son deliberados. No verifica la
apariencia renderizada ni la interacción en ventana o pantalla completa.
Las pruebas Node de referencia se ejecutan desde `docs/integration/clan_questionnaire_v1/`
con `node test_questionnaire.js` y `node test_preview_logic.js`.

## Editor modular V2

Es la única pantalla de Aspecto del flujo normal. La regresión automatizada:

```powershell
& ".\tools\.local\godot-4.7\Godot_v4.7-stable_win64_console.exe" --headless --path . --script res://tests/character_appearance_modular_v2_regression.gd
```

Comprueba recursos originales, máscaras y correcciones limitadas a piel y borde
del cuello, configuración del refinamiento del cabello, selecciones de color
y materiales, clanes, controles y defaults, conservación
del perfil en memoria, rutas desde selector y cuestionario, anclajes de ambas
vistas, visibilidad del marco y del fondo oscurecido, contraste de las etiquetas
y geometría lógica ES/EN. Comprueba que Aspecto use una fuente escalable
independiente sin modificar la tipografía de las demás pantallas.

La prueba de píxeles requiere un controlador gráfico real; no usa `--headless`:

```powershell
& ".\tools\.local\godot-4.7\Godot_v4.7-stable_win64_console.exe" --rendering-method gl_compatibility --path . --script res://tests/character_appearance_modular_render_regression.gd
```

Comprueba muestras concretas de iris, esclerótica, pupila, piel, borde dorado,
camisa y cabello, incluida la protección del rapado, la mandíbula y el recorte
localizado del cuello para ambos modelos. No certifica todas las
combinaciones ni sustituye la revisión artística interactiva, pantalla completa
o una exportación. La unión de cabeza y cuello todavía requiere revisión artística.
