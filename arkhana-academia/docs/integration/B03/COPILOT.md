# ARKHANA · B03 · Corrupción inicial

Implementa este bloque sobre la versión local del juego. Conserva los cambios del autor. Sin commits, B04, cambios en Popochiu ni inicio de partida.

## Regla y alcance

[Creación de personaje](https://app.notion.com/p/6f7eb80cf3384d51bdfe774a7ac8922f) y [ejemplo, paso 4](https://app.notion.com/p/2adffd3facc980adaa6dc15a64c8e1a7). Tres D20 independientes, suma natural 3–60. Quílez obtiene 16 + 5 + 12 = 33. Dezlagar obtiene 17 + 7 + 5 = 29. El ojo vale 1 y la H vale 20. Sin repetir unos, pifias, bonificaciones, modificadores de edad, dificultad o clan.

Conserva el resultado base separado del futuro valor actual. El mínimo general es 1 PC. A los 100 se produce la conversión en loki. No apliques aún [Aptitudes](https://app.notion.com/p/c997b19452d440f28713875696cac042), cambios físicos ni consecuencias narrativas. El ejemplo de Paciente que reduce 33 a 9 pertenece a una fase posterior.

## Integración

1. Revisa el índice y el estado actual. Comprueba B02.2. Si ya existe, reutiliza el D20 y el tapete. Si falta, incorpora únicamente las dependencias necesarias de demo/game/gui/ceremonial_dice, conservando el tapete y stage_hd.gd de B02.1.1 si son compatibles. Conserva LICENCIA_NUMEROS.txt junto al arte. No reemplaces los D6. Adapta rutas si han cambiado.
2. Copia demo/game/systems/initial_corruption.gd y demo/game/gui/character_creation/initial_corruption_panel.gd a sus rutas equivalentes en res://. Mantén demo y .gdignore aislados. No copies el project.godot, la fuente ni preview al juego.
3. Incorpora las filas de demo/b03.csv una sola vez al CSV existente de creación ES/EN, respetando claves y cabecera. Adapta tests/b03_regression.gd de la demo a la ruta de traducciones real o usa las ya registradas.
4. Usa integracion.patch como guía de cambios para character_sheet.gd y character_creation.gd. Comprueba primero la versión local. El parche se preparó contra la copia parcial anterior, puede requerir adaptación manual. Evita reemplazar scripts enteros. Conserva nombres, navegación, ayudas, foco y traducciones. Si hay pruebas con rutas fijas a SheetAttributes, conserva su acceso o ajusta la ruta al nuevo contenedor.
5. Propuesta de interfaz para este bloque. Habilitar Corrupción tras confirmar Características. Mostrar el total en Ficha y el desglose al consultar. Si se abre sin tirar se permite volver. Durante la animación, Volver la omite y regresa a Ficha con el resultado. Reutiliza ajustes de audio, velocidad y movimiento reducido del juego. Con animación desactivada, presentar el resultado inmediatamente. Facilita acceso por teclado a Volver tras la tirada.
6. La demo y el parche conservan la tirada en una instancia del panel. En el juego comprueba el ciclo de vida del borrador. Si la interfaz se reconstruye, pon el modelo en el borrador y vuelve a vincularlo al panel. Si hay RNG de creación, usa su función de D20 mediante generate(callable). Una única generación por borrador al pulsar Tirar. Guardar las tres caras y la suma antes de reproducir. Consultar mediante snapshot(). Nunca generar en refresh, traducción, animación ni consulta. Cambiar clan, aspecto o características conserva los PC. Un personaje realmente nuevo comienza sin tirada. No añadir guardado permanente en este bloque.
7. Ejecuta las regresiones anteriores y B03 con Godot 4.7. Comprueba ambas rutas de clan, bloqueo previo, doble pulsación, volver antes/durante/después, abrir de nuevo, idioma, nueva creación, omitir, velocidad, foco y sonido. Verifica ES y EN a 1280×720 y 1920×1080 con capturas si es posible. Revisa que los dados no se corten y que los controles quepan. Documenta cambios, resultados, avisos previos y pruebas pendientes en IMPLEMENTATION_STATUS.md.

## Prueba autónoma

Copia demo fuera del proyecto y abre su project.godot. F5 inicia el panel. L alterna ES/EN. Reinicia la demo para otro personaje. Desde la carpeta de la demo con Godot en PATH puedes ejecutar:

```powershell
godot --headless --import
godot --headless -s tests/b03_regression.gd
```

En la preparación se probó la demo aislada con Godot 4.8 headless, importación limpia, arranque y 8.000 ternas con cero fallos. El parche pasó git apply --check --ignore-space-change sobre la copia parcial. La integración completa, el render y el audio en el proyecto Windows quedan por comprobar.
