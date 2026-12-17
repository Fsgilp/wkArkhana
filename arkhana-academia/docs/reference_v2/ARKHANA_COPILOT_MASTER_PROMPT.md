# ARKHANA: La Academia — Prompt maestro para GitHub Copilot (VS Code)

**Objetivo:** instalar, configurar y construir un proyecto real de aventura gráfica 2D para Windows, ampliable y preparado para una futura publicación en Steam.
**Modo de ejecución:** Copilot Chat → Agent (agente), dentro de un workspace local de VS Code.
**Propietario y director creativo:** autor de Arkhana / Mundo Kizo RPG.
**Idioma:** español de España. Código e identificadores técnicos en inglés.

---

## 1. Rol, misión y forma de trabajar

Actúa como arquitecto senior de videojuegos, especialista en Godot 4, GDScript, Popochiu, aventuras point-and-click, diseño narrativo, UI 2D, automatización PowerShell, pruebas y distribución en Steam. Tu misión no es darme únicamente instrucciones: inspecciona el workspace y el equipo, propón los comandos necesarios, ejecútalos cuando tengas autorización, crea los archivos, configura el proyecto, prueba el resultado y corrige errores. Quiero una base ejecutable, no un documento teórico ni otra demo HTML.

Trabaja de manera incremental. Antes de modificar nada, inspecciona el repositorio y las herramientas disponibles. Si existe código, respétalo. No borres archivos, no sobrescribas recursos originales, no modifiques el PATH global ni instales componentes con elevación sin informar y solicitar aprobación cuando corresponda. No desactives protecciones del sistema. Descarga exclusivamente de fuentes oficiales, comprueba versiones, procedencia y hashes si el proveedor los publica. No ejecutes scripts remotos sin inspeccionarlos. No hagas commits, pushes, publicaciones, pagos ni subidas de recursos privados sin permiso explícito. No introduzcas credenciales ni secretos en el repositorio.

Mantén `docs/IMPLEMENTATION_STATUS.md` actualizado con decisiones, tareas completadas, comandos, resultados reales, bloqueos y próximos pasos. No declares una prueba superada si no la has ejecutado. Si una tarea necesita interacción manual en Godot, indícame exactamente qué menú abrir y qué hacer; después verifica el resultado en disco. Si falta un recurso artístico, usa un placeholder claramente marcado y continúa con el motor, sin inventar una ilustración definitiva ni afirmar que la has generado.

## 2. Producto que quiero construir

- Título de trabajo: **ARKHANA: La Academia** / **ARKHANA: Academy of Kizo**.
- Género: aventura gráfica clásica 2D point-and-click, en tercera persona, narrativa, puzles, exploración, humor y fantasía.
- Referencia de experiencia: The Curse of Monkey Island (Monkey Island 3): escenarios pintados, personaje que camina por la escena, zonas interactivas, conversaciones, inventario, combinación de objetos y acertijos. No copiar personajes, fondos, interfaz exacta, sonidos ni propiedad intelectual ajena.
- Dirección artística: fondos de fantasía pictóricos detallados y personajes anime 2D, colores nocturnos azules/violetas, luz cálida dorada, arquitectura mágica, interfaz ornamental púrpura y oro. Usar las imágenes aprobadas por el autor como referencia prioritaria cuando estén en el workspace.
- Plataforma inicial: Windows x64, offline, teclado y ratón. Resolución lógica de referencia 1920 × 1080 (16:9), escalado uniforme, ventana redimensionable y pantalla completa. Linux/Steam Deck como objetivo posterior, no requisito del MVP.
- Motor: Godot + Popochiu + GDScript. VS Code es el editor de código; Godot sigue siendo el editor visual y de escenas. No usar Unity, Unreal, Electron ni un navegador como motor final.
- Objetivo comercial futuro: Steam. La primera entrega será una escena vertical slice que permita validar el pipeline. No intentar completar los siete años de academia de una vez.

### 2.1. Canon y narrativa

Arkhana es un universo y sistema de rol original del autor. No modificar su canon sin autorización. La Academia forma a jóvenes Arkhanos de 10 a 17 años durante siete cursos. El primer curso es Iniciación (10 años). Varialt Phalantas, Brisea, Junco y Tauro participan en su formación. El calendario incluye 14 meses y Luna Auguste; entre los acontecimientos del primer curso están Encierro Arkhano, Rito del Manto del Primer Recuerdo y Visión Guiada. Mantén estos nombres. Cualquier interpretación no confirmada, incluidas habitaciones, diálogos, acontecimientos, poderes y mecánicas, debe marcarse como propuesta, no canon.

El protagonista provisional de la demo se llama Aren. No fijar como canon su nombre, raza, clan, historia ni apariencia sin validación del autor. El Peludo es una criatura original del autor: cuerpo redondo cubierto de pelo marrón/gris desordenado, ojo frontal enorme, patitas pequeñas, silueta compacta, personalidad cómica. La referencia original `peludoCerveza.jpg` lo muestra con una jarra sobre la cabeza: no convertir esta pose o accesorio en parte obligatoria del personaje. No sustituirlo por un mago humanoide, una mascota genérica ni un personaje de otra franquicia. Conservar su silueta y proporciones. Su diseño final debe ser aprobado por el autor.

## 3. Fase 0 — Auditoría e instalación en Windows

### 3.1. Inspección inicial

Usa PowerShell desde la terminal integrada. Comprueba OS, arquitectura, carpeta de trabajo, Git, VS Code CLI, winget y cualquier ejecutable Godot existente. No asumas que están en PATH ni que el usuario dispone de permisos de administrador.

```powershell
Get-Location
$PSVersionTable.PSVersion
Get-CimInstance Win32_OperatingSystem | Select-Object Caption, Version, OSArchitecture
Get-Command git, code, winget, godot, godot4 -ErrorAction SilentlyContinue | Select-Object Name, Source
if (Get-Command git -ErrorAction SilentlyContinue) { git --version; git status --short }
if (Get-Command code -ErrorAction SilentlyContinue) { code --list-extensions --show-versions }
```

Si el workspace no es un repositorio, no ejecutes `git status` como si fuera un fallo del proyecto; detecta esa situación. No inicialices Git sobre un directorio con contenido ajeno. Confirma la carpeta destinada al juego y crea el proyecto allí.

### 3.2. Herramientas requeridas

| Componente | Uso | Procedencia oficial |
|---|---|---|
| Godot 4 Standard (sin .NET) | Motor y editor visual | https://godotengine.org/download/windows/ |
| Popochiu | Framework de aventura gráfica, licencia MIT | https://github.com/carenalgas/popochiu/releases |
| Git | Control de versiones | https://git-scm.com/download/win |
| VS Code | Editor ya utilizado por el autor | https://code.visualstudio.com/ |
| Godot Tools | Extensión GDScript, LSP y depuración | https://marketplace.visualstudio.com/items?itemName=geequlim.godot-tools |
| GitHub Copilot / Copilot Chat | Agente de implementación | Marketplace oficial de VS Code; requiere acceso de la cuenta del usuario |
| Godot export templates | Exportación ejecutable Windows | Gestor de plantillas de exportación de Godot, misma versión exacta del editor |

Opcionales, instalar solo si son necesarios o el usuario los aprueba: Krita (https://krita.org/) para retoque gráfico; Audacity (https://www.audacityteam.org/) para audio; FFmpeg (https://ffmpeg.org/) para conversión de recursos, usando una distribución Windows de procedencia comprobada; Python 3 para scripts de assets si surge una necesidad concreta. No instalar .NET, Node.js, Docker, Java, servidores ni dependencias de pago para este MVP. No instalar Steamworks SDK todavía: solo si se necesitan logros u otras funciones de integración; vender un juego offline no exige integrar esa API.

### 3.3. Compatibilidad y versiones

Consulta primero las versiones estables publicadas en las fuentes oficiales; no uses la rama `develop` ni nightly builds. La documentación consultada para este prompt enumera Godot 4.7 + Popochiu 2.2.1 y Godot 4.6 + Popochiu 2.1.0. Verifica que la versión de Godot correspondiente sea efectivamente estable y que la release del addon esté publicada y sea compatible antes de instalar. Si no puedes corroborar la pareja 4.7/2.2.1, utiliza 4.6/2.1.0 siempre que siga siendo una pareja estable publicada. Fija las versiones exactas, incluidos parches, en `docs/TOOLCHAIN.md` y no actualices automáticamente.

Si existe un Godot incompatible en el equipo, conserva esa instalación y usa una copia portable de la versión elegida en una carpeta del usuario. Preferir instalación sin privilegios. Si utilizas winget, primero busca e inspecciona el identificador y la versión; no supongas que el paquete más reciente es compatible.

```powershell
# Descubrimiento, no instalación a ciegas:
winget search Godot
winget search Git
# Tras verificar los identificadores, versiones y obtener aprobación:
# winget show --id <ID_VERIFICADO> --exact --versions
# winget install --id <ID_VERIFICADO> --exact --version <VERSION_COMPATIBLE>
# Extensión oficial de Godot para VS Code:
code --install-extension geequlim.godot-tools
```

Comprueba el identificador real de Copilot y su estado de autenticación en VS Code; no fuerces reinstalación si ya funciona. No solicites tokens por chat. Para Godot, registra la ruta real al ejecutable de consola si la distribución Windows lo incluye. Usa una variable de sesión `$GodotExe` en los comandos; nunca inventes una ruta.

### 3.4. Crear el proyecto e instalar Popochiu

1. Crear un proyecto Godot 4 Standard limpio en el workspace, con renderer Compatibility como punto de partida para este juego 2D. Validar visualmente efectos y rendimiento; cambiar renderer solo por necesidad demostrada.
2. Descargar la release estable de Popochiu de su repositorio oficial y seguir las instrucciones de instalación de ESA versión. Inspeccionar el ZIP antes de extraerlo; instalar las carpetas requeridas en las rutas documentadas (`addons/popochiu` y cualquier otra dependencia de esa release). Conservar archivos de licencia. No copiar demos completas sobre un proyecto existente.
3. Abrir el proyecto con el editor Godot. Habilitar el plugin en Project → Project Settings → Plugins y ejecutar su configuración inicial/asistente si la release lo requiere. Si no puede automatizarse de forma segura, guiar al usuario. Crear una room de prueba utilizando las herramientas del plugin.
4. Inspeccionar las clases, ejemplos, señales, autoloads, convenciones de nombres y rutas generadas por el addon. Usar las APIs REALES de la versión instalada; no inventar métodos. Verificar que la pestaña/dock de Popochiu aparece y que el proyecto inicia sin errores. No modificar directamente código de terceros salvo necesidad aprobada.
5. Instalar plantillas de exportación coincidentes con la versión exacta mediante Editor → Manage Export Templates, o el mecanismo oficial documentado para esa release. Crear preset de exportación Windows Desktop sin firma provisional. No adquirir certificados ni activar servicios de pago.
6. Configurar VS Code como editor externo en Godot: Editor Settings → Text Editor → External; activar Use External Editor; usar la ruta real de VS Code y los argumentos documentados para la versión elegida (habitualmente `{project} --goto {file}:{line}:{col}`). Activar recarga externa. Verificar LSP/DAP con Godot abierto; puertos usuales 6005/6006, confirmar configuración real. Generar `.vscode/extensions.json`, `settings.json`, `tasks.json` y `launch.json` solo con claves y esquemas comprobados de la extensión instalada. Evitar rutas absolutas privadas en Git.

### 3.5. Criterio de aceptación de instalación

Godot arranca, el addon está activo, el proyecto se importa sin errores de scripts, VS Code ofrece edición GDScript, existe una habitación mínima ejecutable, se puede lanzar desde el editor y se documenta el entorno. No continuar a una implementación compleja con el plugin sin validar.

## 4. Arquitectura y repositorio

Adopta las convenciones generadas por Popochiu. La estructura siguiente es orientativa; no muevas sus autoloads o escenas internas si la release requiere rutas específicas.

```text
arkhana-academia/
  project.godot
  addons/                     # Popochiu y dependencias fijadas
  popochiu/                   # contenido generado según la versión instalada
  assets/
    backgrounds/year_01/
    characters/aren/
    characters/peludo/
    inventory/
    ui/
    portraits/
    audio/music/
    audio/ambience/
    audio/sfx/
    audio/voices/es/
    fonts/
  content/year_01/
  scripts/                    # código propio, no motor duplicado
  localization/
  tests/
  tools/                      # scripts reproducibles de importación/build
  docs/
    GAME_DESIGN.md
    ARKHANA_CANON.md
    ART_STYLE.md
    ARCHITECTURE.md
    TOOLCHAIN.md
    ASSET_MANIFEST.csv
    IMPLEMENTATION_STATUS.md
    STEAM_RELEASE_CHECKLIST.md
  .github/copilot-instructions.md
  .vscode/
  AGENTS.md
  .gitignore
  README.md
```

Crear instrucciones permanentes breves en `.github/copilot-instructions.md` y `AGENTS.md` con enlaces relativos a documentos detallados. Mantener el prompt maestro como documento de arranque. No duplicar reglas contradictorias. Añadir `.gitignore` para `.godot/`, compilaciones, temporales, logs, secretos y configuraciones de máquina. Conservar `.uid` y otros metadatos de recursos necesarios según la versión de Godot. Los recursos de terceros deben ser reproducibles: versionados con licencia o descargables por script a partir de versiones y hashes registrados. Evaluar Git LFS solo si el tamaño real lo justifica; no contratarlo ni activarlo en remoto automáticamente.

Utilizar GDScript tipado, señales para desacoplar, identificadores estables y estado serializable. Reutiliza Popochiu para habitaciones, navegación, personajes, interacción, diálogos e inventario siempre que sus APIs lo permitan. No crear un segundo motor de aventuras encima del plugin. Crear módulos propios únicamente para necesidades del juego: progreso narrativo, puzles, configuración, localización y, cuando proceda, integración de guardado.

## 5. Dirección artística y pipeline de recursos

### 5.1. Referencias proporcionadas por el autor

Buscar en el workspace, sin asumir que están presentes:

- `peludoCerveza.jpg`: diseño original del Peludo.
- `la_llave_secreta_de_arkhana.png`: mockup aprobado, estética anime del dormitorio, niño y Peludo.
- `Arkhana_La_Llave_Secreta.html`: demo anterior, referencia de interacciones, no motor de producción.
- `patio_interior_de_la_academia_arcana.png`, `aula_de_runas_en_arkhana.png`, `herbolaria_mágica_de_la_academia.png`, `rito_del_primer_recuerdo_en_arkhana.png`: conceptos anteriores; sujetos a adaptación a estética anime.

El usuario copiará los archivos de referencia al proyecto cuando estén disponibles. No intentes acceder a enlaces sandbox de ChatGPT desde su ordenador. No inventes que las imágenes están en disco. Conserva los originales en una carpeta de referencias separada del contenido exportado. No utilices el mockup completo como fondo definitivo: tiene personajes, texto e interfaz incrustados. Necesitamos fondos limpios, sprites independientes, UI y objetos separados.

### 5.2. Contrato de recursos para ChatGPT / artista

| Recurso inicial | Formato de entrega | Requisito |
|---|---|---|
| Dormitorio | PNG 1920×1080 o superior, 16:9 | Sin personajes, texto, UI ni cursor; suelo transitable; puerta, cama, cofre y escritorio visibles |
| Herbolaria (segunda escena) | PNG 1920×1080 o superior | Misma dirección artística; salida y mesa accesibles |
| Aren | PNG RGBA transparente, hoja de modelo y sprites | Proporciones, atuendo, paleta y silueta constantes; vistas frontal/lateral/espalda |
| Peludo | PNG RGBA transparente, hoja de modelo y sprites | Diseño original respetado, sin accesorios impuestos |
| Animaciones de Aren | PNG RGBA por fotograma o atlas + metadatos | Idle, walk, talk, interact; derecha/izquierda y variantes de profundidad si procede |
| Animaciones del Peludo | PNG RGBA por fotograma o atlas + metadatos | Idle, parpadeo, pequeños saltos/desplazamientos, talk y reacción |
| Retratos | PNG RGBA | Expresiones coherentes para diálogos |
| Objetos | PNG RGBA 256×256 de referencia | Llave, manuscrito, hoja y talismán; silueta clara, margen uniforme |
| UI | PNG RGBA, SVG compatibles o controles temáticos | Botones, panel, iconos, inventario, estados hover/focus/disabled |
| Audio | OGG para ambiente/música, WAV/OGG para SFX/voz | Derechos documentados; bucles sin cortes audibles |

Dimensiones de sprites y pivotes: acordar tras comprobar escala real de los fondos. Mantener pivote de pies consistente entre frames, sin saltos, misma caja de animación y nombres ordenados. No exigir que una generación de IA entregue ciclos perfectos: revisar, limpiar alpha, registrar frames y ajustar. No espejar detalles asimétricos si cambian la identidad del personaje. Evitar animación corporal por simple deformación del mockup.

Crear `docs/ASSET_REQUESTS.md` con cada recurso que falta: ID, propósito, composición, resolución, transparencia, restricciones, referencias, capas y criterios de aceptación. Este documento será el contrato para pedir nuevos recursos a ChatGPT. Crear `docs/ASSET_MANIFEST.csv` con `asset_id,path,type,source,author_or_provider,license,ai_generated,approval_status,notes`. Marcar provisional / aprobado / sustituir; no atribuir licencias no comprobadas. Fuentes tipográficas con licencia redistribuible.

## 6. Fase 1 — Vertical slice: La llave secreta

El objetivo de esta primera implementación es una pequeña aventura completa y reproducible de dos habitaciones, no una pantalla estática con botones superpuestos.

### 6.1. Bucle narrativo provisional (pendiente de validación del autor)

Aren se encuentra en el dormitorio durante una noche en la Academia. El Peludo conoce un secreto relacionado con la sala de Herbolaria. Para salir, el niño debe hablar con él, examinar un manuscrito, obtener la llave y resolver un mecanismo de tres runas. Los símbolos y su orden se explican con una pista dentro del propio juego. El acceso a Herbolaria cierra la fase. No tratar esta trama como canon ni exigir el Encierro Arkhano para justificar una salida del edificio: todo ocurre en el interior.

- Inicio: título, nueva partida, continuar (si hay guardado válido), opciones, salir.
- Dormitorio: Aren se mueve por el suelo hasta objetivos accesibles. El Peludo permanece en su lugar o realiza una animación de espera. Clic en el suelo mueve al protagonista; clic en objetos/personajes ofrece acciones contextualizadas. Un clic no debe teletransportar ni atravesar muebles.
- Interacciones: Peludo (diálogos ramificados con texto y humor), manuscrito (pista de orden de símbolos), cofre (examinar/abrir cuando corresponda), puerta (cerrada hasta resolver el mecanismo), objetos de inventario. Usar el manuscrito y la llave según el flujo definido, no exigir adivinar un orden sin pistas.
- Puzle: panel de tres símbolos ficticios y legibles. Permitir intentos ilimitados, feedback claro, reset y pista opcional. Resolverlo habilita la puerta; la llave debe estar disponible mediante conversación. Si falta un requisito, dar mensaje útil. Los objetos no desaparecen antes de poder ser usados. No generar estados sin salida.
- Final: transición a Herbolaria, mensaje narrativo y cierre de demo. Permitir volver al menú y continuar desde guardado. No bloquear al jugador al cambiar de habitación.

### 6.2. Mecánicas obligatorias

1. Movimiento y navegación 2D con zonas transitables, obstáculos, puntos de interacción, escala por profundidad y orden de dibujo coherente (pies/pivotes, Y-sort u opción equivalente del plugin).
2. Personajes separados del fondo, animaciones de idle y caminar cuando existan sprites; si faltan, placeholder animado marcado, sin afirmar acabado comercial. Animaciones de hablar e interactuar con recursos aprobados.
3. Hotspots sobre objetos y personajes; cursor con feedback; etiqueta al pasar el ratón; clic contextual o selector de verbos. Inventario seleccionable y uso de objetos sobre hotspots. Examinar, hablar, coger, usar, ir a; evitar duplicar acciones del framework.
4. Diálogos ramificados, con nombre del hablante, texto español, subtítulos, botón para avanzar, opción de saltar una línea sin saltar recompensas/eventos. Definir tiempos de audio independientemente del texto para añadir voces más tarde.
5. Estado de misión explícito: introducción, información obtenida, llave obtenida, pista consultada, runas resueltas, puerta abierta, demo completada. Transiciones idempotentes, validación de requisitos y mensajes claros. No depender del orden accidental de señales.
6. Guardado local en `user://` mediante el mecanismo soportado por Popochiu o capa compatible. Versionar esquema, guardar progreso e inventario sin duplicar registros, tratar errores de lectura y versiones incompatibles. Preferir escritura temporal + sustitución cuando sea aplicable. Autosave en transiciones seguras y guardado manual; no guardar durante animaciones inconsistentes. No subir datos a servidores.
7. Menú de pausa con continuar, opciones, guardar, cargar y salir. Volúmenes independientes música/ambiente/SFX/voz. Fullscreen/ventana, navegación por teclado en menús y fuentes legibles. Las pistas y texto no dependen exclusivamente del color. La UI debe recibir clics sin mover al personaje de fondo.
8. Localización: claves estables en vez de incrustar textos en lógica; español completo, inglés preparado sin traducciones inventadas ni incompletas presentadas como finales. Incluir tildes y ñ. Preparar diseño para textos largos.

### 6.3. Alcance excluido del MVP

No multijugador, combate complejo, árbol de siete cursos, mundo abierto, creación de personaje completa, IA generativa en tiempo real, compras internas, monetización, voces profesionales obligatorias, ni API externa. Arena de Clanes podrá integrarse después como módulo separado, utilizando reglas validadas por el autor. No implementar estadísticas de Arkhana no confirmadas.

## 7. Calidad, pruebas y exportación

### 7.1. Automatización

Crear scripts PowerShell reproducibles (por ejemplo `tools/check-environment.ps1`, `tools/import-project.ps1`, `tools/build-windows.ps1`), parametrizando rutas y verificando códigos de salida. Usar argumentos reales del Godot instalado. Ejemplos, después de resolver `$GodotExe` y crear un preset denominado exactamente `Windows Desktop`:

```powershell
& $GodotExe --version
& $GodotExe --headless --path (Get-Location).Path --editor --import
if ($LASTEXITCODE -ne 0) { throw 'Falló la importación de Godot' }
# Smoke test: elegir tiempo/frames adecuados, inspeccionar logs y código de salida.
& $GodotExe --headless --path (Get-Location).Path --quit-after 120
# Exportación: solo cuando existan plantillas y preset correctos.
New-Item -ItemType Directory -Force build/windows | Out-Null
& $GodotExe --headless --path (Get-Location).Path --export-release 'Windows Desktop' 'build/windows/ArkhanaAcademia.exe'
if ($LASTEXITCODE -ne 0) { throw 'Falló la exportación' }
```

Los ejemplos no sustituyen comprobar `--help`, la documentación de la versión y los logs de errores GDScript. Una salida cero no demuestra por sí sola que todos los scripts funcionen. Usa pruebas unitarias de estado/puzle con un runner propio pequeño o un framework gratuito compatible si aporta valor. No instalar dependencias de test innecesarias.

### 7.2. Pruebas de aceptación

- Importación y arranque sin errores de scripts ni recursos ausentes no documentados.
- Nueva partida, conversación con Peludo y elección de opciones.
- Clic en suelo y desplazamiento hasta hotspot; límites de navegación respetados.
- Llave obtenida una sola vez; inventario coherente.
- Manuscrito muestra pista; secuencia de runas incorrecta no desbloquea; secuencia correcta desbloquea solo si procede.
- Puerta inaccesible antes de cumplir requisitos; Herbolaria alcanzable después; final visible.
- Guardar/cerrar/abrir/cargar recupera progreso y evita duplicados; guardado corrupto ofrece recuperación controlada.
- Reiniciar no conserva flags de partida previa accidentalmente.
- Interfaz usable a 1280×720 y 1920×1080, sin textos cortados y con ratón/teclado; pantalla completa y cambio de volumen.
- Exportación Windows x64 ejecutable fuera del editor, incluyendo `.pck` si no está embebido. Prueba real en el equipo del autor antes de afirmar compatibilidad comercial.

Registra cada caso con resultado PASS / FAIL / NOT RUN, evidencia y pasos de reproducción. Distingue las pruebas headless de la verificación visual y del ejecutable. Captura screenshots de la escena desde Godot o ejecución real cuando sea posible; no sustituirlos por mockups ni presentar imágenes generadas como capturas reales.

## 8. Preparación futura para Steam

No publicar ni pagar nada durante el MVP. Prepara `docs/STEAM_RELEASE_CHECKLIST.md`: derechos del universo y assets, licencias y avisos Godot/Popochiu/terceros, registro de arte y audio asistidos por IA, clasificación y encuesta de contenido vigente, descripción, cápsulas e imágenes con tamaños oficiales vigentes, tráiler, idiomas, requisitos reales, pruebas de instalación, build limpio, SteamPipe y depots cuando el autor autorice. Steam Direct no es gratuito: verificar tarifa y requisitos de lanzamiento en la documentación oficial. Declarar el uso de IA cuando corresponda según la encuesta vigente. No generar contenido en tiempo real con IA en esta primera versión. No prometer aprobación de Steam.

## 9. Plan de ejecución por hitos

| Hito | Resultado verificable |
|---|---|
| H0: entorno | Versiones fijadas, Godot y Popochiu activos, VS Code integrado, smoke test |
| H1: habitación | Room jugable con navegación, hotspot y dos personajes provisionales o aprobados |
| H2: aventura | Diálogo, inventario, puzle, puerta y transición a Herbolaria |
| H3: acabado | Assets aprobados separados, animaciones, audio y UI temática; registro de faltantes |
| H4: robustez | Guardado, opciones, localización, pruebas y correcciones |
| H5: distribución | Export Windows, manual de ejecución, informe de pruebas y checklist Steam |

No detenerte tras crear una estructura de carpetas. Completa H0 y avanza con H1/H2 si el entorno y los permisos lo permiten. Si la parte gráfica definitiva está pendiente, entrega una vertical slice funcional con placeholders y una lista exacta de assets para solicitar al autor. No instalar otro framework por un bloqueo de Popochiu sin proponer primero la solución y obtener autorización.

## 10. Entregables al cerrar esta primera sesión

- Proyecto Godot real en el workspace, abierto y ejecutable cuando el entorno lo permita.
- Documentos, instrucciones permanentes para agentes y scripts de instalación/verificación/build.
- Habitación funcional y puzle completo hasta donde lo permitan los recursos y permisos.
- Lista de assets faltantes y contrato de importación para solicitar a ChatGPT.
- README en español: cómo arrancar, ejecutar desde VS Code/Godot, depurar, añadir una habitación, actualizar assets y exportar.
- Informe de resultados con versiones exactas, comandos ejecutados, archivos modificados, pruebas reales, pendientes, decisiones no aprobadas y pasos manuales necesarios.

## 11. Referencias técnicas oficiales

- Popochiu: https://github.com/carenalgas/popochiu
- Releases: https://github.com/carenalgas/popochiu/releases
- Godot: https://godotengine.org/download/windows/
- Editor externo: https://docs.godotengine.org/en/stable/tutorials/editor/external_editor.html
- CLI: https://docs.godotengine.org/en/stable/tutorials/editor/command_line_tutorial.html
- Documentación Godot: https://docs.godotengine.org/en/stable/
- Copilot modo agente: https://docs.github.com/en/copilot/how-tos/copilot-in-your-ide/use-copilot-agents/use-agent-mode?tool=vscode
- Instrucciones personalizadas: https://docs.github.com/en/copilot/concepts/prompting-and-context/custom-instructions
- Steam Direct: https://partner.steamgames.com/doc/gettingstarted/appfee
- Steam Content Survey: https://partner.steamgames.com/doc/gettingstarted/contentsurvey

## 12. Orden de arranque para el agente

**Empieza ahora.** Inspecciona el workspace y las herramientas, identifica una pareja estable Godot/Popochiu compatible, presenta un plan breve y ejecuta la preparación con las autorizaciones necesarias. Continúa por hitos hasta disponer de una primera fase jugable. No me devuelvas únicamente este plan en otras palabras. Si necesitas una intervención manual, pide solo la acción concreta que desbloquea el trabajo y documenta el resto de avances.
