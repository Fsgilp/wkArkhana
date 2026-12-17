# ARKHANA: La Academia

Proyecto de aventura gráfica 2D point-and-click para Windows, construido con
Godot 4.7 Standard y Popochiu 2.2.1. La primera fase jugable propuesta,
**La llave secreta**, contiene el Dormitorio de la Academia y la Sala de
Herbolaria. La historia, Aren, la llave y el orden de runas siguen pendientes de
aprobación del autor; no son canon.

## Abrir y ejecutar

En este equipo, Godot 4.7 portable está en `tools/.local/godot-4.7/` y Popochiu
2.2.1 ya está incluido y habilitado. No se necesita reinstalar nada.

1. Abre `Godot_v4.7-stable_win64.exe` desde esa carpeta e importa este
   `project.godot` si no aparece en el Project Manager.
2. Espera a que termine el escaneo de recursos.
3. Pulsa **F5 / Ejecutar proyecto** para abrir el menú principal. Selecciona
   **Nueva partida** para iniciar P0 desde el Dormitorio.
4. El viewport lógico es 1920×1080; la ventana inicial se solicita a 1280×720 y
   Godot escala el contenido.

El idioma inicial es español. Desde **Ajustes → Idioma** puedes cambiar entre
español e inglés; la preferencia se conserva entre ejecuciones.

Desde VS Code, abre **Terminal → Ejecutar tarea… → ARKHANA: Ejecutar juego**
para lanzar el menú y juego a pantalla completa. Usa
**ARKHANA: Ejecutar juego en ventana** para abrirlos a 1280×720. Para iterar sobre
el código, ejecuta
**ARKHANA: Abrir Godot Editor** y luego pulsa **F5** en Godot. Guardar cambios
en scripts GDScript puede activar la recarga en caliente del editor; no se
garantiza para cambios de escenas, recursos o estado de ejecución, que pueden
requerir detener y volver a iniciar el juego. Las tareas de ejecución directa no
vigilan ni recargan archivos.

Desde PowerShell, el chequeo reproducible de versión e importación es:

```powershell
.\tools\check-environment.ps1
```

La exportación Windows aún no está configurada: primero hay que crear y probar
el preset `Windows Desktop` e instalar las plantillas coincidentes con Godot
4.7. Después se podrá ejecutar `.\tools\build-windows.ps1`.

## Controles y recorrido

- **Clic izquierdo**: ejecuta el verbo seleccionado sobre el objetivo; con
  **Caminar a**, el suelo envía a Aren por las zonas transitables de Popochiu.
- **Clic derecho**: hace caminar a Aren al punto señalado.
- **Nueve verbos e inventario**: selecciona una acción en el panel inferior;
  para usar un objeto, selecciónalo y haz clic en el objetivo. La interfaz y el
  inventario usan los componentes nativos de Popochiu.
- **Ajustes**: cambia idioma, configura el texto clásico y abre los paneles de
  guardado/carga de Popochiu.
- **Jornada / mapa**: el HUD muestra franja y visitas; abre el mapa con el
  botón o con **M**. Elige Dormitorio o Herbolaria desde el panel; los destinos
  no disponibles aparecen deshabilitados. Cada viaje desde el mapa consume una
  visita. Las transiciones internas entre ambas salas mantienen la visita
  activa. **Descansar** regresa al Dormitorio y comienza otra jornada.

Recorrido propuesto: habla con Peludo y pregunta por las runas; encuentra la
nota y la llave en el dormitorio; activa Sol → Hoja → Luna; selecciona la llave
y úsala en la puerta; en Herbolaria, interactúa con la planta y vuelve por la
salida. Una secuencia incorrecta se reinicia y no consume la llave.

Los subtítulos se muestran mediante `PopochiuCharacter.say()`. Los personajes
conservan el campo nativo de cues de voz para una futura grabación; no hay voces
ni audio final todavía. El guardado de Popochiu persiste el inventario y los
flags de progreso.

## Estructura de trabajo

- `game/`: menú nativo, Rooms, Characters, diálogos, objetos y GUI de Popochiu.
- `assets/provisional/`: seis SVG claramente provisionales; no son arte
  aprobado.
- `content/year_01/`: organización narrativa del primer curso, pendiente de
  crecer con los capítulos aprobados.
- `docs/`: canon, diseño, arquitectura, toolchain, estado y solicitudes de arte.
- `tests/`: regresión headless permanente, ejecutable aparte del juego normal;
  véase [`tests/README.md`](tests/README.md).
- `addons/popochiu/`: framework original, sin modificaciones intencionadas.

Para añadir una habitación o un personaje, usa el dock/fábricas de Popochiu y
mantén navegación, hotspots, diálogos e inventario en sus tipos nativos. No
añadas un segundo motor point-and-click. Consulta `docs/ARCHITECTURE.md` antes
de alterar la estructura.

## Sustitución de recursos

El contrato de importación completo, con nombres, rutas, tamaños, pivotes,
fotogramas, direcciones, FPS y aceptación, está en
[`docs/ASSET_REQUESTS.md`](docs/ASSET_REQUESTS.md). El inventario actual de
placeholders y su estado legal se registra en
[`docs/ASSET_MANIFEST.csv`](docs/ASSET_MANIFEST.csv). Al recibir arte definitivo:

1. confirma diseño, autoría, licencia y aprobación;
2. conserva los originales en `assets/references/` y separa capas exportables;
3. importa cada recurso en su ruta contractual y actualiza las referencias de
   escena sin borrar ni sobrescribir originales del autor;
4. verifica pivotes, tamaño, oclusión, subtítulos y hotspot dentro de Godot.

## Estado y límites

El menú principal V2, sus traducciones CSV, créditos JSON y la transición a P0
se comprueban en ejecución headless con `tests/menu_ui0_regression.gd`.
Diálogos, inventario, acertijo, navegación, transiciones y guardado/carga, además
del límite de tres visitas y el reinicio de jornada, se verifican con
`tests/p0_regression.gd`. No se ha hecho aún una aceptación visual del menú/P0
ni una exportación Windows. Los SVG son placeholders; no se afirma que la demo
esté acabada comercialmente. Consulta
[`docs/IMPLEMENTATION_STATUS.md`](docs/IMPLEMENTATION_STATUS.md) para resultados
exactos y pendientes.
