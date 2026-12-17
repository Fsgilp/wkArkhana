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
la validación de partidas y el lanzamiento de P0 desde Nueva partida. Usa
fixtures temporales y no requiere borrar ni sobrescribir ranuras personales.
Es una prueba lógica headless; no valida composición, animación ni legibilidad
visual. Los resultados y pendientes están en
[`../docs/IMPLEMENTATION_STATUS.md`](../docs/IMPLEMENTATION_STATUS.md).
