# Diseño del juego

## Identidad

- Título de trabajo: **ARKHANA: La Academia** / **ARKHANA: Academy of Kizo**.
- Género: aventura gráfica clásica 2D point-and-click, narrativa, exploración,
  humor y puzles.
- Plataforma inicial: Windows x64, sin conexión; ratón y teclado.
- Motor: Godot 4.7 Standard y Popochiu 2.2.1. Popochiu proporciona habitaciones,
  navegación, personajes, objetos interactivos, diálogos e inventario.
- La referencia de género es orientativa. No reproducir personajes, fondos,
  interfaz, sonidos ni otros elementos de obras existentes.

## Vertical slice: «La llave secreta» (propuesta, no canon)

Aren, protagonista provisional, está en un dormitorio de la Academia durante la
noche. El Peludo parece conocer un secreto relacionado con Herbolaria. Para
acceder a esa sala, el jugador conversa, examina un manuscrito, consigue una
llave y resuelve un mecanismo de tres runas. La secuencia debe explicarse
mediante una pista legible dentro del juego. La demostración termina al llegar a
Herbolaria.

El nombre, edad, raza, clan, historia y apariencia de Aren, así como este
incidente, el dormitorio y cualquier diálogo o mecánica, son propuestas que
requieren validación del autor.

## Flujo y requisitos de aceptación

1. Inicio: nueva partida, continuar solo si existe una partida válida, opciones
   y salir.
2. Dormitorio: clic en el suelo ordena caminar; los límites y obstáculos de la
   habitación se respetan. Los clics en personajes y objetos usan acciones
   contextuales de Popochiu.
3. Peludo: conversación con humor y opciones; la llave se obtiene una sola vez.
4. Manuscrito: muestra la pista del orden de runas.
5. Mecanismo: tres símbolos legibles, intentos ilimitados, feedback, reinicio y
   pista opcional. Una combinación incorrecta no abre la puerta.
6. Puerta: no permite entrar antes de cumplir los requisitos y ofrece mensajes
   útiles si falta algo. Tras resolver el mecanismo, permite pasar.
7. Herbolaria: transición desde el dormitorio y cierre claro de la demo.

No debe haber estados sin salida. Los objetos no desaparecen antes de poder
usarse. Reiniciar crea una partida limpia. Guardado, pausa, opciones, volumen,
pantalla completa, accesibilidad y localización se incorporan después de validar
el flujo básico y el mecanismo de guardado de Popochiu.

## Fuera del MVP

Siete cursos completos, mundo abierto, combate complejo, multijugador,
monetización, voz profesional obligatoria, IA generativa en tiempo real,
integración Steamworks y reglas no aprobadas de Arena de Clanes.

## Alcance incremental P0 (GDD v2)

El primer incremento conserva la aventura existente y añade tres visitas
diarias, navegación por mapa/selector, descanso, guardado/carga de una visita
activa y pruebas de regresión. Se reutilizan las dos habitaciones y todos los
tipos nativos de Popochiu; no se implementan RPG, exámenes ni combate en este
hito. El detalle fuente está en
[`ARKHANA_GAME_DESIGN_DOCUMENT_V2.md`](ARKHANA_GAME_DESIGN_DOCUMENT_V2.md).

Decisiones de prototipo configurables, no canon: las franjas se rotulan
Mañana/Mediodía/Tarde/Noche sin asignar fechas ni duración oficial; repetir un
destino consume otra visita; Dormitorio al inicio es gratuito; los cambios
internos de sala durante una visita no cobran otra; el descanso temprano está
activado por configuración y requiere confirmación. La aceptación visual del
mapa, HUD y guardado sigue pendiente.
