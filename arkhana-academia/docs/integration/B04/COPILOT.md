# ARKHANA · La Academia | B04 conjunto

Este paquete sustituye B04A. Implementa ahora Ventajas y Desventajas en la misma operación de Ficha tras B03. Trabaja sobre el proyecto real, respeta las modificaciones locales, conserva Popochiu, B02 y B03. No inicies B05, no finalices la creación y no hagas commits.

## Preparación

Revisa el estado real de B03 y confirma cómo se obtiene su snapshot. Si sigue incompleto, avanza en el módulo y las pruebas independientes, dejando documentado el enlace pendiente. El .gdignore protege la demo de la importación. Para ensayarla, copia demo a una carpeta temporal fuera del proyecto y ejecuta allí con el Godot portable:

    godot --headless --import
    godot --headless -s regression.gd

F5 en esa copia inicia la demostración en español. Una nueva ejecución representa un personaje nuevo.

## Implementación en el juego

1. Copia catalog.gd y traits.gd juntos a un subdirectorio propio de game/systems. Adapta las rutas de pruebas y de la interfaz. Preserva los 72 textos y códigos. Usa la estructura de traducciones ES/EN del proyecto para títulos, estados, controles, ayudas, nombres, efectos y secundarios. El español es la fuente y el inglés se revisará. No copies el project.godot de la demo.
2. Integra un único acceso desde Ficha, habilitado cuando existan las Características confirmadas y la tirada de PC. Reutiliza el diseño del juego, el fondo, la tipografía, Volver y el foco. En el panel usa preview.gd como referencia de controles y secuencia, escalado sobre 1280 × 720 con márgenes y sin tapar la navegación. No añadas un segundo menú. Las cuatro filas permiten consultar su efecto y ver anulaciones, duplicados y secundarios. Muestra los cambios proyectados en el resumen de Ficha. Fuera de la creación no muestres al jugador un selector para eliminar desventajas.
3. ceremonial.gd de esta carpeta es una adaptación para uno o dos dados. Instálala como script independiente, por ejemplo trait_dice.gd. Nunca reemplaces el ceremonial.gd de Características. Reutiliza sus seis SVG, terciopelo y escenario HD ajustando las rutas. La demo incluye las copias para ser autónoma. Conecta el sonido al bus SFX y respeta silencio, velocidad, movimiento reducido y destellos. Muestra Decenas a la izquierda y Unidades a la derecha. Ojo = 1 y H = 6. Para cada secundario muestra un solo D6. Nunca presentes una suma.
4. El borrador es dueño de una sola instancia de traits.gd. En la primera pulsación llama a generate con un Callable que devuelva un entero de 1 a 6. El modelo captura todos los datos antes de animar. No crees un segundo RNG de interfaz si ya hay uno de creación. No llames a generate desde refrescos. Usa snapshot para consultar. Al volver durante la animación ejecuta finish y conserva el historial. Al reconstruir la interfaz recupera los datos directamente, sin nueva animación ni nueva generación. Al recargar JSON valida y convierte caras enteras a int antes de resolve. Cambiar de clan, aspecto o idioma conserva las tiradas. Solo un nuevo borrador reinicia el modelo.
5. Calcula project siempre desde una copia limpia de confirmed_values de B02 con su clan vigente. No pases la proyección previa ni vuelvas a sumar clan. PC de B03 queda intacto. La salida contiene stats, tr, reserve_bonus, initiative, xp, active_ids, conditional y manual. Consume esos campos cuando exista su sistema. Los cambios de Base se agregan antes de aplicar el mínimo 1 y calcular Final. Los modificadores de Reserva se aplican tras calcular el máximo normal. Los cambios de TR e Iniciativa son deltas. Para PX utiliza cost con el coste normal por +1 y una categoría aplicable de XP. Las condiciones 11, 14 y 61 solo se aplicarán en su contexto. El texto y el ID son canónicos, no interpretes texto libre para automatizar efectos.
6. Guarda los rasgos manuales como activos para futuros sistemas. No concedas objetos, relaciones o Arkhánicos sin datos. V55 Tutor y D55 Peleado con su clan conservan el texto de mesa. Su adaptación sigue abierta. No cambies el Arkhánico inicial ni el límite del curso. No asignes profesores por V55. Las reglas por sesión quedan pendientes de equivalencia temporal. Conserva el historial inicial separado de futuras resoluciones narrativas de desventajas. Ningún efecto pendiente bloquea el resumen.

## Reglas y aceptación

- Dos Ventajas seguidas de dos Desventajas, generadas juntas. 5 y 2 forman 52. 1 y 1 forman 11. No se repiten unos. La misma tabla admite duplicados, conserva ambas filas y aplica el efecto solo una vez. Entre tablas, un código común anula todas sus apariciones antes de resolver secundarios. Esta prioridad en triples es el criterio de integración propuesto.
- V11, V36, V61, D11, D36 y D61 activos únicos llevan 1D6 extra. D36 siempre resta 10 a Dolor y además a Venenos (1–3) o Enfermedades (4–6). D63 resta 20 al máximo inicial.
- Prueba Quílez 52,63 / 21,52 y Dezlagar 25,41 / 42,55. Prueba 11,11 / 36,36 con exactamente dos secundarios, y 11,11 / 11,25 sin secundarios. Verifica los 72 códigos y ejecuta regression.gd adaptado además de las suites existentes. No uses las cifras del informe de la demo como sustituto de probar el juego.
- Verifica ambas rutas de clan, doble clic, navegación, animación omitida, textos largos en ES y EN, mando o teclado, nueva creación y capturas a 1280×720 y 1920×1080. Actualiza IMPLEMENTATION_STATUS.md y el índice. Entrega archivos modificados, pruebas reales, pendientes y capturas. No edites Notion.

Fuente del reglamento: https://app.notion.com/p/50648b98c29048ee9648f2edae42b698
