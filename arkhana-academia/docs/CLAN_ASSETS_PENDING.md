# Recursos pendientes y arquitectura visual de clanes

Estado: 28 conceptos estáticos de expedición aprobados e integrados como vistas
de selección, más cuatro vistas académicas entregadas e integradas para
Aldaleon y Portos y 14 emblemas jugables aprobados e integrados. No son sprites ni capas. La arquitectura modular, las rutas
de producción futura y sus dimensiones siguen siendo propuestas sin aprobación.

## Fuentes y alcance

- [Biblia visual V1](canon/visual_clanes/BIBLIA_VISUAL_CLANES_V1.md):
  decisiones confirmadas, referencias y propuestas diferenciadas.
- [Guía de integración](canon/visual_clanes/LEEME_COPILOT.md) y
  [CSV de referencias](canon/visual_clanes/alumnos_referencias.csv). El CSV
  inventaría 141 cartas, no alumnos confirmados de primer curso: 132 están
  etiquetadas con los 14 clanes del catálogo y nueve con otras etiquetas.
- [Clanes](lore/CLANS.md) recoge los 14 nombres. Sus denominaciones de trabajo
  no coinciden todas con las de la biblia: no resolverlas por inferencia.
- La [adenda aprobada](integration/clan_field_previews_v1/ADENDA_ARTISTICA_APROBADA.md)
  sustituye propuestas visuales anteriores si hay conflicto explícito. El
  [manifiesto](integration/clan_field_previews_v1/clan_field_previews.json)
  contiene versiones, hashes y regiones de las 28 ilustraciones.
- El [paquete de uniformes](integration/academy_uniform_variants_v1/COPILOT_UNIFORMES_ALDALEON_PORTOS.md)
  aporta cuatro imágenes completas para la vista académica; no aporta capas.
- El [paquete de emblemas](integration/clan_emblems_v1/COPILOT_EMBLEMAS_CLANES_V1.md)
  fue aprobado por el autor. Los 14 jugables están en
  `assets/ui/character_creation/emblems/`; Auguste, Chronos, Hire e Infinito
  se conservan únicamente en `docs/integration/clan_emblems_v1/assets/emblems/`
  como reserva. No se infiere que Infinito sea Sentimiento.
- Las 18 láminas de `canon/visual_clanes/referencias/` son consultas, no
  recursos jugables; `.gdignore` impide su importación. Conservar el RAR
  original fuera de los recursos de producción. No convertir las cartas en
  personajes, alumnos o equipo inicial sin aprobación.

## Diagnóstico actual

`game/gui/character_creation/character_creation.gd` carga el atlas académico
`assets/ui/character_creation/alumnos_base_atlas.webp` con dos regiones
de 768×1024, una por chico/chica. El selector directo muestra el catálogo de
14 clanes y los 14 atlas de expedición según el sexo del borrador; distingue
clan consultado y confirmado en memoria. El cuestionario orientativo usa el
mismo selector; Aspecto está configurado y aprobado solo para Phalantas.
El flujo no crea partida, no aplica modificadores y
no hay contrato de apariencia en guardados. El uniforme académico es una
referencia estática, no un avatar personalizable. Aldaleon y Portos usan las
cuatro vistas suministradas según clan y sexo; los demás clanes conservan el
atlas común. Identidad utiliza el clan confirmado al volver desde el selector.
Los emblemas son ornamentales, independientes del sexo y compartidos entre lista,
detalle y afinidades; no se usan en las respuestas del cuestionario.

El candidato experimental modular V2 incorpora dos cuerpos comunes y 12
cabezas con máscaras para probar opciones cosméticas en los 14 clanes. No son
variantes aprobadas finales ni sustituyen los diseños anteriores. Siguen
pendientes las vestimentas de expedición modulares y los recursos de producción
por clan, accesorios, capas posteriores y animación.

## Variantes académicas entregadas

| Clan y sexo | PNG activo |
|---|---|
| Aldaleon chico | `assets/ui/character_creation/academy_uniforms/aldaleon_boy_academy.png` |
| Aldaleon chica | `assets/ui/character_creation/academy_uniforms/aldaleon_girl_academy.png` |
| Portos chico | `assets/ui/character_creation/academy_uniforms/portos_boy_academy.png` |
| Portos chica | `assets/ui/character_creation/academy_uniforms/portos_girl_academy.png` |

Cada imagen es PNG RGBA de 768×1024, estática y transparente. Los cuatro
archivos coinciden con los suministrados y están integrados sin tintes ni
modificar el atlas común o los de expedición. Se revisaron capturas renderizadas
aisladas a 1280×720 y 1920×1080; la aceptación visual interactiva del autor
sigue pendiente. Aún faltan capas, variantes de personalización, retratos
consistentes y sprites animados.

## Vistas aprobadas integradas

Cada archivo activo de la tabla es WebP RGBA de 1536×1024, estático, con
transparencia; los 14 se verificaron contra el SHA-256 del manifiesto. Las
regiones son chico `(0,0,768,1024)` y chica `(768,0,768,1024)`, salvo Irio:
chico `(0,0,752,1024)` y chica `(752,0,784,1024)`. Los 28 diseños son
conceptos aprobados de expedición, con accesorios y efectos fundidos; no son
turnarounds, capas equipables, retratos o sprites animados.

| Clan | Atlas activo integrado |
|---|---|
| Phalantas V2 | `assets/ui/character_creation/field_previews/phalantas_expedicion_atlas.webp` |
| Helena V1 | `assets/ui/character_creation/field_previews/helena_expedicion_atlas.webp` |
| Kali V1 | `assets/ui/character_creation/field_previews/kali_expedicion_atlas.webp` |
| Irio V1 | `assets/ui/character_creation/field_previews/irio_expedicion_atlas.webp` |
| Orfeo V2 | `assets/ui/character_creation/field_previews/orfeo_expedicion_atlas.webp` |
| Alauri V1 | `assets/ui/character_creation/field_previews/alauri_expedicion_atlas.webp` |
| Vessa V1 | `assets/ui/character_creation/field_previews/vessa_expedicion_atlas.webp` |
| Aldaleon V2 | `assets/ui/character_creation/field_previews/aldaleon_expedicion_atlas.webp` |
| Brisea V1 | `assets/ui/character_creation/field_previews/brisea_expedicion_atlas.webp` |
| Portos V1 | `assets/ui/character_creation/field_previews/portos_expedicion_atlas.webp` |
| Dominari V1 | `assets/ui/character_creation/field_previews/dominari_expedicion_atlas.webp` |
| Vendhimia V1 | `assets/ui/character_creation/field_previews/vendhimia_expedicion_atlas.webp` |
| Firan V1 | `assets/ui/character_creation/field_previews/firan_expedicion_atlas.webp` |
| Orestes V1 | `assets/ui/character_creation/field_previews/orestes_expedicion_atlas.webp` |

## Aspecto configurable implementado

`assets/ui/character_creation/data/appearance_catalog.json` relaciona IDs del
catálogo jugable con perfiles aprobados. Hoy solo registra Phalantas. El perfil
productivo `appearance_pilot_manifest.json` define `clan_id`, `status` igual
a `author_approved`, `default_preset_id`, dimensiones y regiones `male` y
`female` del atlas, y una lista de `presets`. Cada preset aprobado declara su
ID, clave de traducción, rasgos, sexos admitidos (`boy`/`girl`) y rutas `res://`
separadas para `academy` y `expedition`. `sex_traits` permite definir rasgos
distintos para cada sexo; si se usa, cada entrada debe incluir los tres IDs
de cabello, ojos y tez. El preset inicial debe admitir ambos sexos.

Para incorporar otro clan se necesita su propio perfil y arte aprobado, sus
claves traducidas ES/EN y una entrada en el catálogo, respetando la biblia y la
adenda artística. La configuración valida clan, aprobación y regiones; los
recursos ausentes deshabilitan el preset y muestran un aviso, sin reutilizar
otro clan. Las ilustraciones son completas, no capas ni máscaras editables:
los rasgos mostrados describen la imagen y no la recolorean. Las opciones de
los otros 13 clanes y los recursos correspondientes siguen pendientes.

## Arquitectura modular futura propuesta, sin activar

Ampliar la separación actual de catálogo, borrador y recursos para soportar
composición modular. Salvo lo descrito arriba, son responsabilidades futuras:

1. **Catálogo:** el selector ya usa el catálogo de presentación V1 y claves de
   localización. El cuestionario integrado usa el mismo catálogo autorizado;
   ni el CSV de cartas ni esta tabla son datos de ejecución. Sin atributos,
   poderes o preguntas inferidos de las ilustraciones.
2. **Borrador de apariencia:** clan elegido, opción chico/chica y referencias
   a rasgos, cabello, accesorios y vestimenta autorizados. Mantenerlo en memoria
   durante la creación; no añadir todavía persistencia, valores predeterminados
   ni lógica de desbloqueo.
3. **Conjunto visual:** recursos por clan y modelo, opciones compatibles,
   anclajes y orden de composición para cuerpo, facciones/cabello, uniforme
   común, expedición y accesorios. Las variantes permitidas y su cardinalidad
   siguen pendientes. Los rasgos no se eligen automáticamente por clan.
4. **Contexto de atuendo:** `academia` usa el uniforme común; `expedicion`
   usa la familia específica del clan. Son conjuntos alternativos, no dos
   prendas dibujadas simultáneamente. El equipo real, de existir, será otra
   capa regida por sistemas aprobados, no un regalo visual.
5. **Presentadores separados:** un futuro componedor de previsualización,
   retrato y sprite consumirá la misma descripción visual aprobada. El orden
   y compatibilidad por vista, expresión y fotograma deberán declararse en
   metadatos de producción; no suponer que una capa frontal sirve para todas
   las direcciones. Si faltan recursos aprobados, no sustituirlos silenciosamente
   por imágenes provisionales ni asignar otro clan.

Antes de conectar esta arquitectura: validar diseño y cantidades de opciones,
identificadores, localización, disponibilidad y errores, orden de capas,
pipeline de animación, reglas de cambio de atuendo y contrato de guardado.
La integración requerirá pruebas de navegación, retorno de borrador, capas,
compatibilidad y ausencia de efectos sobre el selector y las partidas existentes.

## Convención de entrega propuesta

`<clan>` es exactamente uno de los 14 identificadores en minúsculas de la
tabla; `<modelo>` es `chico` o `chica`. Los nombres y rutas son técnicos,
revisables antes de importar; no son claves de traducción ni canon.

| Entregable | Ruta propuesta | Formato, dimensiones y transparencia | Animación / uso |
|---|---|---|---|
| Turnaround por clan y modelo | `assets/characters/clans/<clan>/concept/<modelo>_expedicion_turnaround.png` | PNG RGBA, **2048×2048 propuesto**, transparencia fuera de la figura | Estático; frontal, tres cuartos/perfil y espalda coherentes. Pendiente para producción; no confundir con los 28 conceptos aprobados. |
| Cuerpo, facciones y cabello | `assets/characters/creation/shared/<modelo>/appearance/<opcion>.png` | PNG RGBA por capa, **768×1024 propuesto** para vista de creación; alfa limpio | Estático para creación; anclajes comunes. Cantidad y opciones pendientes; permitir capas particulares por clan si se autorizan. |
| Uniforme académico común | `assets/characters/creation/shared/<modelo>/academic/<variante>.png` | PNG RGBA por capa, **768×1024 propuesto**; transparencia | Estático para creación. Dos ajustes iniciales, chico/chica, del mismo uniforme; variantes y compatibilidad pendientes de aprobación. |
| Expedición por clan y modelo | `assets/characters/clans/<clan>/creation/<modelo>/expedition/<variante>.png` | PNG RGBA por capa, **768×1024 propuesto**; transparencia | Estático para creación. Al menos un conjunto propuesto para cada una de las 28 combinaciones; cortes y partición en capas por aprobar. |
| Accesorios y rasgos por clan/modelo | `assets/characters/clans/<clan>/creation/<modelo>/accessories/<opcion>.png` y `.../traits/<opcion>.png` | PNG RGBA por capa, **768×1024 propuesto**; transparencia | Estático; posición y orden compatibles. Cantidad, obligatoriedad y opciones pendientes; no crear opciones por defecto. |
| Retratos de diálogo | `assets/characters/clans/<clan>/portraits/<modelo>/<contexto>/<expresion>.png` | PNG RGBA, **512×512 por expresión propuesto**; transparencia | Expresiones y número por aprobar; coherencia con modelo, rasgos y atuendo seleccionados. Se podrán compartir capas compatibles. |
| Sprite de juego | `assets/characters/clans/<clan>/sprites/<modelo>/<contexto>/<capa>_<accion>.png` | PNG RGBA en hoja; **celda, atlas y pivote pendientes de prueba de escala**; transparencia | Proponer reposo, caminar, hablar e interactuar; número de vistas, cuadros, FPS, orden, composición y estados se aprobarán antes de producir. Metadatos de cada hoja obligatorios. |
| Efectos y equipo, si se autorizan | `assets/characters/clans/<clan>/equipment/` y `assets/vfx/clans/<clan>/` | PNG RGBA transparente; dimensiones y formato de secuencia pendientes | No integrarlos ni animarlos sin reglas y efectos aprobados; no incluir equipo dentro de la base personalizable. |

`<contexto>` será `academia` o `expedicion`; `<opcion>`, `<variante>`,
`<capa>`, `<accion>` y `<expresion>` se acordarán con producción. Las rutas
de carpetas y las cantidades no implican que haya que generar todas las
combinaciones como imágenes completas: compartir capas compatibles cuando el
pipeline lo permita, manteniendo las particularidades del clan.

Los 768×1024 propuestos aprovechan la celda del atlas actual, **no certifican
su reutilización por capas**. Los 2048×2048 y 512×512 toman como referencia
solicitudes existentes para Aren, no son medidas canónicas. Antes de encargar
sprites definitivos hay que probar escala, encuadre, pies y recortes con los
fondos reales. Fuentes editables en capas, paleta, derechos, procedencia,
nombre de cada capa y estado de aprobación deben acompañar cada entrega.

Para todas las capas: mismo lienzo y origen por vista, tamaños sin recortes,
alfa sin halos, anclajes de cabeza/cuerpo/manos y pies documentados, orden
delante/detrás explícito y ausencia de texto incrustado. En animación, capas
sincronizadas por acción, dirección y fotograma; pies/pivote estables y sin
espejar asimetrías sin autorización. Adaptar el nivel de movimiento a las
preferencias accesibles. Textos e información de UI seguirán editables y
traducibles fuera del arte.

## Lotes de expedición por clan

Para **cada fila** están aprobados los dos conceptos chico/chica; faltan
turnarounds, conjuntos modulares y accesorios/rasgos que el autor autorice.
Ambas opciones usan el uniforme académico común en academia.
Cada fila utiliza las rutas con el identificador de la primera columna y el
contrato de formatos y tamaños de la tabla anterior.

| ID / clan | Dirección confirmada y referencia para la entrega |
|---|---|
| `phalantas` / Phalantas | Blanco y rojo; [lámina](canon/visual_clanes/referencias/Phalantas.jpg). |
| `helena` / Helena | Azul y gris; [lámina](canon/visual_clanes/referencias/Helena.jpg). |
| `kali` / Kali | Blanco y naranja; vendas en puños y cuerpo y atuendo marcial, requisitos directos del autor; [lámina](canon/visual_clanes/referencias/Kali.jpg). |
| `irio` / Irio | Dorado; [lámina](canon/visual_clanes/referencias/Irio.jpg). |
| `orfeo` / Orfeo | Tonos oscuros; [lámina](canon/visual_clanes/referencias/Orfeo.jpg); concepto V2 aprobado con cadenas, sin arco ni espada. |
| `alauri` / Alauri | Colores vivos y luminosos sin morado; [lámina](canon/visual_clanes/referencias/Alauri.jpg). |
| `vessa` / Vessa | Negro; [lámina](canon/visual_clanes/referencias/Vessa.jpg). |
| `aldaleon` / Aldaleon | Carmesí; [lámina](canon/visual_clanes/referencias/Aldaleon.jpg). |
| `brisea` / Brisea | Azul claro; [lámina](canon/visual_clanes/referencias/Brisea.jpg). |
| `portos` / Portos | Marrón y gris; [lámina](canon/visual_clanes/referencias/Portos.jpg); tez igual o ligeramente más oscura que Aldaleon. |
| `dominari` / Dominari | Azul oscuro; [lámina](canon/visual_clanes/referencias/Dominari.jpg). |
| `vendhimia` / Vendhimia | Verde y marrón; [lámina](canon/visual_clanes/referencias/Vendhimia.jpg). |
| `firan` / Firan | Marrón y verde; [lámina](canon/visual_clanes/referencias/Firan.jpg). Rasgos anatómicos seleccionables pendientes de autorización. |
| `orestes` / Orestes | Negro y plata; sombrero característico y guantelete de brazo, requisitos directos del autor; [lámina](canon/visual_clanes/referencias/Orestes.jpg). El ejemplo aprobado lo lleva en el izquierdo; lateralidad universal y entrega pendientes. |

Los cortes, motivos, accesorios y armas sugeridos en la biblia son **propuestas
artísticas**, no condiciones de selección ni objetos iniciales. Hire, Auguste,
Chronos e Irfeo no se añaden al selector. Mantener prohibido el morado en ropa,
cabello, ojos y rasgos ordinarios; las posibles excepciones de efectos están
pendientes de decisión. No inferir corrupción a partir de las cartas originales.

## Pendiente antes de producción

1. Los 28 conceptos ya están aprobados; quedan pendientes turnarounds,
   consistencia entre vistas y especificaciones finales de producción.
2. Confirmar variantes de uniforme común y qué rasgos o accesorios
   son seleccionables, obligatorios o equipo real; resolver Firan y Orestes.
3. Confirmar formato de trabajo, escala, anclajes, vistas, animaciones, número
   de variantes y compatibilidad de capas con retrato y juego.
4. Recibir y aprobar cada lote modular antes de integrarlo o introducir
   guardados. Verificar legibilidad a
   1280×720 y 1920×1080, siluetas y paleta manualmente, sin declarar aceptado
   el arte solo por pruebas automáticas.
