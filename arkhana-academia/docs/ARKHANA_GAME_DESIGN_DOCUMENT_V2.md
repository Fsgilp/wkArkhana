# ARKHANA: La Academia — Game Design Document v2

**Fecha:** 16/12/2026  
**Estado:** diseño funcional y plan de implementación incremental; canon pendiente de consolidación documental.  
**Destino:** GitHub Copilot Chat / Agent en VS Code.  
**Proyecto existente:** `D:\WORKSPACES\wkArkhana\arkhana-academia`  
**Autoridad creativa:** autor de Arkhana / Mundo Kizo RPG.  
**Plataforma inicial:** Windows x64, offline, ratón y teclado.  
**Motor:** Godot + Popochiu + GDScript; conservar Godot 4.7 portable y Popochiu 2.2.1 según el informe de instalación, verificándolos localmente antes de actuar.

---

## 0. Orden ejecutiva para Copilot

Actúa como arquitecto senior y desarrollador de videojuegos, especializado en Godot, Popochiu, aventuras gráficas, RPG por turnos, diseño narrativo y simulación académica. Este documento actualiza la visión del producto definida en `ARKHANA_COPILOT_MASTER_PROMPT.md`: no sustituye sus precauciones de seguridad, instalación, licencias, dirección artística ni prácticas de calidad. En caso de conflicto de alcance funcional, prevalece este GDD v2; el canon oficial aprobado por el autor prevalece sobre ambos.

No crees otro proyecto, no reinstales herramientas ya funcionales y no modifiques el proyecto Java ni otros directorios del workspace. No sobrescribas arte original, partidas ni documentación. No modifiques el addon oficial de Popochiu salvo necesidad demostrada y autorización. No publiques, hagas push, instales programas adicionales ni envíes contenido privado fuera del equipo sin autorización. No inventes pruebas superadas.

**Primera ejecución de este documento:** audita el estado real, preserva la demo existente, formaliza la documentación y desarrolla únicamente el primer incremento P0: calendario y tres visitas diarias, mapa de navegación, guardado y pruebas, usando las dos habitaciones existentes. Deja los módulos siguientes diseñados y registrados, sin fingir que están implementados. Trabaja por hitos verificables. No te limites a recomendar código: implementa y prueba las tareas autorizadas dentro del proyecto.

### 0.1. Clasificación obligatoria de requisitos

- **CONFIRMADO-AUTOR:** requisito expresado directamente por el autor para el videojuego; implementar.
- **CANON:** dato procedente de documentación oficial de Arkhana, con versión y referencia verificables.
- **PROPUESTA:** decisión de adaptación digital o contenido narrativo no aprobado; documentar y, si hace falta, prototipar bajo configuración explícita, sin convertirlo en canon.
- **PENDIENTE:** información insuficiente; no sustituir por suposiciones silenciosas.
- **TÉCNICO:** decisión de arquitectura reversible, justificada y registrada.

El autor debe aprobar cualquier alteración del universo, las reglas de mesa o la ficción. No bloquear toda la implementación por una duda de canon: usar contratos, datos de prueba marcados y mecanismos desactivables; no presentar esos datos como definitivos.

## 1. Estado inicial y control de regresiones

Según el último informe de Copilot:

- Godot portable y Popochiu están instalados; el proyecto se importa y arranca con código 0.
- Existen dos habitaciones, Dormitorio y Herbolaria, Aren provisional, hotspots, llave, pista, puzle de runas, puerta, planta y salida.
- Se corrigió `walk_to_point`: Popochiu interpreta coordenadas locales, mientras algunas escenas tenían valores globales. Se ajustaron puntos de aproximación y hotspots de ambas salas.
- Una prueba headless recorrió la llave, pista, reinicio y solución de runas, puerta, planta y salida; Aren alcanzó los puntos dentro de las zonas transitables. El runner temporal y su autoload fueron retirados.
- La aceptación visual mediante ratón sigue pendiente. Hay avisos de recursos al cerrar Godot; causa e impacto no determinados.

Lo anterior es un informe aportado por el autor, no una verificación independiente del contenido del workspace. Al comenzar, inspecciona el árbol, `project.godot`, escenas, scripts, configuración, README, `IMPLEMENTATION_STATUS.md`, `ASSET_REQUESTS.md` y documentación existente. Localiza los archivos reales antes de referenciarlos; evita duplicar documentación si ya existe en otra ruta. Registra versión del motor, addon, configuración y comandos reproducibles. Conserva una forma de ejecutar la demo original y recupera su flujo como prueba de regresión permanente (runner de test separado, nunca un autoload de producción). Investiga avisos de cierre con logs y reproducciones mínimas; no los silencies ni les atribuyas una causa sin evidencia. Si no puedes interactuar con el editor, deja una lista de aceptación manual y distingue pruebas headless de pruebas visuales.

## 2. Visión del producto

**Título de trabajo:** ARKHANA: La Academia — Cada decisión forja tu destino.

Aventura gráfica 2D en tercera persona, point-and-click, con simulación académica, gestión limitada del tiempo, evolución RPG, misterios, puzles y combate táctico cuando la historia lo requiera. El jugador no solo resuelve una historia: construye su trayectoria dentro de la Academia, aprende, prepara exámenes, descubre secretos y asume consecuencias.

### 2.1. Requisitos funcionales confirmados por el autor

| ID | Requisito | Prioridad |
|---|---|---|
| RF-01 | Aventura gráfica explorable, con personajes, escenarios, objetos y acciones | P0 |
| RF-02 | Solo tres visitas a lugares de la Academia durante el día; paso del tiempo | P0 |
| RF-03 | Periodos de exámenes con oportunidad de prepararse | P1 |
| RF-04 | Subida de nivel y aprendizaje propios de un RPG | P1 |
| RF-05 | Combate por turnos cuando sea necesario | P2 |
| RF-06 | Posibilidad real de morir en la aventura | P2 |
| RF-07 | Puzles y acertijos | P0 |
| RF-08 | Máxima fidelidad al mundo y reglas oficiales de Arkhana | Transversal |

Referencias de experiencia, no de contenido a copiar: *Monkey Island 3* (aventura gráfica), *Persona 5* (calendario y decisiones), RPG tácticos (turnos y progresión). Conservar estética aprobada: personajes anime 2D, fondos pictóricos de fantasía, interfaz morada/dorada y pergamino, luces cálidas y atmósfera mágica. No copiar personajes, fondos, interfaz exacta, música ni marcas de terceros.

### 2.2. Alcance

Primera versión comercial: un segmento coherente de primer curso. Los siete cursos constituyen horizonte de la saga, no obligación de la demo. Evitar mundo abierto, multijugador, servicios online, simulación de cada día de siete años, voces completas y contenido procedimental no controlado hasta validar el núcleo jugable.

## 3. Canon, fuentes y gobierno del conocimiento

El autor define la realidad de Kizo. El videojuego es una adaptación de su juego de rol, no una reescritura. Trabaja con una jerarquía de fuentes: documentación oficial vigente y correcciones explícitas del autor > decisiones de adaptación aprobadas > este GDD > prototipos. No utilices estadísticas inventadas de demos HTML como reglamento.

Datos disponibles en la conversación de diseño, sujetos a contraste con la documentación oficial del repositorio:

- La Academia forma alumnos desde los 10 hasta los 17 años durante siete cursos. Primer año: Iniciación, a los 10 años.
- Calendario de 14 meses y Luna Auguste. No asumir duración de los meses, semana terrestre ni equivalencia con calendario gregoriano.
- Meses 1–5, Despertar: Lectura de Manuscritos I (Varialt), Signos de Ejecución I (Brisea), Herbolaria I (Junco), Tutoría Ética Arkhana (Varialt).
- Meses 6–10, Práctica y Pruebas: Pócimas I (Junco), Defensa y Adiestramiento I (Tauro), Objetos Mágicos I (Brisea), Runas I (Varialt).
- Meses 11–14, Dominio Básico: Leyes Mágicas I (Varialt), Adaptación en Equipo (Brisea y Tauro), Cultura y Clan I (Varialt), Preparación para el Torneo (Senado).
- Luna Auguste: Encierro Arkhano (ningún alumno sale), Rito del Manto del Primer Recuerdo y Visión Guiada (fragmento de futuro, miedo oculto y eco distante del Muro).
- Varialt Phalantas, Brisea, Junco y Tauro deben conservar sus funciones y personalidad oficiales; diálogos concretos, localizaciones y apariencia requieren fuente o aprobación.
- Aren es nombre provisional del protagonista, no canon confirmado. Raza, clan, atributos iniciales, trasfondo y posibilidades de personalización pendientes.
- Peludo: respetar `peludoCerveza.jpg` y la referencia anime aprobada; silueta compacta, cuerpo redondo peludo, gran ojo frontal y patitas pequeñas. No deducir poderes, lenguaje, procedencia ni accesorios obligatorios de una ilustración. Su comportamiento definitivo debe validarse.

### 3.1. Documentación persistente

Crear o actualizar dentro de `docs/` (reutilizar documentación equivalente existente):

| Archivo | Responsabilidad |
|---|---|
| `ARKHANA_CANON.md` | Fuentes, versión y hechos aprobados |
| `ACADEMY.md` | Cursos, calendario, asignaturas, profesores y evaluación |
| `WORLD_MAP.md` | Localizaciones, conexiones y restricciones |
| `CHARACTERS.md` / `CREATURES.md` / `CLANS.md` | Fichas y procedencia de datos |
| `RULES.md` / `ARKHANICS.md` | Reglas de mesa, fórmulas, excepciones y referencias |
| `DIGITAL_ADAPTATION.md` | Diferencias RPG digital vs. mesa; justificación y aprobación |
| `CANON_DECISIONS.md` | Preguntas y decisiones del autor (ID, fecha, fuente, estado, impacto) |
| `STORY.md` | Guion, capítulos y ramas |
| `ART_STYLE.md` / `ASSET_REQUESTS.md` / `ASSET_CATALOG.md` | Dirección artística, solicitudes e inventario de recursos |
| `ARCHITECTURE.md` | Contratos de sistemas, dependencias y decisiones técnicas |
| `TEST_PLAN.md` / `IMPLEMENTATION_STATUS.md` | Pruebas, evidencias, riesgos y siguientes pasos |

Actualizar `AGENTS.md` y `.github/copilot-instructions.md` para que Copilot consulte estos documentos antes de modificar contenido o reglas. No duplicar fórmulas en varios lugares. Cada dato oficial debe apuntar a documento y sección/versionado. Mantener una matriz requisito → implementación → prueba → evidencia.

## 4. Bucle principal y gestión del tiempo (P0)

### 4.1. Contrato de jornada

**Confirmado:** máximo tres visitas por día y avance del tiempo. **Propuesta operativa inicial:** mañana, mediodía, tarde; noche como cierre y descanso. Dormitorio de inicio/cierre gratuito; una visita deliberada al dormitorio durante el día cuenta si así se configura. No permitir usar el acceso gratuito para encadenar actividades, estudiar indefinidamente o duplicar recompensas.

1. Comenzar el día: mostrar curso, fecha, franja, agenda, exámenes próximos y avisos.
2. Abrir mapa y seleccionar destino accesible.
3. Confirmar visita si queda presupuesto. Entrar en la habitación.
4. Explorar, caminar, conversar, usar objetos, resolver puzles y realizar actividad principal; los clics y desplazamientos internos no consumen otra visita.
5. Al finalizar o abandonar la visita, pasar a la siguiente franja. Tras tres visitas no se permite iniciar una cuarta.
6. Regresar al dormitorio y descansar; avanzar fecha, restablecer presupuesto y resolver eventos diarios.

Implementación propuesta: reservar/consumir el cupo de forma atómica al iniciar correctamente una visita, y cambiar la franja visible al finalizarla. No cobrar al seleccionar un destino inválido, cancelar, fallar una transición o cargar una partida. Nunca incrementar dos veces por señales duplicadas. Definir explícitamente cuándo empieza/termina una visita y qué ocurre si la habitación cambia internamente durante una misión. Registrar `visit_id` estable, destino, franja, estado y efectos ya aplicados.

### 4.2. Casos especiales

- Repetir una localización: por defecto provisional, se permite pero consume otra visita. No se permiten más de tres entradas voluntarias aunque sean al mismo lugar. Si el autor quiere tres destinos distintos, cambiar política y pruebas.
- Descansar antes de gastar tres visitas: pendiente; propuesta configurable que permite terminar el día perdiendo el cupo restante tras confirmación.
- Clases y exámenes obligatorios: propuesta que consumen una visita y aparecen en agenda antes de comprometerla. Evitar que el jugador pierda una cita obligatoria sin aviso; política de ausencias pendiente.
- Escenas narrativas, pasadizos y transición a combate dentro de una visita: comparten su identificador, no consumen cupo extra salvo regla de evento explícita y anunciada.
- Combate, diálogo, puzle o guardado en mitad de una transición: impedir cambios incoherentes; restaurar estado seguro si falla.
- Tiempo por calendario, no por reloj real. El jugador puede detenerse a leer sin penalización. No simular mes completo hasta conocer días por mes y reglas de Luna Auguste.
- Eventos obligatorios y cierres como Encierro Arkhano deben aplicar restricciones de acceso con motivo visible, nunca teletransportar al alumno sin explicación.

### 4.3. Estado e interfaz

`CalendarState`: año académico, mes, día, día especial, franja, versión de calendario. `DailyActivityState`: máximo de visitas (3), consumidas, visita activa, historial, cierre de jornada. Usar estados explícitos como `DAY_START`, `MAP`, `VISIT_ACTIVE`, `TRANSITION`, `NIGHT`, `DAY_END`, `COMBAT`, `GAME_OVER` (o equivalentes no duplicados en el motor). La interfaz muestra fecha, tres indicadores, nombre del lugar y objetivo. Desactivar destinos cerrados con explicación, no solo color. Mostrar confirmación antes de cerrar día o gastar actividad crítica.

### 4.4. Criterios de aceptación P0

- Tres visitas válidas, ninguna cuarta; un día nuevo restablece exactamente tres.
- Clics, inventario, diálogo y puzles no consumen actividades adicionales.
- Repetir lugar respeta política; destino bloqueado y transición fallida no cobran.
- Cargar dentro de visita conserva cupo, posición y estado; no repite recompensa.
- Descanso temprano, evento obligatorio y transición interna respetan configuración y no abren atajos.
- Demo de llave/runas/planta continúa siendo resoluble sin bucles ni teletransportes indebidos.
- Prueba manual con ratón, resolución 1920×1080 y ventana reducida; mapa accesible sin depender solo del color.

## 5. Academia, estudio y exámenes (P1)

Cada asignatura se modela como contenido data-driven: ID, curso, periodo, profesor, requisitos, conocimientos, actividades, evaluaciones, fuentes y estado de canon. El alumno puede asistir, estudiar, practicar y solicitar ayuda. El progreso de conocimientos debe diferenciarse de las calificaciones y de la experiencia general.

### 5.1. Evaluaciones

Los periodos de enseñanza se conocen; **las fechas exactas de exámenes, baremos, recuperaciones, criterios de promoción y consecuencias de suspender están pendientes**. Prototipo: un examen de Manuscritos o Herbolaria en una semana de prueba, claramente marcado como propuesta. No asumir que final de mes 5/10/14 sea oficialmente fecha de examen; puede servir como configuración experimental. Mostrar cuenta atrás y preparación antes de una evaluación. Combinar preguntas, puzles aplicados, demostraciones y tiradas solo cuando exista regla aprobada.

Expediente: asistencia, nivel de preparación por materia, evaluaciones realizadas, calificaciones, observaciones y recuperaciones. Evitar progreso ilimitado por repetir diálogo o abrir/cerrar un objeto. Cada actividad de estudio debe tener coste temporal o límite de recompensa. Suspender debe tener consecuencias coherentes y comprensibles, sin bloqueo permanente accidental del juego.

Aceptación: el examen aparece en agenda; estudiar antes produce un efecto definido y probado; se registra resultado una sola vez; guardar/cargar no lo duplica; fechas y criterios son editables sin cambiar lógica del motor.

## 6. RPG: experiencia, niveles, aprendizaje (P1)

**Confirmado:** subida de nivel y aprendizaje. El sistema exacto de PX, umbrales, puntos de avance y progresión digital no está aprobado. No identificar automáticamente nivel con curso académico, ni confundir una nota con habilidad o atributo.

Separar:

- `CharacterState`: identidad, clan/raza cuando proceda, atributos, habilidades, Vida, Resistencia, PC, TR, equipamiento, estados y Arkhánicos conocidos, según fuentes oficiales.
- `ProgressionState`: PX, nivel digital (si se aprueba), registro de recompensas, avances disponibles y desbloqueos.
- `AcademyProgress`: curso, materias, preparación, calificaciones y permisos.

Propuesta: otorgar PX por misiones, descubrimientos, puzles, exámenes, entrenamiento y combates según tablas configurables. Recompensas únicas por objetivo y repetibles solo donde el diseño lo permita. Aprender poderes requiere prerrequisitos, enseñanza y condiciones del reglamento; no desbloquear por subir nivel sin autorización. Una interfaz de ficha informa qué mejora, por qué y qué coste tiene.

No usar Vida/Resistencia/PC de los prototipos como valores oficiales. Los PC, reglas de avance, características y fórmulas deben obtenerse de la versión vigente del reglamento. Registrar diferencias digitales aprobadas; datos de balance provisionales separados de datos de canon.

Aceptación: PX y aprendizaje persisten; recompensa idempotente; límites y requisitos correctos; no progreso negativo ni duplicado; nivel no altera automáticamente curso; tests de umbrales y datos inválidos.

## 7. Motor de reglas y combate táctico (P2)

Popochiu orquesta la aventura; el módulo de reglas resuelve mecánicas independientemente de las escenas. No crear un segundo motor de point-and-click. El combate será una modalidad específica, activada solo por eventos narrativos o entrenamiento, con retorno seguro a la habitación de origen y efectos persistentes.

### 7.1. Contrato de reglas

Recopilar reglamento vigente de Arkhana, fichas, tablas y aclaraciones del autor antes de implementar fórmulas de producción. Como referencias a confirmar: iniciativa 2D6 + decenas de PRE, ataque/defensa 1D20 + modificadores de característica/habilidad correspondientes, pifia natural de 1, IMIAI, PC 0–100, TR y Arkhánicos. No completar fórmulas de daño, críticos, desempates, curación o costes mediante convenciones de otros RPG.

Reglas conocidas de documentación de Arkhánicos que deberán contrastarse con el archivo oficial `ARKHANA_ARKHANICOS_REGLAS_CONFIRMADAS.md` (07/11/2026 o versión posterior):

- REA C = Concentración; T = Turno; A = Ataque; M = Movimiento; I = Instantáneo. IMIAI equivale a T. No deducir intercambios adicionales.
- Lanzar con REA C ocupa turno completo; mantenimiento sin Pasivo también, conforme a excepciones oficiales.
- Esquivar consume M disponible; Parar no consume acción y se rige por combate. Reacciones de defensa arkhana pueden consumir M o I según REA y reglas aplicables.
- Defensa ante Arkhánico físico: esquivar/parar con dificultad base 10 + Efecto + modificadores. Ante mental: TR correspondiente, por defecto TR de Arkhana si no se especifica otra; superar evita efectos salvo excepción explícita.
- Verificar prioridades, empates, críticos, restricciones de alcance, Pasivo/Extendido, armadura, daños y consecuencias de fallo en las fuentes antes de codificarlos.

### 7.2. Flujo de combate

1. Inicializar encuentro, participantes, terreno, objetivos y modalidad (entrenamiento/real).
2. Resolver iniciativa oficial y mostrar orden.
3. Gestión de acciones IMIAI; seleccionar movimiento, ataque, poder o acción permitida.
4. Resolver tirada, ofrecer reacción cuando corresponda, resolver defensa/TR, calcular efecto y registrar resultado.
5. Aplicar estados, consumo, daño y consecuencias; comprobar final de combate.
6. IA enemiga usa las mismas reglas y restricciones; no altera dados en secreto ni gana acciones gratis.
7. Victoria, retirada, derrota no mortal o muerte según reglas y contexto; devolver control a aventura o mostrar final correspondiente.

Propuesta técnica: motor puro con fuente de azar inyectable (semilla y secuencia fija para tests), comandos validados, resultados estructurados y eventos. La UI representa la resolución; nunca calcula daño por su cuenta. No imponer cuadrícula, distancias, número de casillas, límites de turno o reglas de huida sin validación; prototipo de posicionamiento marcado como adaptación. No programar combate masivo antes del primer encuentro simple y reproducible.

Aceptación: iniciativa y ataques coinciden con ejemplos oficiales; acciones inválidas no consumen recursos indebidamente; pifias, críticos, empate, reacciones, estados, fin de turno y límites probados; IA legal; registro visible de dado y modificadores; reentrada a habitación conserva estado. Si faltan reglas oficiales, preparar interfaz y test fixture etiquetado, no declarar motor fiel completado.

## 8. Muerte y consecuencias (P2)

**Confirmado:** la muerte es posible en la aventura. Pendientes: condición exacta de muerte (Vida, estados o tiradas según reglamento), curación, recuperación, excepciones académicas y política de guardado.

Propuesta: modo estándar permite cargar una partida anterior; modo narrativo usa checkpoint; modo de muerte permanente queda opcional y no se incluye en primera demo hasta aprobación. No borrar archivos de guardado para simular permadeath. Usar estado de campaña terminado y confirmación de modalidad si se incorpora más adelante.

Encuentros de práctica pueden ser no mortales si el canon lo permite; aventuras peligrosas deben tener riesgo real, comunicado con coherencia. No convertir suspender un examen en muerte por defecto. Estados de heridas, derrota o muerte separados. En `GAME_OVER` detener IA, calendario, recompensas e interacción, conservar causa y ofrecer opciones compatibles con modalidad. Evitar bucle de carga de autosave posterior a la muerte: conservar último guardado válido anterior.

Aceptación: muerte en escenario peligroso reproducible bajo regla aprobada; acciones bloqueadas después; cargar partida anterior restaura correctamente; derrota no mortal no activa muerte si el encuentro lo prohíbe; no corrupción ni eliminación automática de guardados.

## 9. Puzles, acertijos, inventario y acciones (P0/P1)

Tipos: inventario (usar/combinar/entregar), runas y sellos, herbolaria/pócimas, investigación, diálogos, acertijos académicos y mecanismos ambientales. No convertir cada puzle en tirada aleatoria: debe haber lógica, pistas y comprensión. Si una tirada o poder es alternativa, validar prerrequisitos y asegurar que no bloquea la historia por azar salvo consecuencia diseñada y aprobada.

Acciones de aventura: mirar/examinar, hablar, coger, usar, combinar y entregar; movimiento point-and-click. Estudiar, descansar, abrir ficha o usar Arkhana son acciones contextuales, no necesariamente verbos permanentes. Priorizar UI comprensible sobre cantidad de botones. Conservar interacción Popochiu nativa cuando exista.

Cada puzle tendrá ID, contexto, lugar, objetos/pistas, solución, alternativas, estados inicial/intermedio/resuelto, requisitos, feedback, coste temporal si procede, recompensas únicas, posibilidad de reinicio, rutas de recuperación, referencias de canon y pruebas. Pistas opcionales escalonadas; evitar depender de buscar píxeles invisibles o destruir objeto imprescindible sin alternativa. Separar pistas aprendidas de objetos físicos. No insertar información canónica falsa para resolver puzles.

Ejemplo provisional ya existente: llave del Peludo → pista → runas → puerta → Herbolaria → planta → salida. Conservar como regresión; revisar narrativa, símbolos, planta, permisos y solución antes de hacerla definitiva. No afirmar que las runas del prototipo sean signos oficiales.

Aceptación: probar orden alternativo, combinación incorrecta, reinicio, solución correcta, repetir solución, inventario lleno si se aplica, guardado intermedio y retorno; ningún bloqueo accidental, recompensa duplicada ni pérdida de ítem crítico.

## 10. Escenarios, personajes, relaciones y arte

### 10.1. Fichas de localización

Crear un registro por habitación con ID estable, nombre, fuente de canon, disponibilidad por fecha/curso/franja, conexiones, punto de entrada, zonas transitables, perspectiva, escalado, profundidad/oclusiones, hotspots, puntos de aproximación locales, NPC, objetos, puzles, encuentros, audio y activos. Definir referencia espacial explícita de cada nodo. Convertir coordenadas globales a locales cuando proceda; no reintroducir el fallo de `walk_to_point`. Validar puntos dentro de la zona transitable y colisiones con elementos de primer plano.

Dormitorio y Herbolaria existen como base técnica. Biblioteca, patio, aula de runas, sala de entrenamiento, gran salón y sala ritual son **propuestas de lugares jugables**, no mapa oficial ni compromiso de construir todos inmediatamente. Confirmar arquitectura, conexiones y accesos con el autor. El mapa de UI puede ser una lista o esquema provisional sin exigir una ilustración definitiva. Cada lugar debe justificar qué oportunidades compiten por las tres visitas diarias.

### 10.2. NPC y acontecimientos (P3)

Datos: identidad, rol, fuente, horarios, relación, estado de misión, diálogo y permisos. Relaciones y rivalidades son propuesta de diseño; incorporar inicialmente flags de diálogo y eventos, no estadísticas sociales inventadas. Peludo como compañero y posible ayuda en puzles solo si lo permite la definición del autor. No afirmar que habla o tiene poder específico sin validación. Acontecimientos con fechas, condiciones, prioridad y consecuencias; registrar si se perdieron y ofrecer feedback cuando sea relevante.

### 10.3. Pipeline artístico (paralelo)

Conservar estética de las pantallas anime aprobadas: usar `la_llave_secreta_de_arkhana.png` como referencia de composición si el autor la incorpora al repositorio, y `peludoCerveza.jpg` como referencia del Peludo. No usar una captura con personajes pegados como fondo de una habitación final. Separar fondo, oclusiones, efectos, objetos, personajes y UI. Mantener resolución lógica 1920×1080, escalado uniforme, tamaño y pivote de personajes coherentes, hitboxes independientes del arte.

Prioridad: dormitorio sin personajes, protagonista y Peludo independientes, idle/caminar/hablar, llave y manuscrito, interfaz mínima, Herbolaria, planta, retratos y efectos. Animaciones adicionales y audio/voces después. La consistencia de sprites requiere revisión de silueta, color, proporciones, alineación y ritmo; no declarar un spritesheet listo solo por existir.

`docs/ASSET_REQUESTS.md`: por cada activo ID, prioridad, estado, ruta y nombre exactos, descripción, referencia aprobada, dimensiones, formato, alpha, pivote, escala, orientación, número de frames, layout, FPS, loop, capas, dependencias, licencia/procedencia y criterio de aceptación. Indicar si es placeholder, borrador, aprobado o integrado. No solicitar todo el arte de siete cursos; producir un paquete por escenario y probarlo antes de escalar. Mantener registro de procedencia de IA y derechos de uso para Steam.

## 11. Arquitectura técnica y datos

Adaptar la estructura siguiente al repositorio existente y convenciones verificadas de Popochiu. No duplicar sistemas ya implementados ni mover archivos por estética sin necesidad.

```text
arkhana-academia/
  project.godot
  addons/popochiu/            # dependencia fijada
  popochiu/                   # rooms, personajes, inventario y diálogos según instalación real
  systems/
    calendar/                 # fecha, franjas, jornada
    daily_activities/          # reservas, visitas, restricciones
    academy/                  # asignaturas, estudio, expediente
    exams/                    # agenda, resultados
    character/                # ficha y estados
    progression/              # PX, niveles, avances
    arkhana_rules/            # reglas puras, dados, resultados
    combat/                   # controlador de encuentro y adaptador UI
    puzzles/                  # estados/contratos si no están cubiertos por Popochiu
    relationships/
    quests/
    persistence/
  data/
    calendars/ subjects/ locations/ characters/ clans/
    arkhanics/ creatures/ items/ events/ encounters/ puzzles/
  assets/
  chapters/year_01/
  localization/
  tests/
  tools/
  docs/
  AGENTS.md
  .github/copilot-instructions.md
```

### 11.1. Responsabilidades y dependencias

| Componente | Dueño del estado | Interfaz orientativa |
|---|---|---|
| Calendario | Fecha/franja | `advance_day`, `current_period` |
| Actividades | Cupos y visita activa | `can_visit`, `begin_visit`, `finish_visit`, `cancel_visit` |
| Adaptador Popochiu | Escena, navegación y animaciones | `enter_location`, `return_to_location` |
| Academia | Materias y expediente | `study`, `evaluate`, `get_agenda` |
| Progresión | PX y desbloqueos | `grant_reward`, `learn`, `can_learn` |
| Reglas | Resolución sin UI | `resolve_check`, `resolve_attack`, `resolve_reaction` |
| Combate | Encuentro/turno | `start_encounter`, `submit_action`, `end_encounter` |
| Persistencia | Snapshot versionado | `save`, `load`, `migrate` |

Nombres orientativos, no API nativa de Popochiu. Verificar firmas reales antes de invocarlas. Preferir recursos Godot tipados o datos estructurados validados; elegir formato, esquema y estrategia de serialización en ADR. Identificadores estables independientes de títulos traducibles. Sin rutas mágicas duplicadas. Módulos de dominio sin dependencias de interfaz o rutas de escena. Un único dueño de cada estado; adaptadores para integración. Señales/eventos para reflejar cambios sin duplicar operaciones; evitar autoloads innecesarios, referencias circulares y lógica global opaca. No almacenar punteros Node en datos persistentes.

### 11.2. Guardado y carga

Integrar con guardado de Popochiu; si necesita ampliación, usar una envoltura coherente y versionada, no dos fuentes de verdad. Persistir fecha, visita activa, cupos, habitación y posición, inventario, NPC, misiones, puzles, recompensas, ficha, conocimientos, expediente, estados y resultado de combate cuando proceda. Guardado atómico, backup, validación, migraciones y errores comprensibles. Definir momentos seguros (no guardar transición incoherente; combate solo si snapshot completo o explícitamente deshabilitado). No sobrescribir guardado sano al fallar. Probar carga de versión anterior si es compatible; documentar incompatibilidades de prototipo.

## 12. Plan de entregas y límites de alcance

| Hito | Prioridad | Entrega verificable | Dependencia |
|---|---|---|---|
| V0.1 estabilización | P0 | Demo original, regresión, aceptación manual y análisis de avisos | Estado existente |
| V0.2 calendario | P0 | Mapa, tres visitas, descanso, fecha, persistencia | V0.1 |
| V0.3 RPG | P1 | Ficha, PX/niveles configurables, aprendizaje | V0.2 y decisiones de progreso |
| V0.4 academia | P1 | Agenda, estudio, preparación, un examen, expediente | V0.2–3 y canon |
| V0.5 combate | P2 | Un encuentro por turnos y muerte/derrota | Reglamento oficial validado |
| V0.6 narrativa | P3 | Eventos, relaciones, misiones y puzles conectados | Sistemas anteriores |
| V0.7 arte | Paralelo | Fondos y sprites definitivos por escenario, animación/UI | Contrato de activos |
| V0.8 demo | P4 | Vertical slice integrada, pruebas, exportación Windows | Hitos anteriores |

### 12.1. Objetivo de demo comercial (propuesta, no compromiso cerrado)

30–60 minutos, aproximadamente siete jornadas jugables condensadas, seis escenarios, ocho NPC, una misión principal, tres secundarias, seis puzles, un examen, dos combates y tres desenlaces. Priorizar calidad y cohesión; reducir alcance si la prueba vertical lo aconseja. Primera microdemo P0: dos habitaciones existentes, mapa funcional y dos jornadas, suficientes para probar tres visitas y reset. No generar contenido vacío para alcanzar cantidades. No declarar lista para Steam hasta completar aceptación visual, estabilidad, licencias, accesibilidad, localización y exportación real.

## 13. Plan de pruebas y Definition of Done

Mantener pruebas unitarias de dominio, integración Godot/Popochiu, smoke test headless y aceptación manual de interfaz. RNG inyectable, fixtures de calendario cortos etiquetados como datos de prueba, resultados repetibles. Usar el ejecutable Godot portable detectado y scripts existentes del proyecto; adaptar comandos a rutas reales y consultar ayuda de la versión instalada. Registrar fecha, comando, código de salida, log y limitación. No inferir funcionamiento visual de un proceso con exit 0.

| ID | Caso mínimo | Resultado esperado |
|---|---|---|
| T-01 | Importar y arrancar proyecto | Sin errores de script; avisos inventariados |
| T-02 | Llave, pista, reset de runas, solución, puerta, planta, salida | Regresión completa sin puntos inaccesibles |
| T-03 | Tres destinos, intento cuarto | Cuarto rechazado, cupos correctos |
| T-04 | Cancelación, destino bloqueado, señal duplicada | Sin consumo incorrecto ni doble cargo |
| T-05 | Dormir y comenzar otra jornada | Fecha coherente y cupo restaurado |
| T-06 | Guardar/cargar en visita activa | Estado equivalente, sin recompensa duplicada |
| T-07 | Cambio de mes y día especial | Solo con configuración validada; sin fechas inventadas |
| T-08 | Estudio, examen y carga | Resultado consistente y único |
| T-09 | Umbral PX, recompensa repetida, aprendizaje | Progresión legal e idempotente |
| T-10 | Combate, reacciones, TR, turno | Conformidad con ejemplos oficiales disponibles |
| T-11 | Muerte, derrota no mortal y carga | Resultado correcto sin perder guardado sano |
| T-12 | Ratón, escala, oclusión, hotspot, animaciones | Aceptación manual documentada |
| T-13 | Exportación Windows y ejecución limpia | Ejecutable validado cuando existan plantillas |

Done por historia: código integrado, sin romper demo, criterios cumplidos, tests ejecutados o pendientes declarados, fuentes y decisiones registradas, UI sin placeholders engañosos, activos con estado y licencia, documentación actualizada. No marcar Done si faltan pruebas esenciales; separar implementación de aceptación.

## 14. Decisiones pendientes del autor

No volver a preguntar por las mecánicas ya confirmadas. Registrar las siguientes cuestiones con ID y propuesta; plantearlas en el momento en que bloqueen el hito correspondiente, no todas al iniciar P0.

| ID | Decisión pendiente | Default de prototipo (no canon) |
|---|---|---|
| D-01 | Tres lugares distintos o tres visitas con repetición | Tres visitas, repetir consume cupo |
| D-02 | Descanso temprano y dormitorio diurno | Configurable; cierre gratuito, actividades diurnas cuentan |
| D-03 | Duración de meses, semana y reglas de calendario | Fixture corto sin equivalencia canónica |
| D-04 | Clases obligatorias, faltas y exámenes | Actividades con agenda y coste anunciado |
| D-05 | Notas, recuperación y promoción | Pendiente; una evaluación de prueba aislada |
| D-06 | Identidad, raza y clan del protagonista | Aren provisional |
| D-07 | Niveles, PX y relación con avances oficiales | Tabla digital editable, sin aprobación de valores |
| D-08 | Reglas exactas de combate, muerte y recuperación | No implementar fórmulas definitivas sin fuente |
| D-09 | Política de guardado al morir | Carga de último guardado válido, modo estándar propuesto |
| D-10 | Mapa de la Academia y lugares autorizados | Dormitorio y Herbolaria como prototipo |
| D-11 | Naturaleza, capacidades y rol del Peludo | Fidelidad visual; capacidades narrativas pendientes |
| D-12 | Historia definitiva, puzles, personajes y desenlaces | Conservar guion de demo como provisional |

## 15. Tareas concretas para la primera sesión de Copilot

1. Localiza e inspecciona los archivos existentes, comprueba el estado real de Godot/Popochiu y documenta diferencias respecto al informe inicial.
2. Guarda este documento en `docs/ARKHANA_GAME_DESIGN_DOCUMENT_V2.md` si no está allí. No borres el prompt maestro anterior. Actualiza instrucciones de agentes y registra decisiones pendientes.
3. Estabiliza el test de regresión de las dos habitaciones; conserva coordenadas locales y puntos transitables. Investiga avisos de cierre sin realizar cambios destructivos.
4. Implementa el calendario mínimo y el presupuesto de tres visitas mediante estado de dominio, configuración de prueba y adaptador a habitaciones existentes. Añade mapa/selector, HUD y descanso; preserva flujo original de la llave secreta.
5. Integra guardado/carga de la nueva jornada y de una visita activa. No dupliques el sistema de guardado de Popochiu.
6. Ejecuta T-01 a T-06 y, cuando sea posible, T-12; registra evidencia y cualquier limitación visual. Para T-07 no supongas calendario oficial: prueba con fixtures y deja integración canónica pendiente.
7. Actualiza `ASSET_REQUESTS.md` con recursos realmente requeridos para dormitorio, protagonista, Peludo, Herbolaria, mapa y HUD de tiempo; especificaciones completas y prioridades. No generes ni descargues imágenes de terceros sin aprobación.
8. Cierra la sesión con informe: cambios, archivos, decisiones, pruebas con comandos y resultados, avisos pendientes, pasos manuales precisos, instrucciones de arranque y backlog priorizado para V0.3. No avances a implementar combate o exámenes definitivos hasta validar el incremento P0 y disponer de las reglas necesarias.

**Resultado esperado:** una aventura gráfica real, ya existente y ampliada con un día de tres visitas, capaz de iniciar otra jornada, guardar y recuperar estado y mantener la fase anterior jugable. El resto del GDD queda como hoja de ruta, con fidelidad al canon como criterio transversal.

---

## 16. Fuentes de trabajo y límites del documento

- Requisitos expresados por el autor en la conversación: tres lugares diarios, paso del tiempo, exámenes y preparación, nivel/aprendizaje RPG, combate por turnos, muerte, puzles/acertijos.
- `ARKHANA_COPILOT_MASTER_PROMPT.md` (documento original de instalación y diseño, consultado para mantener continuidad).
- Informe de Copilot aportado por el autor sobre corrección de movimiento, prueba headless y avisos de cierre.
- Programa académico del primer año y aclaraciones de Arkhánicos recuperados anteriormente durante el diseño. Antes de codificar reglas o fijar fechas, localizar sus versiones oficiales y citar secciones en el repositorio.
- Arte de referencia aprobado en conversación; copiar al proyecto únicamente recursos aportados/autorizados por el autor.

Este GDD no constituye una copia completa del reglamento oficial, no verifica el workspace local y no declara aprobadas las adaptaciones aquí propuestas. Los detalles de implementación, valores, calendario, mapa y alcance comercial se deberán contrastar y revisar por hitos.
