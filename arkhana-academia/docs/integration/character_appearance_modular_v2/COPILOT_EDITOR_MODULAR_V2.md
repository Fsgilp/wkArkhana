# ARKHANA: La Academia — Aspecto modular V2
20/12/2026 · Complemento al diseño V3. Piloto candidato para revisión del autor. **No sustituir los recursos aprobados del juego sin aceptación artística.**

## Objetivo y cambios respecto al piloto modular V1
La versión V1 era una demostración técnica, pero el autor señaló la baja definición del rostro ampliado, el ajuste del cabello y el desbordamiento de la interfaz. Esta V2 conserva la edición libre de rasgos y cambia la dirección del recurso gráfico:
- Dos modelos, chico/chica, mismo uniforme académico autorizado.
- Seis siluetas de peinado para cada modelo (clásico, corto, punk, calvo, melena y trenza). Cada cabeza incluye pelo y rostro ilustrados conjuntamente para eliminar el encaje artificial de un recorte de pelo sobre una cabeza de tamaño distinto. No son 12 cuerpos completos, ni capas independientes de cabello sin cabeza.
- Cada variante dispone de su propia máscara de piel, iris y pelo/cejas y coordenadas de anclaje ocular. Todas las combinaciones usan esas mismas máscaras, sin cambiar la ropa.
- 12 colores de cabello, 10 de ojos, 10 de tez, tres formas oculares por deformación suave (natural, almendrada, abierta). Disponibles para **todos** los 14 clanes jugables. Vessa inicia con forma almendrada y tez pálida; Aldaleon inicia con tez morena oscura, Portos con tez aún más oscura. Son valores editables, no restricciones. Mantener el resto de defaults canónicos confirmados en el proyecto; no inventarlos. Excluir morado, Hire y Auguste.
- Dos vistas del mismo perfil: cuerpo completo y retrato de mayor definición. El retrato no amplía los 100–150 px del rostro de la imagen de cuerpo entero; recompone la cabeza desde una fuente nativa 512×512 con cuerpo detrás. Ojos y cuello se alinean por variante; el cuello del uniforme ocluye la unión.
- El HTML aplica una escala uniforme a la totalidad de la interfaz base 1280×720. En escritorio no crecen los controles independientemente de la altura; la vista completa se ajusta al viewport. En móvil vertical se permite scroll intencional.

## Alcance y límites
- No se incluyen todavía cabezas con formas de mandíbula independientes, ropa intercambiable, cambios de proporciones corporales, accesorios, sprites animados, máscaras específicas para sombreros, capas para pelo largo por detrás/delante, ni los 14 atuendos de expedición. Preservar diseños y recursos anteriores como referencias y opciones legacy. Son fases artísticas posteriores; no declarar que existen ni crear controles vacíos.
- Las tres formas oculares son variaciones raster suaves, no tres ilustraciones completas independientes. Validar visualmente las combinaciones antes de aprobarlas. El catálogo no se considera terminado.
- No modificar Ficha, reglas RPG, estadísticas, clan, perfil de juego, inventario o tiempo académico. No introducir recompensas por aspecto.

## Instalación segura e integración
1. Descomprimir en `docs/integration/character_appearance_modular_v2/` (incluye .gdignore). Revisar este documento y `VALIDACION.md`, `catalog.json`, `appearance_modular_manifest.json`. Verificar hashes y dimensiones. Leer ARKHANA_CONTEXT_INDEX, GDD V3, decisiones posteriores y flujo actual de creación de personaje.
2. El HTML standalone se usa exclusivamente como prototipo de referencia; se abre sin conexión. No incorporar un navegador al juego. Copiar assets necesarios a una carpeta de producción coherente con el repositorio. Reutilizar salón, emblemas, fuentes y traducciones ya aprobados. No duplicar innecesariamente recursos previos.
3. Crear una variante experimental del paso Aspecto detrás de flag de desarrollo. Preservar el flujo anterior y no activar automáticamente esta variante en una partida guardada. El cliente real obtiene clan y sexo de Identidad/Clan; los selectores en HTML existen para inspeccionar todas las opciones. Mantener textos editables ES/EN y tooltips coherentes. Usar Container, anclajes y relación de aspecto del viewport de Godot. Revisar 1280×720, 1920×1080, 1917×926, 1366×768 y fullscreen. No usar scroll en escritorio salvo listados que crezcan de forma deliberada. Garantizar que Confirmar, Volver y demás controles sean accesibles.
4. Si cambia un clan explícitamente, inicializar sus valores sugeridos. Al volver al mismo personaje o cargar partida, conservar valores ya elegidos. El azar y Restablecer afectan exclusivamente apariencia; usar IDs de catálogo. Validar el perfil antes de confirmar. La cabeza, el color y la forma de ojo se resuelven desde una única selección; mantener ambas vistas sincronizadas. No simular render o gesto alguno antes de validarlo.

## Recursos y composición
Todos los .webp son RGBA sin pérdida. Las .png son máscaras RGBA de datos, no imágenes de color. En `catalog.json`:
- `parts[sex][hair_style]`: cabeza, máscara, dimensiones nativas 512×512, centros de los dos ojos locales [x,y].
- `body[sex]`: cuerpo vestido y máscara de las manos 768×1024, centros de ojos objetivo, contorno del cuello. Cuerpo sin cabeza; la textura conserva la ropa aprobada.
- Máscaras: R = piel, G = iris, B = cabello/cejas, A = 255. No comprimir con pérdida ni alterar el espacio de datos. RGB contiene pesos de 0 a 255. Solo modificar RGB de la ilustración, conservar alfa. `render.js` es algoritmo de referencia ejecutable. Tono de piel usa transferencia proporcional de color con contraste; iris y pelo mantienen la luminancia/sombreado original. En el modelo calvo no hay pelo; el tono guardado puede afectar cejas. El selector de cabello se desactiva mientras está calvo y conserva su valor.
- Forma ocular: deformación vertical local alrededor de ambos centros con peso radial suave. `warpEyes` modifica el material ya teñido; el radio y escalas figuran en código. No colorear una elipse rígida sobre los ojos. Mantener el orden de operaciones. Validar artefactos en pestañas/cejas y visibilidad del iris.
- Anclaje: `headPlacement` obtiene escala como distancia horizontal ocular objetivo / distancia horizontal ocular en cabeza, y traslada el ojo izquierdo. Dibujar cabeza teñida/ajustada primero y cuerpo vestido después para que cuello, hombros y ropa ocluyan el límite. Las melenas y trenzas se ocultan parcialmente detrás del cuerpo; no es una simulación dinámica de pelo.
- La vista retrato aplica transformación a coordenadas del cuerpo, pero dibuja la cabeza desde el archivo nativo original (sin crear primero una miniatura). La composición de cuerpo entero usa las mismas coordenadas y recorta únicamente el lienzo transparente lateral. Consultar `app.js` para referencia exacta.
- Cache de materiales por variante + paletas + forma ocular; no recomponer toda la imagen por frame; invalidar ante cambios. Persistir IDs, no texturas. En Godot puede portarse mediante CPU cacheada o shaders con espacio de color coherente. Comparar resultado real contra las muestras.

## Perfil cosmético v3 propuesto
```json
{"appearance_profile":{"version":3,"clan_id":"portos","sex":"female","hair_style":"punk","hair_color":"copper","eye_color":"sky","skin_color":"dark","eye_shape":"almond"}}
```
El HTML exporta ese objeto para revisión. No asumir que es la estructura de guardado vigente del juego. Mapear campos sobre identidad existente y validar compatibilidad; no efectuar migración destructiva ni reemplazar presets V1/V2 sin autorización. Si el perfil anterior no describe forma ocular, la V3 puede usar el valor sugerido al migrar con autorización. No alterar otros datos de partida. La decisión B de modificación durante el curso debe ajustarse a la especificación acordada, no incorporar costes/limitaciones nuevos.

## Criterios de aceptación
- Ejecutar regresiones del proyecto. Verificar los 14 clanes y las mismas opciones para todos. Probar defaults Aldaleon/Portos/Vessa y su modificación. No incluir Hire ni Auguste.
- Probar ambos modelos, seis peinados, paletas completas y tres formas de ojo. Cambiar una sola opción debe conservar las otras. Comprobar tonos oscuros y claros, manos, cuello, iris, bordes y pelo. Confirmar no aparece morado.
- Revisión visual interactiva en Godot: relación de aspecto, proporción, nitidez, posición de rostro/cuerpo en escenario, legibilidad de botones, ausencia de barras y recortes accidentales, teclado y ratón. Comprobar ambas vistas y todas las opciones en pantalla completa.
- No dar por aprobada la estética automáticamente con pruebas headless. No eliminar el piloto anterior hasta aprobación explícita. Registrar PASS/FAIL/NOT RUN en PROGRESS.md e IMPLEMENTATION_STATUS.md.
