# ARKHANA · La Academia · B02.2 · D20 ceremonial

## Prueba autónoma

El ZIP se extrae en la carpeta arkhana-academia que contiene project.godot. El paquete se aloja en docs/integration/B02_2 y su .gdignore impide importar la demo en el juego. Para lanzar por separado, abrir demo/project.godot como proyecto independiente y pulsar F5. Para evitar generar cachés dentro del repositorio se puede copiar demo a una carpeta temporal en D: antes de probar.

La demo abre con ojo, H y 13. El resultado esperado es 34. Permite generar ejemplos de uno a tres D20, duplicar la velocidad, omitir, activar o desactivar el sonido y los destellos. El azar local de la demo se usa únicamente para probar. Los efectos de gravedad y rebotes son animaciones calculadas sobre resultados conocidos. El vídeo de nueve segundos usa la malla, las caras y las transformaciones exportadas de Godot. Se ha renderizado por separado con luz, rótulos y mezcla de sonido aproximados.

## Instrucción de implementación para Copilot

Integra únicamente B02.2. Lee AGENTS.md y el estado de Git. Respeta las modificaciones locales. Revisa las rutas de B02.1.1 en el proyecto activo. Las rutas siguientes son relativas a la raíz del proyecto Godot.

1. Conserva game/gui/ceremonial_dice/ceremonial.gd, los SVG del D6, stage_hd.gd y velvet.png del proyecto. Los dos últimos están también dentro de demo solo para la prueba independiente. El D20 usa el mismo escenario con una cámara distinta en un mundo separado.
2. Integra la carpeta demo/game/gui/ceremonial_dice/d20 en game/gui/ceremonial_dice/d20 con su script y sus veinte SVG originales. Conserva la licencia de los contornos numéricos de DejaVu Serif Bold junto con las licencias del juego. No incluir el proyecto de demostración en una exportación. No copiar project.godot ni tocar autoloads, Popochiu, el flujo de Características, los SVG de D6 o el generador de B02.
3. Lleva demo/tests/d20_regression.gd a tests/. Para la previsualización independiente F6, adapta demo/preview.gd y demo/preview.tscn a tests/preview_d20/ actualizando la ruta del script en la escena. No añadir la demo al menú ni a Nueva partida. Usa esta escena de desarrollo para las capturas. No dar acceso a tiradas libres en producción.
4. Patrón de integración futura en un SubViewport de proporción aproximada 3 a 1, con own_world_3d y MSAA 4X. Crea el mundo en el árbol, invoca Stage.build(world) y D20.frame_camera(world) una vez en ese orden, añade una instancia de D20 y conecta sus señales una sola vez. No cambiar la cámara del D6. El componente está preparado para la siguiente fase de Corrupción. No implementes B03, ninguna fórmula, crítico, pifia, ganador, premio, penalización ni modificación de ficha en B02.2.
5. Contrato de ejemplo en GDScript

```gdscript
const Stage = preload("res://game/gui/ceremonial_dice/stage_hd.gd")
const D20 = preload("res://game/gui/ceremonial_dice/d20/d20.gd")

# Con world ya en árbol y reservado para el D20.
Stage.build(world)
D20.frame_camera(world)
var tray := D20.new()
world.add_child(tray)
tray.settled.connect(_on_visible_total)
tray.finished.connect(_on_playback_finished)
var accepted := tray.play_roll({"values": [17, 7, 5], "sum": 29})
```

El proveedor de reglas debe entregar de uno a tres enteros entre 1 y 20 y su suma bruta antes de modificadores. Una presentación activa rechaza otra. Un dato inválido devuelve false y no genera otra tirada. En reproducción normal, settled(total) avisa al reposar y finished(total) cierra el evento. Al omitir antes del reposo solo se emite finished, una vez. No aplicar el resultado en ambas señales. Los valores se copian al iniciar la presentación. El componente no modifica el borrador ni usa el generador aleatorio. Los controles son speed, audio_enabled, accents_enabled y skip(). Respetar las preferencias existentes al usarlo en el juego. No añadir menús de configuración en este bloque. En Windows, comprobar los efectos de impacto, ojo y H a volumen normal y con sonido desactivado.

## Aceptación

- Usa el Godot 4.7 del proyecto y las convenciones de tests/README.md. Reimporta los SVG. Ejecuta los comandos equivalentes a los siguientes en la raíz.
  - godot --headless --path . --script res://tests/d20_regression.gd
  - godot --headless --path . --script res://tests/ceremonial_dice_regression.gd
  - godot --headless --path . --script res://tests/ceremonial_hd_regression.gd
  - godot --headless --path . --script res://tests/test_attributes.gd
- Comprueba en GPU real la escena de prueba a 1280×720 y 1920×1080, pantalla completa, velocidad, omitir, repetición de entrada y control de audio. Revisa los lados y las caras superiores. Las caras opuestas suman 21. Solo el ojo violeta representa el 1 y la H dorada el 20. El 6 y el 9 están subrayados. Captura el ejemplo [1,20,13] y una tirada [17,7,5] con resultado 29. Confirma la legibilidad individual y la ausencia de recortes.
- Ejecuta el runner gráfico de D6 con ARKHANA_CAPTURE_DIR configurada y comprueba la ausencia de regresiones. No des por validadas pruebas que no hayas podido ejecutar.
- Actualiza los informes de estado con los cambios, pruebas, capturas y límites. No hagas commits. Detente antes de B03.

## Alcance de las pruebas locales

Godot 4.8 headless, proyecto aislado. Se prueban las 8.000 ternas mediante omisión, además de 60 secuencias animadas con uno, dos o tres dados, ambos ritmos, orientación, suma, señales, encuadre, omisión e historial inválido. El test de encuadre usa una relación mínima de 2,7 a 1. No equivale a aprobación artística ni auditiva. La prueba interactiva de desarrollo está en español y no añade textos a la interfaz de usuario final.
