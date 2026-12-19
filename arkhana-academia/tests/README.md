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
el borrador, la ausencia de cambios en guardados, ES/EN, movimiento reducido y
ayudas mediante señales de ratón y foco. Verifica la geometría lógica a
1280×720 y 1920×1080, el encaje ES/EN y el tamaño de texto al escalar a
720p, el centrado del formulario, los 14 IDs y hashes de atlas, las 28 regiones
de expedición, las cuatro variantes académicas y transiciones, navegación,
los 14 emblemas, localización, ayudas y la estabilidad del fondo; no
sustituye la revisión visual interactiva ni prueba pantalla completa real.
La elección del clan se conserva solo en el borrador; el aspecto todavía no
está implementado.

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
