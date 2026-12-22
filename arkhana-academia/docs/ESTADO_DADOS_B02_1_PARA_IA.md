# Arkhana · Estado de los dados B02.1 para revisión

> Instantánea histórica anterior a B02.1.1 HD. La cámara, geometría, materiales
> y escenario descritos aquí ya no reflejan la implementación visual actual;
> consulta [IMPLEMENTATION_STATUS.md](IMPLEMENTATION_STATUS.md).

**Fecha:** 22-12-2026. **Estado:** aceptado funcionalmente por el autor;
aprobación artística pendiente. Este documento describe la implementación
existente, no autoriza cambios ni el inicio de B03.

## Alcance del paquete

El ZIP `ARKHANA_DADOS_B02_1_ACTUAL.zip`, situado en la raíz del proyecto, es un
**paquete de revisión, no un proyecto autónomo ejecutable**. Conserva rutas
relativas del proyecto y contiene:

- Este documento, las instrucciones B02 y B02.1, y `project.godot` como
  referencia de configuración.
- `game/systems/attribute_generation.gd` y `game/systems/game_locale.gd`.
- `game/gui/ceremonial_dice/ceremonial.gd` y las seis caras SVG originales.
- `character_attributes.gd`, `character_creation.gd`,
  `character_creation.tscn` y `character_sheet.gd`, para revisar la
  presentación y sus puntos de integración.
- El CSV editable ES/EN, los cuatro SVG de los controles de características,
  la fuente Cormorant con su licencia y el fondo visible de creación.
- Los cuatro runners de dados y características; cuatro capturas en `capturas/`.

No incluye Popochiu, el resto de pantallas y sus dependencias, ni el proyecto
completo. Por ello, la escena anfitriona y los runners integrados no pueden
ejecutarse sin el proyecto original. Tampoco incluye cachés, archivos `.uid` o
`.import` generados, traducciones compiladas, herramientas ni ejecutables.
No existe una escena, un material o un shader propios de dados en archivos
separados: la escena 3D y sus materiales se construyen por código. No hay un
archivo de sonido: también se genera por código.

## Arquitectura y flujo

La entrada es **Ficha → Características → Generar**. El árbol de creación usa
[`character_creation.tscn`](../game/gui/character_creation/character_creation.tscn)
y [`character_creation.gd`](../game/gui/character_creation/character_creation.gd).
La Ficha emite `open_attributes`; la pantalla
[`character_attributes.gd`](../game/gui/character_creation/character_attributes.gd)
construye tanto la tabla B02 como el panel de ceremonia.

```text
CharacterCreation
  CharacterSheet -> open_attributes
  CharacterAttributes
    AttributesArtboard
    CeremonialDiceArtboard
      SubViewportContainer (stretch)
        SubViewport (mundo 3D propio)
          Node3D
            WorldEnvironment, Camera3D, dos DirectionalLight3D
            PlaneMesh (mesa)
            CeremonialD6 (ceremonial.gd)
              AudioStreamPlayer y tres Node3D con seis caras cada uno
```

`character_attributes.gd` crea y controla la cola de presentación, conecta
una vez las señales `settled` y `finished` y gestiona velocidad, omisión,
idioma y ayudas. [`ceremonial.gd`](../game/gui/ceremonial_dice/ceremonial.gd)
se ocupa de los D6 y consume historiales; no genera valores aleatorios.
[`attribute_generation.gd`](../game/systems/attribute_generation.gd) es la
única fuente matemática de las tiradas.

## Generación e integración matemática

La interfaz crea un `RandomNumberGenerator` local, lo inicializa una vez y
entrega `_roll_die`, que devuelve `randi_range(1, 6)`, al motor. `generate`
crea una o tres series de seis sumas de tres dados, con repetición opcional
individual de unos. Cada suma conserva todos los intentos:

```gdscript
{"dice": [[1, 1, 5], [6], [3]], "sum": 14}
```

Fragmento de `generate`:

```gdscript
while true:
 var face = d6.call()
 if typeof(face) != TYPE_INT or face < 1 or face > 6:
  return []
 history.append(face)
 if not repeat_ones or face != 1:
  total += face
  break
 if history.size() >= 128:
  return []
```

El límite de 128 intentos detecta un proveedor defectuoso; no es una regla
del universo. Tras generar, la interfaz conserva `groups` en memoria y
aplana las sumas por serie y por posición en `_roll_queue`. Valida primero
la estructura y las caras, llama a `play_roll` por cada suma y comprueba el
`total` de `finished` frente al original. Una entrada inválida conserva el
borrador, muestra error y deshabilita su confirmación. La presentación no
crea ni modifica resultados. El reparto, los ajustes de clan y `calculate`
permanecen en B02.

`end_presentation()` llama a `skip()` para la suma actual y las restantes.
También se invoca al volver a Ficha durante la animación. No se ofrece una
acción de volver a tirar toda la serie.

## Geometría y recursos 3D

Cada uno de los tres dados es un `Node3D` con seis `MeshInstance3D`. Cada
cara usa un `QuadMesh` de `1.4 × 1.4`, situado a `0.7` del centro en la
normal de la cara. Los centros en reposo son `x = -2.12, 0, 2.12`,
`y = 0.7`, `z = 0`. Se inicializan mostrando 1, 6 y 3 respectivamente.
Fragmento de construcción:

```gdscript
var panel := QuadMesh.new()
panel.size = Vector2(1.4, 1.4)
side.mesh = panel
var mat := StandardMaterial3D.new()
mat.albedo_texture = load(get_script().resource_path.get_base_dir()+"/f%d.svg"%face)
mat.metallic = 0.16
mat.roughness = 0.44
side.material_override = mat
side.position = NORMAL[face] * 0.7
```

Los seis SVG editables `f1.svg`–`f6.svg` tienen resolución fuente
`512 × 512`: ojo morado del Muro para el 1, números dorados para 2–5 y
emblema H para el 6. Son símbolos visuales sin efectos matemáticos. Cada
cara obtiene un `StandardMaterial3D` creado en tiempo de ejecución. No hay
un shader de dados propio, malla sólida independiente ni biseles 3D.

## Cámara, perspectiva y SubViewport

La cámara es **ortográfica**, no perspectiva: posición `(0, 10, 5.3)`,
`look_at(0, 0.8, 0)` y `size = 4.5`. El escenario usa un `SubViewport`
con `own_world_3d = true`, actualización `UPDATE_WHEN_VISIBLE` y MSAA 3D
`MSAA_4X`. Su contenedor tiene `stretch = true`, altura mínima lógica 330 y
ocupa el espacio vertical disponible.

No hay un tamaño de render fijado expresamente en el código: lo determina
el contenedor. En una medición con Godot 4.7 y la interfaz existente, tanto
a 1280×720 como a 1920×1080 el búfer medía **1252×421 píxeles**. El
artboard lógico es de 1300×620 y se escala para encajar: en esa medición,
el área visible del contenedor era aproximadamente 1018×342 y 1527×513
píxeles respectivamente. Estas cifras son mediciones, no garantías para
otras relaciones de aspecto o configuraciones.

El proyecto declara resolución lógica 1920×1080, ventana inicial
1280×720, estiramiento `canvas_items`, aspecto `expand` y renderizador
`gl_compatibility`.

## Materiales, iluminación y sombras

- Entorno: fondo `#101e34`; luz ambiental de color `#8194b2`, energía `0.5`.
- Luz direccional principal: rotación en grados `(-65, -25, 0)`, energía
  `1.38`, sombras activadas.
- Luz direccional de relleno: rotación `(-25, 125, 0)`, energía `0.55`.
- Mesa: `PlaneMesh` escalado uniformemente por `24`, material estándar con
  albedo `#0c182d`.
- Caras: texturas SVG de albedo, metalicidad `0.16`, rugosidad `0.44`.
  La iluminación se aplica a los materiales estándar de Godot.

El panel y los botones son controles 2D con estilos creados por código, no
materiales 3D. La tipografía y los textos ES/EN siguen siendo editables.

## Rotación y orientación final

Las normales locales de las caras 1–6 son respectivamente `DOWN`, `RIGHT`,
`BACK`, `FORWARD`, `LEFT`, `UP`; las opuestas son 1–6, 2–5 y 3–4.
`pose(value)` construye una `Basis` que orienta la normal de la cara indicada
hacia arriba y determina también el giro de la imagen:

```gdscript
var n: Vector3 = NORMAL[value]
var u := Vector3.RIGHT if value in [1,6] else Vector3.UP.cross(n)
return Basis(Vector3.RIGHT,Vector3.FORWARD,Vector3.UP) * Basis(u,n.cross(u),n).transposed()
```

En cada paso se guardan cuaterniones de origen y destino, interpolados con
`slerp` y `smoothstep`. Encima se aplica un giro adicional de dos vueltas
con desaceleración. Al terminar u omitir, `skip()` fija exactamente
`pose(tracks[i].back())` y la posición de reposo de cada dado.

## Animación, rebotes y sonido

La animación es determinista y dirigida por el historial, calculada en
`_process(delta)`, sin cuerpos rígidos, colisiones ni simulación física.
El tiempo se multiplica por `speed` (1 o 2). La transición usa
`t = min(duration / 1.05, 1)`; cada paso termina cuando `duration > 1.8`.
Al alcanzar la última cara, `settled(total)` permite mostrar la suma antes
de `finished(total)`.

La altura de cada dado combina la extensión vertical de su orientación con
tres arcos parabólicos de amplitud decreciente. Hay además un pequeño
desplazamiento en Z. En cada repetición solo se actualizan los índices con
intentos pendientes: los demás dados quedan inmóviles. Las duraciones son
tiempos de presentación escalados; no afectan a la tirada.

El impacto reproduce un `AudioStreamWAV` sintético generado al iniciar el
componente: 2200 muestras, 22050 Hz, 16 bits y volumen `-9 dB`. Se inicia
al alcanzar `t >= 0.62`, salvo en modo headless. Omitir detiene el sonido.
La prueba con render real comprobó el inicio de reproducción, no su audición.

## Validación y límites conocidos

- Godot `4.7.stable.official.5b4e0cb0f`; en la validación registrada se usó
  OpenGL Compatibility. El runner D6 comprueba orientaciones, recursos,
  reintentos, inmovilidad, omisión, velocidad y entradas inválidas.
- El motor B02 pasó 215 comprobaciones; la integración pasó las cuatro
  modalidades, navegación, conservación, cambio de idioma y geometría.
  También pasaron las regresiones de Ficha, creación, cuestionario y Aspecto.
- Las capturas incluidas son imágenes renderizadas de una tirada inyectada
  1, 6, 3 con resultado 10, en ES/EN y a 1280×720 y 1920×1080. No muestran
  toda la secuencia ni certifican la animación interactiva.
- El componente está especializado en tres D6. Su interfaz separa
  presentación y resultados, pero **D20 no está implementado**.
- La mesa es simplificada; no hay física libre, colisiones, personalización
  de dados ni colecciones. El borrador permanece en memoria, no es un guardado.
- La aprobación artística, escucha real, revisión interactiva, pantalla
  completa real de esta presentación y exportación siguen pendientes. Los
  runners registran avisos y errores de recursos/RID al cierre ya conocidos.

Para referencias de origen y resultados, véanse
[`COPILOT.md`](integration/B02_1/COPILOT.md),
[`ARKHANA_B02.md`](integration/B02/ARKHANA_B02.md) e
[`IMPLEMENTATION_STATUS.md`](IMPLEMENTATION_STATUS.md). Este último pertenece
al proyecto completo y no se incluye en el ZIP de revisión.
