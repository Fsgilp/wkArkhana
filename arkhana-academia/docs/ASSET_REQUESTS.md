# Solicitud de recursos definitivos

## Alcance y reglas de entrega

La primera fase jugable usa seis SVG provisionales en `assets/provisional/`.
Ninguno es arte aprobado ni canon. El inventario completo de sustitución está
abajo; las dimensiones de sprites parten de los placeholders actuales y deben
confirmarse con el autor al aprobar los fondos. Mantener personajes, objetos,
texto de UI, cursores y efectos separados del fondo para permitir interacción,
oclusión, localización y cambios de estado.

Todos los recursos nuevos requieren autor/proveedor, licencia y permiso de
redistribución documentados en `docs/ASSET_MANIFEST.csv`. Indicar también si se
usó IA generativa. No incorporar referencias del autor como contenido exportado
ni convertir propuestas narrativas en canon sin aprobación.

En las tablas, `1` significa una imagen estática; dirección y FPS son `N/A`.
Para spritesheets se indica el tamaño de celda y el tamaño total del atlas. Las
filas de sonido no son imágenes: sus campos visuales se marcan `N/A`.

## Fondos de escenario

| ID | Archivo | Ruta exacta en el proyecto | Descripción visual | Resolución | Formato | Transparencia | Pivote / anclaje | Fotogramas | Dirección | FPS | Dependencias | Criterios de aceptación |
|---|---|---|---|---:|---|---|---|---:|---|---:|---|---|
| BG-001 | `dormitory_background.png` | `assets/backgrounds/year_01/dormitory_background.png` | Dormitorio nocturno de fantasía académica: cama, escritorio, ventana, puerta y plano de suelo claramente legible; paleta azul/violeta con luz cálida; sin personajes, manuscrito, llave, runas activables, rótulos ni interfaz. | 1920×1080 | PNG RGB | No | Origen de pantalla arriba-izquierda; ajuste 1:1 a 1920×1080 | 1 | N/A | N/A | OBJ-001–OBJ-007, FG-001 | Fondo limpio y separado de objetos interactivos; perspectiva coherente; suelo compatible con el polígono transitable; sin texto incrustado ni arte provisional. |
| BG-002 | `herbology_background.png` | `assets/backgrounds/year_01/herbology_background.png` | Sala de Herbolaria de la misma Academia: arquitectura arcana, mesas y estanterías, iluminación vegetal cálida y una salida reconocible al dormitorio; suelo amplio para navegar; sin personaje, planta interactiva ni UI. | 1920×1080 | PNG RGB | No | Origen de pantalla arriba-izquierda; ajuste 1:1 a 1920×1080 | 1 | N/A | N/A | OBJ-008, OBJ-009, FG-002 | Coincide con la dirección artística aprobada; salida y zona de interacción legibles; sin objetos que deban cambiar de estado pintados dentro del fondo. |

## Elementos de primer plano y oclusión

| ID | Archivo | Ruta exacta en el proyecto | Descripción visual | Resolución | Formato | Transparencia | Pivote / anclaje | Fotogramas | Dirección | FPS | Dependencias | Criterios de aceptación |
|---|---|---|---|---:|---|---|---|---:|---|---:|---|---|
| FG-001 | `dormitory_foreground_plant.png` | `assets/foreground/year_01/dormitory_foreground_plant.png` | Planta ornamental cercana a cámara, con maceta y hojas que puedan cubrir parcialmente a Aren al pasar por detrás; sin texto ni personajes. | 420×560 | PNG RGBA | Sí | Centro de los pies de la maceta `(210, 544)` | 1 | N/A | N/A | BG-001, CHR-003–CHR-010 | Silueta limpia, alpha sin halo, escala legible a 1920×1080 y oclusión correcta por Y-sort. |
| FG-002 | `herbology_foreground_leaves.png` | `assets/foreground/year_01/herbology_foreground_leaves.png` | Hojas y tallos de borde de cámara para crear profundidad sin tapar la salida, la mesa ni la planta interactiva. | 600×720 | PNG RGBA | Sí | Base de los tallos, centro `(300, 704)` | 1 | N/A | N/A | BG-002, CHR-003–CHR-010 | Capa independiente; alpha limpio; no oculta hotspots ni áreas transitables. |

## Personajes: hojas de modelo

| ID | Archivo | Ruta exacta en el proyecto | Descripción visual | Resolución | Formato | Transparencia | Pivote / anclaje | Fotogramas | Dirección | FPS | Dependencias | Criterios de aceptación |
|---|---|---|---|---:|---|---|---|---:|---|---:|---|---|
| CHR-001 | `aren_turnaround.png` | `assets/characters/aren/aren_turnaround.png` | Hoja de modelo aprobable para Aren: cuerpo entero frontal, tres cuartos, perfil y espalda; ropa, paleta y proporciones constantes; no añadir datos de edad, raza, clan o historia sin autorización. | 2048×2048 | PNG RGBA | Sí | Pies sobre una línea común; centro de cada vista | 4 vistas | Frontal, 3/4, perfil y espalda | N/A | GAME-DESIGN; aprobación del autor | Cuatro vistas coherentes y limpias; sin texto de canon inventado; diseño aprobado antes de animar. |
| CHR-002 | `peludo_turnaround.png` | `assets/characters/peludo/peludo_turnaround.png` | Hoja de modelo del Peludo: criatura compacta y redonda, pelo marrón/gris desordenado, ojo frontal grande y patitas pequeñas; vistas consistentes, sin imponer jarra u otro accesorio. | 2048×2048 | PNG RGBA | Sí | Base de las patitas, centro de cada vista | 4 vistas | Frontal, 3/4, perfil y espalda | N/A | Descripción aprobada en `docs/ARKHANA_CANON.md` | Conserva silueta y proporciones descritas por el autor; sin rasgos de otra franquicia; aprobación antes de animar. |

## Personajes: spritesheets

| ID | Archivo | Ruta exacta en el proyecto | Descripción visual | Resolución | Formato | Transparencia | Pivote / anclaje | Fotogramas | Dirección | FPS | Dependencias | Criterios de aceptación |
|---|---|---|---|---:|---|---|---|---:|---|---:|---|---|
| AN-001 | `aren_idle.png` | `assets/characters/aren/aren_idle.png` | Reposo sutil: respiración y parpadeo, sin desplazamiento del punto de apoyo. Celda 280×420; 4 columnas × 8 filas. | 1120×3360 atlas | PNG RGBA | Sí | Pies centrados en `(140, 410)` en cada celda | 32 (4×8) | 8 rumbos: N, NE, E, SE, S, SW, W, NW | 6 | CHR-001, BG-001/002 | Cajas y pivote idénticos; filas rotuladas en metadatos; no espejar detalles asimétricos. |
| AN-002 | `aren_walk.png` | `assets/characters/aren/aren_walk.png` | Ciclo de caminar completo para movimiento point-and-click; celda 280×420; 8 columnas × 8 filas. | 2240×3360 atlas | PNG RGBA | Sí | Pies centrados en `(140, 410)` en cada celda | 64 (8×8) | 8 rumbos: N, NE, E, SE, S, SW, W, NW | 10 | CHR-001, AN-001, BG-001/002 | Ciclo continuo, altura y pivote estables; lectura clara en direcciones frontales y posteriores. |
| AN-003 | `aren_talk.png` | `assets/characters/aren/aren_talk.png` | Variación de conversación con movimiento facial y gestual discreto; celda 280×420; 4 columnas × 8 filas. | 1120×3360 atlas | PNG RGBA | Sí | Pies centrados en `(140, 410)` en cada celda | 32 (4×8) | 8 rumbos | 6 | CHR-001, AN-001 | Bucle suave; boca y gesto legibles; no altera la silueta ni la posición de los pies. |
| AN-004 | `aren_interact.png` | `assets/characters/aren/aren_interact.png` | Alcanzar, coger o accionar un objeto con una animación breve que vuelva a reposo; celda 280×420; 6 columnas × 8 filas. | 1680×3360 atlas | PNG RGBA | Sí | Pies centrados en `(140, 410)` en cada celda | 48 (6×8) | 8 rumbos | 8 | CHR-001, AN-001 | Acción de una sola ejecución; objeto y mano permanecen dentro del encuadre; final vuelve a idle. |
| AN-005 | `peludo_idle.png` | `assets/characters/peludo/peludo_idle.png` | Reposo cómico: respiración y parpadeo; mantener ojo frontal y forma redonda. Celda 360×360; 4 columnas × 8 filas. | 1440×2880 atlas | PNG RGBA | Sí | Centro entre las patitas `(180, 342)` | 32 (4×8) | 8 rumbos | 6 | CHR-002, BG-001/002 | No cambia el tamaño de la criatura ni el punto de apoyo; bucle sin saltos. |
| AN-006 | `peludo_walk.png` | `assets/characters/peludo/peludo_walk.png` | Desplazamiento corto con pequeños rebotes; celda 360×360; 6 columnas × 8 filas. | 2160×2880 atlas | PNG RGBA | Sí | Centro entre las patitas `(180, 342)` | 48 (6×8) | 8 rumbos | 8 | CHR-002, AN-005 | Rebote consistente; silueta y ojo no se deforman; compatible con escala por profundidad. |
| AN-007 | `peludo_talk.png` | `assets/characters/peludo/peludo_talk.png` | Habla con cambios sutiles del ojo, boca y pelo para acompañar subtítulos; celda 360×360; 4 columnas × 8 filas. | 1440×2880 atlas | PNG RGBA | Sí | Centro entre las patitas `(180, 342)` | 32 (4×8) | 8 rumbos | 6 | CHR-002, AN-005 | Bucle legible en tamaño de juego, sin movimientos bruscos. |
| AN-008 | `peludo_react.png` | `assets/characters/peludo/peludo_react.png` | Reacción de sorpresa/alegría, una sola vez, para diálogo o acertijo; celda 360×360; 5 columnas × 8 filas. | 1800×2880 atlas | PNG RGBA | Sí | Centro entre las patitas `(180, 342)` | 40 (5×8) | 8 rumbos | 12 | CHR-002, AN-005 | Animación breve, vuelve a idle y no impone accesorios ni personalidad no aprobada. |

## Retratos de diálogo

| ID | Archivo | Ruta exacta en el proyecto | Descripción visual | Resolución | Formato | Transparencia | Pivote / anclaje | Fotogramas | Dirección | FPS | Dependencias | Criterios de aceptación |
|---|---|---|---|---:|---|---|---|---:|---|---:|---|---|
| POR-001 | `aren_portraits.png` | `assets/portraits/aren/aren_portraits.png` | Atlas 2×2 de Aren con expresiones neutral, curioso, preocupado y alegre; encuadre de hombros/cara. | 1024×1024 atlas; celdas 512×512 | PNG RGBA | Sí | Centro de ojos en la misma coordenada por celda | 4 retratos | Frontal/3⁄4 | N/A | CHR-001 | Expresiones distinguibles y coherentes con el modelo aprobado; margen transparente uniforme. |
| POR-002 | `peludo_portraits.png` | `assets/portraits/peludo/peludo_portraits.png` | Atlas 2×2 del Peludo con expresiones neutral, curioso, divertido y sorprendido; conservar su ojo frontal característico. | 1024×1024 atlas; celdas 512×512 | PNG RGBA | Sí | Centro del ojo en la misma coordenada por celda | 4 retratos | Frontal/3⁄4 | N/A | CHR-002 | No alterar la silueta ni añadir jarra; legible dentro del menú de diálogo de 1920×1080. |

## Objetos interactivos e inventario

| ID | Archivo | Ruta exacta en el proyecto | Descripción visual | Resolución | Formato | Transparencia | Pivote / anclaje | Fotogramas | Dirección | FPS | Dependencias | Criterios de aceptación |
|---|---|---|---|---:|---|---|---|---:|---|---:|---|---|
| OBJ-001 | `ornate_key_world.png` | `assets/objects/year_01/ornate_key_world.png` | Llave antigua dorada, silueta clara sobre escritorio y tamaño suficiente para el hotspot. | 512×512 | PNG RGBA | Sí | Centro del aro `(256, 256)` | 1 | N/A | N/A | BG-001, OBJ-002 | Sin texto; alpha limpio; se distingue al tamaño de escena y coincide con el icono del inventario. |
| OBJ-002 | `ornate_key_inventory.png` | `assets/inventory/ornate_key_inventory.png` | Icono compacto de la misma llave, centrado y con margen uniforme. | 256×256 | PNG RGBA | Sí | Centro `(128, 128)` | 1 | N/A | N/A | OBJ-001, UI-001 | Legible en el slot de inventario; contorno visible sobre el panel definitivo. |
| OBJ-003 | `rune_note.png` | `assets/objects/year_01/rune_note.png` | Manuscrito/nota separado del fondo, con espacio para tres símbolos y marcas decorativas; el texto jugable se dibuja como texto localizable, no dentro de la ilustración. | 512×384 | PNG RGBA | Sí | Esquina inferior central, apoyada sobre mesa | 1 | N/A | N/A | BG-001 | No contiene texto incrustado; se distingue del fondo y permite sustituir la pista sin repintar la habitación. |
| OBJ-004 | `rune_sun_states.png` | `assets/objects/year_01/rune_sun_states.png` | Símbolo de Sol en dos estados claramente distintos: apagado y activado; estilo compatible con el relieve del mecanismo. | 512×256 atlas; celdas 256×256 | PNG RGBA | Sí | Centro de cada celda | 2 estados | N/A | N/A (cambio de estado) | BG-001, OBJ-007, VFX-001 | Los dos estados coinciden en tamaño/posición; el estado activado se reconoce sin depender solo del color. |
| OBJ-005 | `rune_leaf_states.png` | `assets/objects/year_01/rune_leaf_states.png` | Símbolo de Hoja en estados apagado/activado, silueta diferenciable del Sol y la Luna. | 512×256 atlas; celdas 256×256 | PNG RGBA | Sí | Centro de cada celda | 2 estados | N/A | N/A (cambio de estado) | BG-001, OBJ-007, VFX-001 | Coincide con la escala del resto de runas; contraste y forma accesibles. |
| OBJ-006 | `rune_moon_states.png` | `assets/objects/year_01/rune_moon_states.png` | Símbolo de Luna en estados apagado/activado, sin ambigüedad con los otros dos símbolos. | 512×256 atlas; celdas 256×256 | PNG RGBA | Sí | Centro de cada celda | 2 estados | N/A | N/A (cambio de estado) | BG-001, OBJ-007, VFX-001 | Coincide con la escala del resto de runas; la forma sigue siendo identificable en escala de grises. |
| OBJ-007 | `rune_mechanism_frame.png` | `assets/objects/year_01/rune_mechanism_frame.png` | Marco ornamental de piedra/madera para contener las tres runas; textura separada para que los símbolos puedan cambiar de estado. | 1024×512 | PNG RGBA | Sí | Centro inferior del marco | 1 | N/A | N/A | BG-001, OBJ-004–OBJ-006 | Huecos y anclajes coinciden con la composición del fondo aprobado; no contiene símbolos duplicados. |
| OBJ-008 | `herbology_plant.png` | `assets/objects/year_01/herbology_plant.png` | Planta mágica interactiva con maceta, hojas y centro luminoso; separada de la decoración de primer plano. | 3072×768 atlas; celdas 512×768 | PNG RGBA | Sí | Centro de la base de la maceta `(256, 744)` | 6 (crecimiento/bloom) | N/A | 8 (una vez; mantener último estado) | BG-002, VFX-003 | Estados ordenados desde reposo hasta floración; pivote fijo; último estado persistente tras completar la interacción. |
| OBJ-009 | `herbology_exit_marker.png` | `assets/objects/year_01/herbology_exit_marker.png` | Señal gráfica discreta junto a la salida de regreso; integrada como objeto separado si la arquitectura no la hace obvia. | 256×256 | PNG RGBA | Sí | Centro inferior | 1 | N/A | N/A | BG-002, UI-004 | No tapa la salida; conserva la lectura del entorno y permite localizar el hotspot. |

## Interfaz

| ID | Archivo | Ruta exacta en el proyecto | Descripción visual | Resolución | Formato | Transparencia | Pivote / anclaje | Fotogramas | Dirección | FPS | Dependencias | Criterios de aceptación |
|---|---|---|---|---:|---|---|---|---:|---|---:|---|---|
| UI-001 | `inventory_panel.png` | `assets/ui/inventory_panel.png` | Panel ornamental púrpura/oro para inventario, con espacio para iconos, descripción y estado activo. | 1920×120 | PNG RGBA; nueve-patch | Sí | Anclaje superior-izquierdo; márgenes de nueve-patch declarados | 1 | N/A | N/A | UI-006, OBJ-002 | Slots de tamaño consistente; contraste suficiente; se adapta a 1280×720 y 1920×1080. |
| UI-002 | `subtitle_panel.png` | `assets/ui/subtitle_panel.png` | Panel de subtítulos de alto contraste y área para nombre del hablante; dejar libres los rostros y la zona de juego. | 1600×240 | PNG RGBA; nueve-patch | Sí | Anclaje inferior-centro; margen interno indicado | 1 | N/A | N/A | UI-006, POR-001/002 | Texto largo no se recorta; contraste AA objetivo; panel legible con fondos claros y oscuros. |
| UI-003 | `dialogue_choices_panel.png` | `assets/ui/dialogue_choices_panel.png` | Panel para opciones ramificadas con estados normal, hover, foco de teclado y deshabilitado. | 720×480 | PNG RGBA; nueve-patch | Sí | Anclaje inferior-derecha del bloque de opciones | 4 estados | N/A | N/A | UI-006 | Estados inequívocos, foco visible y texto localizable sin incrustarlo en la imagen. |
| UI-004 | `cursor_atlas.png` | `assets/ui/cursor_atlas.png` | Atlas horizontal de los 13 cursores que consume la plantilla Popochiu actual (normal, interactuar, examinar, inventario y direcciones). | 702×54; celdas 54×54 | PNG RGBA | Sí | Punto activo del puntero declarado por estado; origen arriba-izquierda | 13 | N/A | N/A | GUI Popochiu; OBJ-002 | Mantener orden y tamaño de los 13 estados; hotspot del puntero preciso y siluetas visibles sobre el escenario. |
| UI-005 | `settings_icons.png` | `assets/ui/settings_icons.png` | Iconos de ajustes/guardar/cargar/volver/cerrar, con estados normal y hover según la plantilla. | 320×64; celdas 64×64 | PNG RGBA | Sí | Centro de cada celda; anclaje a controles | 5 | N/A | N/A | UI-006 | Iconos entendibles sin texto incrustado; legibles a escala 1× y con teclado/foco. |
| UI-006 | `interface_font_regular.otf` | `assets/fonts/interface_font_regular.otf` | Tipografía de lectura para subtítulos, opciones y descripciones, con soporte completo de español. | N/A (fuente escalable; entregar muestras a 16–48 px) | OTF | N/A | Métricas de línea y baseline documentados | 1 familia | N/A | N/A | UI-001–005 | Licencia redistribuible incluida; ñ, tildes, signos y BBCode legibles; sin clipping en textos largos. |
| UI-007 | `interface_font_display.otf` | `assets/fonts/interface_font_display.otf` | Tipografía ornamental de títulos y etiquetas breves, subordinada a la fuente de lectura. | N/A (fuente escalable; entregar muestras a 24–72 px) | OTF | N/A | Baseline y altura-x documentados | 1 familia | N/A | N/A | UI-001–006 | Licencia redistribuible; caracteres españoles completos; no usar para párrafos ni subtítulos largos. |
| UI-008 | `daily_schedule_hud.png` | `assets/ui/daily_schedule_hud.png` | Panel compacto para mostrar jornada, franja y contador de visitas; dejar texto y estados como controles Godot independientes, sin rótulos incrustados. | 520×144 | PNG RGBA; nueve-patch | Sí | Anclaje superior-derecho; márgenes de nueve-patch indicados | 1 | N/A | N/A | UI-006/007; GUI Popochiu | Mantiene contraste y espacio para localización; no tapa rostros, hotspots ni controles; legible a 1920×1080 y 1280×720. |
| UI-009 | `daily_map_panel.png` | `assets/ui/daily_map_panel.png` | Panel de navegación de la Academia con áreas para jornada/franja, cupos, destinos, avisos de bloqueo y confirmación de descanso; no incluir nombres ni textos pintados. La versión actual presenta destinos como lista; un esquema ilustrado se hará solo si se aprueba el mapa canónico. | 1120×820 | PNG RGBA; nueve-patch | Sí | Anclaje centro de pantalla; márgenes internos y área segura para botones documentados | 1 | N/A | N/A | UI-006/007, UI-008, destinos aprobados | Botones, foco y estados deshabilitados siguen siendo interactivos y legibles; el bloqueo no depende solo del color; escala sin recorte y mantiene contraste con el overlay. |

## Efectos visuales

| ID | Archivo | Ruta exacta en el proyecto | Descripción visual | Resolución | Formato | Transparencia | Pivote / anclaje | Fotogramas | Dirección | FPS | Dependencias | Criterios de aceptación |
|---|---|---|---|---:|---|---|---|---:|---|---:|---|---|
| VFX-001 | `rune_glow.png` | `assets/vfx/year_01/rune_glow.png` | Halo mágico suave para una runa activada; sin forma de runa propia para poder reutilizarlo. | 1536×256; celdas 256×256 | PNG RGBA | Sí | Centro del símbolo | 6 | Expansión y contracción | 12 | OBJ-004–006 | Loop continuo, alpha sin borde, no oscurece ni oculta la forma de la runa. |
| VFX-002 | `door_unlock_spark.png` | `assets/vfx/year_01/door_unlock_spark.png` | Destello breve de cerradura al completar requisitos y abrir la puerta. | 2048×256; celdas 256×256 | PNG RGBA | Sí | Centro de la cerradura | 8 | Estallido desde el centro | 12 | OBJ-007, BG-001 | Una sola reproducción, sin residuos visuales y con lectura clara sobre puerta oscura. |
| VFX-003 | `plant_bloom.png` | `assets/vfx/year_01/plant_bloom.png` | Brillo y partículas acompañando el último estado de floración de Herbolaria. | 2048×256; celdas 256×256 | PNG RGBA | Sí | Base del foco luminoso | 8 | Ascendente | 10 | OBJ-008, BG-002 | Una sola reproducción, alpha limpio, no oculta el arte de la planta ni el texto. |
| VFX-004 | `room_transition_magic.png` | `assets/vfx/room_transition_magic.png` | Transición ornamental corta entre habitaciones, compatible con fundido accesible de Popochiu. | 3072×256; celdas 256×256 | PNG RGBA | Sí | Centro de pantalla | 12 | Barrido horizontal | 12 | BG-001/002, GUI Popochiu | No bloquea entrada ni salida; respetar opción de reducir/omitir efectos y no exceder la duración acordada. |

## Sonidos

| ID | Archivo | Ruta exacta en el proyecto | Descripción | Resolución | Formato | Transparencia | Pivote / anclaje | Fotogramas | Dirección | FPS | Dependencias | Criterios de aceptación |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| SFX-001 | `key_pickup.wav` | `assets/audio/sfx/key_pickup.wav` | Tintineo corto y cálido al recoger la llave; sin voz. | N/A | WAV, 48 kHz, 24-bit, mono | N/A | N/A | N/A | N/A | N/A | OBJ-001/002 | Pico sin clipping, inicio/fin limpios y volumen equilibrado con diálogo. |
| SFX-002 | `rune_activate.wav` | `assets/audio/sfx/rune_activate.wav` | Tono mágico breve al seleccionar correctamente cada símbolo. | N/A | WAV, 48 kHz, 24-bit, mono | N/A | N/A | N/A | N/A | N/A | OBJ-004–006, VFX-001 | Variante repetible sin fatiga; no depende solo del sonido para comunicar el acierto. |
| SFX-003 | `rune_reset.wav` | `assets/audio/sfx/rune_reset.wav` | Señal suave de reinicio de la secuencia incorrecta, distinguible del acierto sin resultar punitiva. | N/A | WAV, 48 kHz, 24-bit, mono | N/A | N/A | N/A | N/A | N/A | OBJ-004–006 | Sin pico agresivo; duración breve; feedback visual/subtitulado continúa disponible. |
| SFX-004 | `door_unlock.wav` | `assets/audio/sfx/door_unlock.wav` | Giro de llave y mecanismo antiguo al desbloquear la puerta. | N/A | WAV, 48 kHz, 24-bit, estéreo opcional | N/A | N/A | N/A | N/A | N/A | OBJ-001, OBJ-007 | Capas sincronizadas; final natural; no suena si faltan requisitos. |
| SFX-005 | `door_open.wav` | `assets/audio/sfx/door_open.wav` | Apertura breve de puerta de madera/piedra mágica tras el desbloqueo. | N/A | WAV, 48 kHz, 24-bit, estéreo opcional | N/A | N/A | N/A | N/A | N/A | BG-001/002 | Sin colas abruptas; coherente con la arquitectura final. |
| SFX-006 | `plant_bloom.wav` | `assets/audio/sfx/plant_bloom.wav` | Sonido delicado de crecimiento/floración, sin voz ni melodía reconocible ajena. | N/A | WAV, 48 kHz, 24-bit, estéreo opcional | N/A | N/A | N/A | N/A | N/A | OBJ-008, VFX-003 | Sin clipping; final suave; opcionalmente silenciable como SFX. |
| SFX-007 | `ui_select.wav` | `assets/audio/sfx/ui_select.wav` | Confirmación discreta para selección de inventario y opciones. | N/A | WAV, 48 kHz, 24-bit, mono | N/A | N/A | N/A | N/A | N/A | UI-001–005 | No se confunde con error ni con selección de objeto; volumen bajo. |
| SFX-008 | `footstep_wood_01.wav` | `assets/audio/sfx/footstep_wood_01.wav` | Primer paso sobre madera del dormitorio, sonido corto con transitorio suave. | N/A | WAV, 48 kHz, 24-bit, mono | N/A | N/A | N/A | N/A | N/A | BG-001, AN-002 | Toma distinta de las siguientes; sin clipping ni cola abrupta. |
| SFX-009 | `footstep_wood_02.wav` | `assets/audio/sfx/footstep_wood_02.wav` | Segunda variación de paso sobre madera, mismo material y nivel percibido. | N/A | WAV, 48 kHz, 24-bit, mono | N/A | N/A | N/A | N/A | N/A | BG-001, AN-002, SFX-008 | Variación no idéntica; nivel y duración compatibles con SFX-008. |
| SFX-010 | `footstep_wood_03.wav` | `assets/audio/sfx/footstep_wood_03.wav` | Tercera variación de paso sobre madera, misma superficie. | N/A | WAV, 48 kHz, 24-bit, mono | N/A | N/A | N/A | N/A | N/A | BG-001, AN-002, SFX-008 | Variación no idéntica; sin clipping ni eco excesivo. |
| SFX-011 | `footstep_wood_04.wav` | `assets/audio/sfx/footstep_wood_04.wav` | Cuarta variación de paso sobre madera, misma superficie. | N/A | WAV, 48 kHz, 24-bit, mono | N/A | N/A | N/A | N/A | N/A | BG-001, AN-002, SFX-008 | Variación no idéntica; volumen equilibrado con diálogo. |
| SFX-012 | `footstep_stone_01.wav` | `assets/audio/sfx/footstep_stone_01.wav` | Primer paso sobre piedra/loseta de Herbolaria, algo más resonante que madera. | N/A | WAV, 48 kHz, 24-bit, mono | N/A | N/A | N/A | N/A | N/A | BG-002, AN-002 | Toma diferenciable de madera; sin clipping ni cola abrupta. |
| SFX-013 | `footstep_stone_02.wav` | `assets/audio/sfx/footstep_stone_02.wav` | Segunda variación de paso sobre piedra/loseta, mismo material y nivel percibido. | N/A | WAV, 48 kHz, 24-bit, mono | N/A | N/A | N/A | N/A | N/A | BG-002, AN-002, SFX-012 | Variación no idéntica; nivel y duración compatibles con SFX-012. |
| SFX-014 | `footstep_stone_03.wav` | `assets/audio/sfx/footstep_stone_03.wav` | Tercera variación de paso sobre piedra/loseta, misma superficie. | N/A | WAV, 48 kHz, 24-bit, mono | N/A | N/A | N/A | N/A | N/A | BG-002, AN-002, SFX-012 | Variación no idéntica; sin clipping ni eco excesivo. |
| SFX-015 | `footstep_stone_04.wav` | `assets/audio/sfx/footstep_stone_04.wav` | Cuarta variación de paso sobre piedra/loseta, misma superficie. | N/A | WAV, 48 kHz, 24-bit, mono | N/A | N/A | N/A | N/A | N/A | BG-002, AN-002, SFX-012 | Variación no idéntica; volumen equilibrado con diálogo. |

## Música

| ID | Archivo | Ruta exacta en el proyecto | Descripción | Resolución | Formato | Transparencia | Pivote / anclaje | Fotogramas | Dirección | FPS | Dependencias | Criterios de aceptación |
|---|---|---|---|---|---|---|---|---|---|---|---|
| MUS-001 | `dormitory_theme.ogg` | `assets/audio/music/dormitory_theme.ogg` | Tema ambiental nocturno, íntimo y curioso para el dormitorio; sin melodías de terceros. | N/A | OGG Vorbis, 48 kHz, estéreo | N/A | N/A | N/A | N/A | N/A | BG-001 | Loop de 90–150 s sin salto audible; derechos y loudness documentados; deja espacio a subtítulos/voz. |
| MUS-002 | `herbology_theme.ogg` | `assets/audio/music/herbology_theme.ogg` | Tema cálido y misterioso para Herbolaria, relacionado armónicamente con el dormitorio. | N/A | OGG Vorbis, 48 kHz, estéreo | N/A | N/A | N/A | N/A | N/A | BG-002, MUS-001 | Loop de 90–150 s limpio; transición entre temas sin clic ni cambio brusco de volumen. |

## Ambientes

| ID | Archivo | Ruta exacta en el proyecto | Descripción | Resolución | Formato | Transparencia | Pivote / anclaje | Fotogramas | Dirección | FPS | Dependencias | Criterios de aceptación |
|---|---|---|---|---|---|---|---|---|---|---|---|
| AMB-001 | `dormitory_night.ogg` | `assets/audio/ambience/dormitory_night.ogg` | Ambiente nocturno muy sutil: viento lejano y madera del edificio; sin voces inteligibles. | N/A | OGG Vorbis, 48 kHz, estéreo | N/A | N/A | N/A | N/A | N/A | BG-001, MUS-001 | Loop de 30–60 s sin cortes; se mezcla por debajo de música y diálogo. |
| AMB-002 | `herbology_room.ogg` | `assets/audio/ambience/herbology_room.ogg` | Ambiente interior de plantas: hojas, burbujeo mágico tenue y resonancia de sala. | N/A | OGG Vorbis, 48 kHz, estéreo | N/A | N/A | N/A | N/A | N/A | BG-002, MUS-002 | Loop de 30–60 s sin cortes; no se interpreta como voz ni depende de auriculares estéreo. |

## Voces: preparación futura, no encargo de grabación

Las líneas actuales se muestran como subtítulos nativos de Popochiu (`Character.say`)
y el sistema de personajes admite cues de voz. No hay grabaciones ni casting
aprobados. Cuando el autor apruebe el guion y los intérpretes, solicitar una toma
por línea con identificador estable, por ejemplo
`assets/audio/voices/es/aren/aren_es_<dialogue_id>.ogg` y
`assets/audio/voices/es/peludo/peludo_es_<dialogue_id>.ogg`; registrar en el
manifest cada archivo, hablante, ID de línea, licencia y aprobación. No generar
ni fingir voces definitivas para esta fase.

## Mapeo de los placeholders actuales

| ID provisional | Archivo actual | Sustitución principal |
|---|---|---|
| PRV-001 | `assets/provisional/dormitory_background.svg` | BG-001 más objetos interactivos separados |
| PRV-002 | `assets/provisional/herbology_background.svg` | BG-002 más OBJ-008 y FG-002 |
| PRV-003 | `assets/provisional/aren_placeholder.svg` | CHR-001 y AN-001–AN-004 |
| PRV-004 | `assets/provisional/peludo_placeholder.svg` | CHR-002, AN-005–AN-008 y POR-002 |
| PRV-005 | `assets/provisional/plant_foreground.svg` | FG-001/002 y OBJ-008 (según uso) |
| PRV-006 | `assets/provisional/key_icon.svg` | OBJ-001 y OBJ-002 |
