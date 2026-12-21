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
La elección del clan se conserva solo en el borrador; Aspecto está disponible
únicamente para el piloto Phalantas.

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

## Regresión de Aspecto V1

```powershell
& ".\tools\.local\godot-4.7\Godot_v4.7-stable_win64_console.exe" --headless --path . --script res://tests/character_appearance_regression.gd
```

Comprueba atlas, hashes, las doce combinaciones aprobadas, disponibilidad sin
flag de depuración, perfiles por clan, restricciones por sexo, retorno, cambios
de identidad y recursos ausentes. La geometría lógica ES/EN no sustituye la
revisión visual. No prueba una exportación de producción.

## Editor modular V2 experimental

Para probar el flujo interactivo desde el menú, con una compilación de
depuración de Godot:

```powershell
& ".\tools\.local\godot-4.7\Godot_v4.7-stable_win64_console.exe" --path . -- --modular-appearance-v2
```

Sin ese argumento se conserva la pantalla aprobada. La regresión automatizada:

```powershell
& ".\tools\.local\godot-4.7\Godot_v4.7-stable_win64_console.exe" --headless --path . --script res://tests/character_appearance_modular_v2_regression.gd -- --modular-appearance-v2
```

Comprueba recursos originales, máscaras y correcciones limitadas a piel y borde
del cuello, configuración del refinamiento del cabello, selecciones de color
y materiales, clanes, controles y defaults, conservación
del perfil en memoria, rutas desde selector y cuestionario, anclajes de ambas
vistas, visibilidad del marco y del fondo oscurecido, contraste de las etiquetas
y geometría lógica ES/EN. La regresión de Aspecto V1 comprueba que su fondo
aprobado no cambia.

La prueba de píxeles requiere un controlador gráfico real; no usa `--headless`:

```powershell
& ".\tools\.local\godot-4.7\Godot_v4.7-stable_win64_console.exe" --rendering-method gl_compatibility --path . --script res://tests/character_appearance_modular_render_regression.gd
```

Comprueba muestras concretas de iris, esclerótica, pupila, piel, borde dorado,
camisa y cabello, incluida la protección del rapado. No certifica todas las
combinaciones ni sustituye la revisión artística interactiva, pantalla completa
o una exportación. La unión de cabeza y cuello todavía requiere revisión artística.
