# ARKHANA: La Academia — GDD V3

Estado: especificación funcional inicial. Los contratos técnicos son propuestas reversibles; no equivalen a reglas canónicas.

## Decisiones vinculantes
- D012: Primer curso completo; posteriores cursos vendidos por separado; formato comercial pendiente.
- D028: Orden oficial y meteorología fija; sin aleatoriedad.
- D062: Siete años de preparación contra el Muro; vivencias libres; enfrentamiento final tras formación.
- D063: Importación opcional del perfil y mundo entre cursos; inicio independiente posible.
- D094: Clanes, decisiones, Peludo, relaciones, eventos y PNJ dinámicos; canon fijo.
- D100: Vertical slice completo antes de producir todo el curso.

## Visión
Aventura gráfica 2D point-and-click y RPG táctico, estética anime y fondos pictóricos de fantasía oscura, interfaz azul marino/dorada y pergamino. Academia como núcleo social, académico y exploratorio. La formación de siete años prepara el enfrentamiento contra el Muro; no hay una trama anual obligatoria. Producto inicial comercial: Año I completo; primera entrega interna: vertical slice, no curso entero. Referencia estética Monkey Island 3, no copiar propiedad intelectual.

## Adenda cromática vinculante

La dirección artística prohibe el morado en ropajes, telas, ojos y rasgos
ordinarios ajenos al Muro de Oscuridad y sus lokis. La restricción comprende
violeta, lila, malva y púrpura. El azul marino con oro es una propuesta
provisional para uniformes sin clan, no una identidad oficial de clan.
Aplicación y reservas: [regla cromática](../integration/character_creation_v2/DIRECCION_ARTISTICA_CANON.md).

## Adenda artística de clanes

Uniforme académico común en clases y vestimenta de clan en expediciones. Las
decisiones visuales aprobadas del autor y sus límites figuran en la
[adenda artística](../integration/clan_field_previews_v1/ADENDA_ARTISTICA_APROBADA.md):
complementan la biblia y sustituyen propuestas artísticas anteriores cuando
haya conflicto explícito; no alteran reglas ni decisiones D001–D100.

## Bucle
Consultar calendario y diario → elegir hasta tres destinos → explorar, estudiar, investigar, colaborar o entrenar → resolver acciones/puzles/combates según reglas → persistir consecuencias → descansar. Expediciones congelan calendario académico. Exámenes opcionales y consecuencias contextuales. 210 días ordinarios (14×15) y un día Auguste. Orientación no vinculante 35/15/50 de visitas ordinarias entre clases, estudio y aventuras/social.
## Sistemas
- Creación: 14 clanes, cuestionario opcional, chico/chica, características oficiales, un poder inicial y máximo tres en año I.
- RPG: PX oficiales y nivel indicativo; combate C/T/A/M/I; corrupción, muerte y recuperación conforme a decisiones y canon.
- Mundo: 25 zonas principales, salas conectadas, secretos y expediciones. Sin tiendas internas, trueque y economía secundaria.
- Sociedad: 70+ alumnos de identidad escrita; relaciones, rutinas y destinos dinámicos; simulación híbrida y persistente; Peludos y Pomos respetan su lore.
- Interfaz: verbos clásicos y contexto, diario completo, pistas diegéticas, guardado híbrido, opciones de dados, dificultad y localización.
- Producción: música adaptativa, doblaje multilingüe progresivo, cinemáticas híbridas, logros Steam y colecciones.
## Arquitectura
Conservar Godot 4.7 / Popochiu 2.2.1 reportados, comprobar versiones reales. Rooms, Characters, Props, Hotspots, inventario, GUI y save/load nativos. GDScript para lógica de dominio modular desacoplada de render y persistencia. No motor paralelo. IDs estables, catálogos validados, eventos de dominio; simulación discreta por franja, no todos los PNJ en escena. Datos de prueba separados del canon. El addon no se modifica sin autorización.
## Estado de partida
Informes P0 del 16/12/2026: dos Rooms, calendario DailySchedule, mapa M, nueve verbos, es/en, guardado Popochiu, regresión headless PASS. Pendientes: visual, exportación, avisos RID/recursos, arte/voces. No inspección del workspace real en esta entrega. Consultar informes históricos y validar localmente.
## Documentos normativos
[Registro 100 decisiones](DESIGN_DECISIONS_001_100.md) · [Canon](CANON_DECISIONS.md) · [Vertical slice](VERTICAL_SLICE.md) · [Roadmap](IMPLEMENTATION_ROADMAP.md) · [Índice de Copilot](../ARKHANA_CONTEXT_INDEX.md). Este GDD prevalece sobre V2 en alcance y decisiones; preservar prácticas técnicas no contradictorias.
