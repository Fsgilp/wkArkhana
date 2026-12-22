# ARKHANA · B02.1.1 · D6 ceremoniales HD

Aplica únicamente esta actualización visual al B02.1 integrado. Lee AGENTS.md y revisa Git. El ZIP se descomprime en arkhana-academia. Esta carpeta queda aislada mediante .gdignore. No importar la carpeta de entrega como proyecto ni añadirla a la exportación.

## Instalación

1. Compara los archivos actuales con BASE.sha256, calculado sobre ARKHANA_DADOS_B02_1_ACTUAL.zip del autor. Si el hash difiere, inspecciona el diff ignorando CRLF. Respeta las modificaciones locales. No sobrescribas trabajo posterior. Comprueba también si ya existen los destinos nuevos.
2. En patch/ las rutas son relativas a la raíz del proyecto. Copia los nuevos game/gui/ceremonial_dice/stage_hd.gd, velvet.png y tests/ceremonial_hd_regression.gd a sus destinos. Aplica la actualización de ceremonial.gd y conserva su UID. Si hay modificaciones locales, fusiona solo lo relativo a la presentación.
3. En character_attributes.gd solo cambia la configuración del mundo dentro de _build_ceremony(). Desde después de viewport.add_child(world) hasta justo antes de crear _tray, sustituye la configuración de luces, suelo y cámara por la llamada a stage_hd.gd del archivo adjunto. No toques el historial, el generador ni la navegación. Mantén los SVG originales f1 a f6, fuentes, localización, velocidad y controles existentes.
4. Importa los recursos en Godot 4.7 del proyecto y revisa errores. Conserva los archivos .uid y .import de trabajo de acuerdo con las convenciones del repositorio. No tocar el plugin, project.godot ni otras pantallas. No iniciar nuevos bloques. No hacer commits.

## Comportamiento

La bandeja muestra 3 D6 con caras curvas en los cantos, iluminación cálida, tapete ilustrado, sombras de contacto simuladas y un breve pulso de luz al reposar el ojo o la H. accents_enabled permite desactivarlo en el componente. No crea una opción de menú nueva. El rebote está dirigido por el historial, sin colisiones libres ni azar adicional. La disposición varía con la presentación. Las caras opuestas suman 7. El ojo es el 1 y la H el 6. Los D20, colecciones y efectos audiovisuales avanzados quedan fuera de esta entrega.

## Verificación

Ejecuta los runners del proyecto desde la raíz con Godot 4.7 y el parámetro --headless --path . --script res://tests/NOMBRE.gd para test_attributes, ceremonial_dice_regression, ceremonial_hd_regression y character_attributes_regression. Revisa mensajes de error además del código de salida. No relajes las pruebas anteriores. La nueva prueba recorre los 216 triples en una secuencia y mide las esquinas proyectadas 65 veces por lanzamiento. El límite de 0,94 protege la franja del fondo. La ocupación horizontal se comprueba para ancho/alto 2,7 o mayor.

Ejecuta ceremonial_dice_render_regression.gd con ventana real, --rendering-method gl_compatibility y ARKHANA_CAPTURE_DIR apuntando a una carpeta existente fuera del proyecto. Captura ES/EN a 1280×720 y 1920×1080. Además comprueba visualmente 5,3,2 y la repetición de [1,5], [6], [3] que acaba en 14 sin mover los dos últimos. Revisa bordes, legibilidad, velocidad, omisión, sonido y pantalla completa. No mantener tiradas inyectadas en producción. Devuelve capturas, estado de pruebas y pendientes. Actualiza informes. No declarar aceptación visual sin el autor.

## Validación de la entrega

Probado en aislamiento con Godot 4.8 sin ventana. Pasaron 215 comprobaciones B02, el runner original D6 y el nuevo de 216 casos. También se probó la pantalla parcial con un catálogo de prueba, las traducciones del paquete y tres cuatros. Falta validar render gráfico, interacción y audio en el proyecto Windows completo. El vídeo de referencia se calculó fuera del render de Godot con sus mallas, texturas, poses y cámara y una iluminación aproximada. No es una captura GPU.
