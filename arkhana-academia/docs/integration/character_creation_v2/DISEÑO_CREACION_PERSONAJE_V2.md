# UI-CREATE V2 — Creación de personaje
Actualización visual frente a V1. Pendiente de comprobación visual en el equipo del autor antes de la integración definitiva.

## Decisiones vinculantes
D001–D002 protagonista parcialmente personalizable, chico/chica. D003–D004 elección directa del clan o cuestionario opcional orientativo, siempre decisión del jugador. D006–D007 14 clanes autorizados; no incluir Hire ni Auguste. D008 apariencia limitada compatible con el clan. D009–D018 atributos, habilidades, corrupción, ventajas/desventajas y Arkhánico inicial según reglamento oficial; exactitudes pendientes. D023 tres dificultades; sus efectos concretos siguen pendientes.

**Regla cromática del autor:** ver `DIRECCION_ARTISTICA_CANON.md`. El morado queda prohibido en ropajes, telas, ojos y rasgos ordinarios, por su asociación al Muro y sus lokis.

## Pantalla de identidad
- Conservar estructura y navegación: Identidad → Clan → Aspecto → Ficha.
- Nombre, chico/chica y dificultad Fácil/Normal/Difícil, Normal por defecto. El nombre tiene máximo de 32 caracteres en esta propuesta visual; validar antes de formalizarlo como regla.
- Sin texto de prototipo, etiqueta de versión ni debug en la esquina inferior izquierda. Mantener los controles de movimiento y pantalla completa.
- Fondo cálido con estandartes azules, alumnos en azul marino, oro, marfil y cuero, sin morado. Identidad de clan y personalización real todavía pendientes.
- Ayudas breves visibles al pasar el ratón (aprox. 200 ms), al recorrer los campos por teclado, y con interacción táctil cuando proceda. No interceptan clics, no cambian la selección, no desbordan la ventana; desaparecen al abandonar el control, cambiar de etapa o pulsar Escape.
- Usar las claves `CREATE_HELP_*` del CSV. Las descripciones de dificultad expresan intención de diseño: no prometen multiplicadores de daño, tiradas, recompensas o ventajas aún sin acordar.
- La demo HTML usa nombres/textos en español. El CSV centraliza la localización ES/EN propuesta para Godot; al editar el CSV no se modifica automáticamente el HTML offline.

## Etapas siguientes
1. Identidad: nombre del personaje, chico/chica y dificultad.
2. Clan: elección directa o cuestionario. La maqueta solo permite elegir método. No crear un catálogo ni preguntas inventadas.
3. Aspecto: opciones limitadas posteriores a la selección del clan, según el diseño canónico.
4. Ficha: características oficiales, generación siguiendo los métodos oficiales, ventajas, habilidades, corrupción y poder inicial de clan; confirmar únicamente con datos y reglas validados.

## Recursos
- `salon_academia.jpg`: fondo ilustrado sin personajes ni textos, editado conservando el encuadre del original (1671×941).
- `alumnos_base_atlas.webp`: atlas RGBA 1536×1024, transparente, chico izquierda (0,0,768,1024), chica derecha (768,0,768,1024).
- `character_creation_strings.csv`: claves ES/EN existentes y ayudas contextuales.
- `OFL_CORMORANT.txt`: licencia de la tipografía usada en la demo (WOFF embebido). En Godot reutilizar Cormorant Garamond del menú UI0.
- Imagen generada mediante ImageGen a partir de las ilustraciones propias V1: se solicitó conservar el mismo estilo pictórico anime, poses, rostros y arquitectura, sustituyendo solamente telas y ropajes violetas por azul marino y manteniendo oro y luz cálida.

## Integración futura
Tras aprobación del autor, crear escenas Control nativas de Godot. Reutilizar UI0 y separar estado de creación de datos canónicos y guardado. No crear perfil definitivo todavía. No modificar P0, UI0 ni UI-DEATH de manera destructiva. No fijar dificultad, clan ni atributos mediante cifras inventadas. Pruebas a 1920×1080 y 1280×720, ratón, teclado, retorno entre etapas, persistencia temporal y respeto del ajuste de movimiento. Ver guía `COPILOT_CREACION_PERSONAJE_V2.md`.
