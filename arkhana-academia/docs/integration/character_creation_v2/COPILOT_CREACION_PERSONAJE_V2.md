# Copilot — UI-CREATE V2
Ejecutar la integración solo cuando el autor apruebe esta revisión visual.

## Contexto y límites
1. Leer primero el índice de contexto del proyecto, el GDD V3, las decisiones D001–D018/D023, la hoja de ruta, PROGRESS.md e IMPLEMENTATION_STATUS.md.
2. Leer `DISEÑO_CREACION_PERSONAJE_V2.md` y `DIRECCION_ARTISTICA_CANON.md` de este paquete. Registrar y enlazar la nueva regla explícita de dirección artística en la documentación vigente.
3. Revisar la escena de menú principal UI0 y su localización. Mantener el aislamiento de VS1 y no modificar Popochiu, P0, UI-DEATH ni contratos de guardado sin justificación.
4. HTML = referencia visual y de comportamiento; implementar UI nativa de Godot, no incrustar navegador, no usar la captura como imagen interactiva.

## Implementación objetivo
- Importar fondo y atlas en una carpeta coherente con la estructura real del proyecto. Mantener la transparencia; crear las dos regiones del atlas sin duplicar la textura. El atlas tiene dos celdas iguales, 768×1024.
- Reproducir el estilo de la referencia V2: fondo de sala, luz cálida, azul marino y oro, tipografía Cormorant Garamond existente, interfaz izquierda y protagonista a la derecha. Animación ambiental sutil, respetando la preferencia del usuario de reducir movimiento.
- Nueva partida del menú UI0 abre la escena de creación si el flujo es seguro; ofrecer volver al menú. Si los contratos actuales no lo permiten, implementar y probar como escena aislada y comunicar el bloqueo.
- Campos: nombre, chico/chica con previsualización, Fácil/Normal/Difícil con Normal por defecto, método directo/cuestionario. Mantener el borrador al volver de clan a identidad, sin guardar una partida ni asignar clan.
- Dar de alta las claves de `character_creation_strings.csv` en la localización del proyecto, sin duplicar claves existentes. Textos de ayuda editables y traducibles. Usar tooltip nativo o panel contextual accesible por foco de teclado, en el mismo tema visual. La ayuda no bloquea la pulsación; mostrar cerca del control, con margen y ajuste dentro del viewport. Ocultar al salir, navegar o pulsar Escape.
- Eliminar del resultado cualquier texto «Prototipo visual», etiqueta V1/V2, textos de prueba y debug visibles. Los controles de fullscreen y pausa del movimiento pueden delegarse en las opciones globales si ya existen.
- El catálogo de clanes, preguntas, atributos, arkhánicos iniciales y efectos de dificultad quedan pendientes hasta que el autor entregue y valide su canon.

## Aceptación y regresión
Probar a 1280×720 y 1920×1080 (ventana y pantalla completa): ambos personajes, nombre, tres niveles y sus ayudas respectivas con ratón y teclado, entrada y retorno del paso Clan, comportamiento de controles, ausencia de etiqueta de prototipo y ausencia de morado en uniformes/estandartes. Comprobar localización y que los cambios no generan una partida ficticia. Ejecutar regresión P0 si el entorno lo permite, registrar resultados reales y separar las comprobaciones headless de la aceptación visual. Actualizar PROGRESS.md e IMPLEMENTATION_STATUS.md.

No declarar cerrada la creación de personaje completa; esta entrega cubre identidad y elección del método de clan.
