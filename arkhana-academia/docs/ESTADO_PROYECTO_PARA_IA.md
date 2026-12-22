# Arkhana: estado y traspaso para otra IA

**Instantánea:** 22-12-2026. **Proyecto:** `arkhana-academia/`.
**Referencia de código:** commit `14e5921`, más los cambios locales posteriores
de B01 y B02. Esta instantánea no sustituye al código ni a los informes vivos;
comprueba el estado de Git y los cambios posteriores antes de actuar. Los
resultados de B01 y B02 se detallan en [estado de implementación](IMPLEMENTATION_STATUS.md).

## 1. Qué es y dónde está

**ARKHANA: La Academia** es una aventura gráfica 2D point-and-click para Windows,
ambientada en el universo original del autor. Se trabaja en Godot 4.7 Standard,
GDScript y Popochiu 2.2.1; Popochiu es la única capa de aventura. La escena
principal es [`main_menu.tscn`](../game/gui/main_menu/main_menu.tscn). El
viewport lógico es 1920×1080, la ventana inicial 1280×720 y el renderizador
configurado es `gl_compatibility`.

El proyecto está dentro de un repositorio que contiene otros materiales y
proyectos. No alterar proyectos vecinos ni modificar el addon Popochiu salvo
autorización y necesidad demostrada. En este equipo se dispone de Godot portable
en `arkhana-academia/tools/.local/godot-4.7/`; no es seguro asumir esa ruta en
otro equipo.

**Flujo actual:** menú principal → Nueva partida → Identidad → elección directa
de clan o cuestionario de afinidad → Aspecto modular → Ficha inicial y seis
características B02. Es un flujo incompleto: las selecciones permanecen en memoria;
no hay guardado de ese personaje ni inicio de P0 desde
la creación. P0 conserva
un acceso técnico desde el launcher. La pantalla de muerte existe como escena
de prueba aislada, no como evento de juego conectado.

**Cuidado:** el [README del proyecto](../README.md) aún afirma que Nueva partida
inicia P0 desde el Dormitorio. Esa descripción quedó desfasada: prevalecen el
código actual y los informes posteriores. También hay instrucciones y entradas
históricas que describen el Aspecto modular como experimental o la pantalla V1
como predeterminada; ya no lo son.

## 2. Fuentes de verdad y criterios de trabajo

1. Lee [`AGENTS.md`](../AGENTS.md), el código relevante y el estado de Git antes
   de cambiar nada. Mantén identificadores técnicos en inglés y documentación
   dirigida al autor en español.
2. Para diseño y canon, parte del
   [índice de contexto](ARKHANA_CONTEXT_INDEX.md), el
   [GDD V3](design/ARKHANA_GDD_V3.md), las decisiones enlazadas y
   [canon y límites](ARKHANA_CANON.md). V2 y los prompts antiguos son historia,
   no instrucciones para rehacer el proyecto. El código real y los informes
   actuales describen lo implementado; una especificación no prueba que exista.
3. Usa [estado de implementación](IMPLEMENTATION_STATUS.md) y
   [progreso](PROGRESS.md) para detalle y antecedentes. Son registros con
   secciones históricas: una entrada antigua puede haber sido superada. El
   [`VALIDACION.md` del editor modular](integration/character_appearance_modular_v2/VALIDACION.md)
   documenta pruebas de la entrega HTML **anteriores a su integración**; su
   frase «no integrar» no describe el estado actual.
4. Conserva recursos originales, licencias y diseños aprobados. Consulta
   [manifiesto de recursos](ASSET_MANIFEST.csv),
   [solicitudes de arte](ASSET_REQUESTS.md) y
   [recursos de clan pendientes](CLAN_ASSETS_PENDING.md). No inventes recursos
   finales, rasgos de clanes, reglas, poderes ni efectos de dificultad. Pide
   validación al autor para decisiones de canon o arte no aprobadas.
5. Textos de interfaz editables y traducibles ES/EN; conservar claves y datos.
   No hardcodear narración ni mezclar preferencias con partidas.
6. El autor indicó que se está quedando sin espacio en C: y pidió usar D: cuando
   sea posible. Para diagnósticos y temporales de este equipo, usar una ubicación
   específica en D:, sin trasladar ni borrar datos personales sin permiso. No
   asumir que todas las aplicaciones o rutas del sistema ya se hayan migrado.
7. El autor espera pruebas coherentes con el cambio y poder ejecutar el proyecto
   normalmente en Godot. No declarar resultados no ejecutados ni aceptación
   artística por pasar pruebas automáticas; comunicar errores y límites reales.

## 3. Canon y dirección visual

- La Academia forma jóvenes Arkhanos de 10 a 17 años en siete cursos. El
  primero es Iniciación. El calendario canónico tiene 14 meses y Luna Auguste;
  consulta las fuentes antes de implementar detalles adicionales.
- La [regla cromática vinculante](integration/character_creation_v2/DIRECCION_ARTISTICA_CANON.md)
  reserva los tonos que se perciban morados al Muro de Oscuridad y sus lokis:
  no usarlos en ropa, telas, iris, cabello u otros rasgos ordinarios. No inferir
  reglas o excepciones de ello. La iluminación atmosférica no es automáticamente
  una infracción; ante conflictos con otras fuentes, consultar al autor.
- Identidad, Clan y Aspecto comparten estética azul oscuro, oro y crema, fondo
  oscurecido para legibilidad, tipografía Cormorant y controles coherentes.
  Los textos, botones, mayúsculas y ayudas deben mantener las decisiones visuales
  aprobadas. En creación se retiraron el control y el efecto de luz ambiental;
  esto no elimina la preferencia general de otras pantallas.
- La [biblia visual](canon/visual_clanes/BIBLIA_VISUAL_CLANES_V1.md) y la
  [adenda artística aprobada](integration/clan_field_previews_v1/ADENDA_ARTISTICA_APROBADA.md)
  distinguen referencias de recursos jugables. Conservar restricciones físicas
  y estéticas de cada clan; no convertir imágenes conceptuales o equipos
  ilustrativos en reglas de juego.

## 4. Implementación y cambios realizados

### Base técnica y P0

- Se creó el proyecto separado con Popochiu, dos Rooms —Dormitorio y
  Herbolaria—, navegación, profundidad y oclusión, Aren y Peludo, diálogos,
  objetos, inventario, acertijo y guardado/carga mediante Popochiu. Las
  texturas de props y fondos y los límites de cámara de ambas salas se
  corrigieron para que sean visibles y queden centrados.
- `DailySchedule` coordina jornada provisional, tres visitas, mapa, descanso y
  visita activa; `Globals.on_save()`/`on_load()` lo integran con el guardado
  de Popochiu. `GameLocale` gestiona traducciones ES/EN. No hay un segundo motor
  de aventura ni otro sistema de partidas.
- P0 es una **prueba técnica**, no canon: Aren, «La llave secreta», puzle,
  diálogos, Herbolaria y reglas provisionales de jornada requieren aprobación.
  El calendario P0 **no implementa** el calendario canónico completo. Hay
  recursos SVG provisionales, sin voces ni audio final.

### Menú y pantalla de muerte

- UI0 es el menú principal nativo V2, con fondo, logo, opciones, créditos,
  licencia, idioma y preferencias; textos editables CSV y créditos JSON.
  Se corrigieron la GUI de Popochiu que se superponía, el efecto de cámara
  mediante `CanvasLayer` y el centrado y desplazamiento de paneles.
- UI-DEATH ofrece una escena del Segador con textos ES/EN, entrada,
  ojos, niebla y partículas, y reutiliza selector de ranuras y preferencias del
  menú. Se prueba con F6 en
  [`death_screen_preview.tscn`](../game/gui/death_screen/death_screen_preview.tscn).
  Todavía no está conectada a un evento oficial de muerte.

### Creación de personaje, clan y cuestionario

- Creación V2 nativa con identidad, selección chico/chica, dificultad
  provisional, ayudas contextuales y elección directa o cuestionario. El
  borrador se conserva al navegar hacia atrás; no se asignan efectos de
  dificultad no definidos.
- Selector directo de **14 clanes**, 28 vistas de expedición, variantes
  académicas entregadas para Aldaleon y Portos, y 14 emblemas oficiales. Otros
  cuatro emblemas permanecen reservados y no se añaden al catálogo jugable.
  Las elecciones de presentación no aplican modificadores.
- El cuestionario V1 fue autorizado por el autor como orientación editorial,
  no como regla. Usa banco y textos editables, conserva intento y orden,
  contempla empates y permite confirmar una recomendación o abrir el catálogo.
- El autor aprobó interactivamente la pantalla Aspecto V1 y dos variantes de
  Phalantas. Ese material se conserva como referencia histórica; posteriormente
  decidió sustituir la pantalla V1 por el editor modular, único Aspecto del
  flujo normal. No interpretar la aprobación de V1 como aprobación artística
  final de todas las combinaciones del editor modular.

### Editor modular V2 y últimas correcciones visuales

- Disponible para los 14 clanes mediante configuración y recursos comunes,
  sin duplicar la pantalla: dos modelos, seis peinados, paletas de piel, iris y
  pelo, tres formas de ojos y vistas de cuerpo/retrato. Hay controles de
  selección, aleatorio y restablecimiento; consultar el catálogo activo para
  valores concretos. Los diseños históricos y recursos originales se conservan.
- La previsualización combina cabeza y cuerpo alineados mediante anclajes
  oculares; el shader usa máscaras para teñir y preservar detalles. No confundir
  esta composición con sprites de juego o prendas/accesorios intercambiables
  ya implementados. La animación corporal del personaje sigue pendiente.
- Se revisaron encuadre y retrato, marco redondeado y detalle dorado, contraste,
  botones y legibilidad. Aspecto usa una copia escalable de la fuente para
  evitar letras pixeladas sin cambiar la tipografía de las demás pantallas.
- Se ajustaron tez del cuello, blanco e iris de ojos, bordes y puntas del
  cabello, preservación del rapado y borde de la prenda. La última corrección
  evita teñir como pelo ciertas sombras de mandíbula rodeadas de piel y usa el
  canal azul de las máscaras adicionales de cuello para recortar localmente
  restos claros; rojo complementa la piel y verde corrige puntos del ribete.
  No se modificaron las ilustraciones originales.
- La corrección de mandíbula es una heurística basada en la máscara, no una
  garantía para todas las combinaciones. Antes de modificar máscaras, shader,
  anclajes o escalas, comprobar ambos modelos, tonos claros y oscuros, peinados
  cortos y largos, rapado, iris, camisa, ribete, transparencia y retrato/cuerpo.
  La unión de cabeza y cuello requiere todavía validación artística interactiva.

## 5. Mapa rápido de archivos

| Área | Archivos principales |
|---|---|
| Configuración y entrada | [`project.godot`](../project.godot), [`main_menu.tscn`](../game/gui/main_menu/main_menu.tscn), [`main_menu_launcher.gd`](../game/gui/main_menu/main_menu_launcher.gd) |
| Creación y navegación | [`character_creation.gd`](../game/gui/character_creation/character_creation.gd), [`clan_selector.gd`](../game/gui/character_creation/clan_selector.gd), [`clan_questionnaire.gd`](../game/gui/character_creation/clan_questionnaire.gd), [`clan_questionnaire_engine.gd`](../game/gui/character_creation/clan_questionnaire_engine.gd) |
| Aspecto modular | [`character_appearance_modular_v2.gd`](../game/gui/character_creation/character_appearance_modular_v2.gd), [`modular_preview.gd`](../game/gui/character_creation/modular_preview.gd), [`modular_material.gdshader`](../game/gui/character_creation/modular_material.gdshader), [`catalog.json`](../assets/ui/character_creation/modular_v2/catalog.json) |
| Ficha y características | [`character_sheet.gd`](../game/gui/character_creation/character_sheet.gd), [`character_attributes.gd`](../game/gui/character_creation/character_attributes.gd), [`attribute_generation.gd`](../game/systems/attribute_generation.gd), [B02](integration/B02/ARKHANA_B02.md) |
| Datos y traducciones | [`data/`](../assets/ui/character_creation/data/), CSV editables y JSON de clanes/cuestionario; recursos `.translation` importados por Godot |
| Otros sistemas | [`daily_schedule.gd`](../game/systems/daily_schedule.gd), [`game_locale.gd`](../game/systems/game_locale.gd), [arquitectura](ARCHITECTURE.md) |
| Entregas y referencias | [documentos de integración](integration/), incluida [creación V2](integration/character_creation_v2/COPILOT_CREACION_PERSONAJE_V2.md) y [editor modular V2](integration/character_appearance_modular_v2/COPILOT_EDITOR_MODULAR_V2.md) |
| Pruebas | [guía de pruebas](../tests/README.md), runners independientes en [`tests/`](../tests/) |

El documento original del editor y su HTML son referencias de entrega: no
presuponen que todas sus ideas estén implementadas ni autorizan a sustituir la
implementación Godot actual.

## 6. Cómo ejecutar y probar

Abre `arkhana-academia/project.godot` con Godot 4.7, espera la importación y
pulsa **F5**. En el menú elige **Nueva partida** para probar la creación. Tras
editar recursos, escenas o scripts, detener y ejecutar de nuevo si la recarga
en caliente no aplica los cambios. La creación aún no conduce a una partida.

Desde PowerShell, situado en la raíz `arkhana-academia`, los runners principales:

```powershell
& ".\tools\.local\godot-4.7\Godot_v4.7-stable_win64_console.exe" --headless --path . --script res://tests/character_creation_v2_regression.gd
& ".\tools\.local\godot-4.7\Godot_v4.7-stable_win64_console.exe" --headless --path . --script res://tests/clan_questionnaire_regression.gd
& ".\tools\.local\godot-4.7\Godot_v4.7-stable_win64_console.exe" --headless --path . --script res://tests/character_appearance_modular_v2_regression.gd
& ".\tools\.local\godot-4.7\Godot_v4.7-stable_win64_console.exe" --headless --path . --script res://tests/test_attributes.gd
& ".\tools\.local\godot-4.7\Godot_v4.7-stable_win64_console.exe" --headless --path . --script res://tests/character_attributes_regression.gd
& ".\tools\.local\godot-4.7\Godot_v4.7-stable_win64_console.exe" --rendering-method gl_compatibility --path . --script res://tests/character_appearance_modular_render_regression.gd
& ".\tools\.local\godot-4.7\Godot_v4.7-stable_win64_console.exe" --headless --path . --script res://tests/menu_ui0_regression.gd
& ".\tools\.local\godot-4.7\Godot_v4.7-stable_win64_console.exe" --headless --path . --script res://tests/death_screen_regression.gd
& ".\tools\.local\godot-4.7\Godot_v4.7-stable_win64_console.exe" --headless --path . --script res://tests/p0_regression.gd
```

La prueba modular de píxeles **necesita renderizador gráfico real**; `--headless`
no valida el render. Ejecuta las pruebas pertinentes al cambio y consulta sus
alcances en [tests/README.md](../tests/README.md).

**Resultados registrados previamente:** en la última corrección de capas pasaron
las regresiones de render GPU y configuración de Aspecto, creación y
cuestionario; se revisaron capturas GPU de los dos modelos y seis peinados en
dos tonos de piel. Los informes también registran pruebas anteriores de UI0,
P0 y UI-DEATH. No afirmar que esos resultados se repitieron al generar este
documento ni que cubren todas las combinaciones o una exportación.

Los errores de entradas inválidas del cuestionario pueden ser deliberados; leer
el resultado y código de salida. Persisten avisos/errores de recursos y RID al
cerrar Godot; están documentados y no deben ocultarse ni atribuirse todos a una
causa sin reproducirla.

## 7. Pendiente y límites conocidos

- **Creación:** reglas de Ficha posteriores a las seis características B02, efectos concretos de dificultad, persistencia y enlace a
  partida; no implementar automáticamente sin encargo y requisitos. Validar
  visualmente la unión cabeza/cuello y las combinaciones restantes con el autor;
  revisar ventana, pantalla completa y controles. La vista vertical móvil no
  tiene scroll adaptado.
- **Arte y animación:** aprobación artística final del modular, recursos
  específicos aún pendientes por clan, ropa y accesorios intercambiables,
  sprites y animación corporal. No sustituir restricciones de clan por rasgos
  genéricos inventados ni generar imágenes ficticias como definitivas.
- **UI0, UI-DEATH y P0:** completar aceptación manual con ratón y teclado,
  contraste, foco, encuadre y animaciones a 1280×720, 1920×1080 y pantalla
  completa; estudiar avisos de cierre. No confundir capturas aisladas o tests
  headless con una aceptación interactiva completa.
- **Producto:** faltan voces, música y efectos finales, sustitución y licencia
  de placeholders, preset y validación de exportación Windows, QA y publicación.
  No afirmar que existe una build comercial terminada.
- **Roadmap:** VS0 está auditado parcialmente. No iniciar VS1 automáticamente
  sin cerrar o aceptar explícitamente las comprobaciones VS0 pendientes. Ver
  [hoja de ruta](design/IMPLEMENTATION_ROADMAP.md).

## 8. Historial resumido

| Fecha | Bloque |
|---|---|
| 16–17 diciembre | Base P0, calendario provisional, menú UI0, correcciones de GUI/cámara/ventanas y pantalla de muerte aislada. |
| 18 diciembre | Creación V2, regla cromática, selector de clanes, referencias visuales y variantes académicas. |
| 19 diciembre | Cuestionario de afinidad y 14 emblemas de creación. |
| 20 diciembre | Aspecto V1 aprobado para Phalantas; integración modular posterior y revisiones de tonos, ojos, cabello y cuello. |
| 21 diciembre | Unificación estética de creación, Aspecto modular como única versión, mejora tipográfica y corrección localizada de mandíbula y cuello (`14e5921`). |
| 22 diciembre | Ficha inicial B01 de solo lectura, navegación reversible y aclaración de D026. |

Las fechas agrupan el trabajo y no sustituyen los informes originales ni las
decisiones más recientes. Tras cualquier cambio posterior, actualizar este
documento cuando afecte al traspaso y mantener los registros de progreso y
estado con los resultados realmente ejecutados.
