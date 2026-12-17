# Arquitectura

## Base técnica

Godot 4.7 Standard (GDScript) con Popochiu 2.2.1. La pareja está publicada como
compatible en la documentación oficial de Popochiu. El addon en
`addons/popochiu/` es una dependencia de terceros; conservar su licencia y no
editar su implementación para resolver problemas del juego.

Popochiu es la única capa de aventura: usar sus Rooms, Characters, Props,
Hotspots, navegación, diálogos e inventario. No implementar un segundo motor de
point-and-click ni duplicar las APIs del framework. Antes de programar, confirmar
la API en el código de esta versión y en su documentación.

## Código propio

Añadir módulos solo cuando se necesiten para:

- progreso y estado narrativo explícito;
- puzles y validación de requisitos;
- calendario/visitas de P0, como dominio pequeño adaptado a la navegación de
  Rooms ya existente;
- opciones/localización;
- persistencia compatible con el guardado de Popochiu.

Preferir GDScript tipado, señales para desacoplar, claves estables para textos e
identificadores persistentes para objetos/estado. Las transiciones deben ser
idempotentes y el inventario no debe duplicar recompensas.

`DailySchedule` es dueño del índice de jornada, franja, cupo diario, visita
activa y su historial. No reemplaza el cambio de Rooms de Popochiu: el servicio
coordina los viajes del mapa y registra cambios internos entre Dormitorio y
Herbolaria. `Globals.on_save()`/`on_load()` adaptan su snapshot versionado al
slot nativo de Popochiu; no se crea un segundo sistema de guardado. Las franjas
y descanso temprano permanecen configurables y provisionales hasta aprobación
de canon.

`GameLocale` registra español e inglés mediante `TranslationServer`, aplica la
preferencia guardada en `user://settings.cfg` y notifica a los controles propios
cuando cambia el idioma. Los diálogos se traducen con `tr()` y `PopochiuCharacter.say()`;
la GUI de nueve verbos y el HUD actualizan sus etiquetas conservando los
componentes de interfaz de Popochiu.

## Organización

- `content/year_01/`: escenas y datos narrativos del primer curso creados conforme
  al flujo real del editor Popochiu.
- `assets/`: recursos de juego por categoría.
- `docs/`: diseño, canon, arquitectura, solicitudes y estado.
- `tools/`: automatización PowerShell, sin rutas privadas codificadas.

No inventar estructura interna de Popochiu. La estructura runtime y las escenas
de juego se generarán mediante el asistente/editor del addon, después de abrirlo
con Godot.
