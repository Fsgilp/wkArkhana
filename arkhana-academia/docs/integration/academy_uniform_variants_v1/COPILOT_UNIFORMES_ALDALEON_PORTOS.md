# ARKHANA — Variantes del uniforme académico por clan (V1)

## Contexto vinculante
- La decisión de vestimenta C sigue vigente: uniforme académico común y vestimenta propia del clan en expediciones.
- El autor especificó que la tez del protagonista debe conservar la identidad física del clan aun cuando vista el uniforme común: Aldaleon, morena oscura de apariencia latina; Portos, igual o más oscura. No asignar modificadores de juego por color de piel.
- Mantener la regla cromática de Arkhana: nada de morado en ropa, telas, ojos o rasgos ordinarios.
- Este paquete aporta cuatro vistas de personaje completo, PNG RGBA, 768×1024 cada una. No son capas de piel editables ni sprites de movimiento. Se generaron a partir del atlas académico original y los diseños de referencia de ambos clanes. Pueden tener pequeñas diferencias de dibujo y posición; comprobar el resultado visualmente.

## Recursos
Consultar `uniform_skin_previews.json` (rutas relativas a este paquete).
- `assets/academy_uniforms/aldaleon_boy_academy.png`
- `assets/academy_uniforms/aldaleon_girl_academy.png`
- `assets/academy_uniforms/portos_boy_academy.png`
- `assets/academy_uniforms/portos_girl_academy.png`

## Integración
1. Leer `CLAN_ASSETS_PENDING.md`, documentación vigente y estado de UI-CREATE; revisar el catálogo real, IDs de clan, sexo y mecanismo de previsualización. Este paquete se descomprime en una carpeta de integración (contiene .gdignore para que Godot no importe los recursos de staging).
2. Copiar solamente los cuatro PNG a la carpeta de recursos productivos que ya utiliza el proyecto para las vistas de personaje. No sustituir el atlas común ni los recursos de clan. No copiar .gdignore a la carpeta productiva. Usar rutas res:// verificadas y el catálogo de recursos ya existente. El JSON es un mapa de intercambio: adaptar sus claves al contrato real sin duplicar la fuente de verdad.
3. Cuando la vista esté en uniforme académico, resolver imagen a partir del clan cuya vista se está inspeccionando (o del clan confirmado, según la etapa) y del sexo del borrador. Para Aldaleon y Portos utilizar la variante correspondiente. Para los demás clanes conservar exactamente el comportamiento ya implementado. El atlas común sirve como fallback únicamente donde no haya variante definida.
4. Si la vista está en ropa de clan/expedición, mantener todos los diseños de expedición existentes. Cambiar de ropa solo altera la vista, nunca el clan, sexo, ni atributos del personaje. Refrescar al cambiar clan inspeccionado, confirmar clan, cambiar sexo desde Identidad, cambiar vista de ropa o regresar a la pantalla. No reiniciar el borrador existente.
5. Conservar la escala, anclaje, posición de pies, proporciones y transparencia visual del original; usar el modo de ajuste ya existente sin distorsionar. PNG individuales no se deben tratar como atlas de dos celdas. Si se requiere ajustar posición de preview, hacerlo con el layout, no regenerando arte ni tintando texturas.
6. No aplicar modulate/self_modulate de tez a la ilustración entera: alteraría el azul marino, oro, cabello y botas. No inventar máscaras de piel o recursos. No cambiar UI0, UI-DEATH, P0, Popochiu, guardado, reglas ni el calendario. Mantener textos y localización editables.

## Criterios de aceptación
- Aldaleon chico/chica: tez morena oscura en uniforme académico, con piel consistente en cara, cuello y manos.
- Portos chico/chica: tez marrón más oscura, sin modificar el color del uniforme.
- Alternar uniforme académico y vestimenta de clan: cargar el recurso correcto y conservar identidad. Cambiar de clan en catálogo antes de confirmar: vista correcta sin confirmar automáticamente. Volver de la sección Clan a Identidad y modificar sexo: vista nueva sin perder nombre, dificultad o selección.
- Probar al menos un clan no afectado y confirmar que su vista no cambia.
- Verificar 1280×720 y 1920×1080, transparencia, ausencia de bordes y recortes, alineación y conservación de navegación. Si existe personalización de tez adicional, respetar su contrato; si entra en conflicto con el canon, documentarlo sin inventar reglas.
- Ejecutar las regresiones disponibles; registrar resultados reales en PROGRESS.md e IMPLEMENTATION_STATUS.md; actualizar CLAN_ASSETS_PENDING.md distinguiendo cuatro PNG entregados de integración aprobada. No declarar aceptación visual de Godot si no se ha realizado.
- Las futuras capas de personalización y animaciones permanecen pendientes; este paquete no las implementa.
