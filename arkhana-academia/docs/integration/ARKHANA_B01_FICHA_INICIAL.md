# ARKHANA · B01 · Ficha inicial del personaje

## Encargo para Copilot en modo agente

Implementa y prueba este bloque en arkhana-academia. Termina tras B01. Es una ampliación de la creación actual, independiente de VS1. Revisa AGENTS.md, Git, el índice de contexto y el código relevante. Respeta los cambios locales, el addon y los proyectos vecinos. No repitas la auditoría general. No necesitas la guía V1 para este bloque.

## Aclaraciones de diseño

- D026 sigue vigente. La asistencia ordinaria a clase es voluntaria y faltar puede tener consecuencias. Las convocatorias oficiales de grupo realizadas por el tutor son obligatorias salvo impedimento justificado. Añade esta precisión junto a la referencia de continuidad V2 en el índice para evitar que «oficial» se aplique a todas las clases.
- El baúl personal tiene capacidad ilimitada. Su ubicación exacta queda pendiente. No modificar el dormitorio.
- Mantén separados el cuestionario de clan existente y la futura prueba de Actitudes. El reglamento y las tablas serán necesarios al calcular la ficha. No los deduzcas de novelas o prototipos.

## Comportamiento que hay que entregar

1. Localiza la acción Continuar de Aspecto modular V2 en el flujo de creación actual. Sustituye el aviso de Ficha pendiente por la cuarta etapa funcional, tanto tras elección directa como tras cuestionario de clan. Conserva las validaciones anteriores.
2. Usa el borrador en memoria como fuente única. Al abrir la Ficha muestra el estado confirmado y los últimos retoques de Aspecto. Al volver, restaura exactamente las selecciones. Si la navegación actual lo requiere, conserva el estado antes de desmontar la vista. No generes variantes nuevas al entrar, volver o cambiar de idioma.
3. No confundas volver con cambiar de clan. Conserva por ahora la política existente de reinicio de aspecto al confirmar un clan distinto. Confirmar el mismo identificador no debe borrar cambios. Tras un cambio real, comprueba que la Ficha refleja el nuevo clan, su emblema y el aspecto vigente. Conserva el intento y la ruta del cuestionario según el flujo existente.
4. En Ficha, Volver regresa a Aspecto. Respeta los atajos y el foco de navegación existentes, también al pulsar Escape si ya equivale a volver. La Ficha es el último paso disponible. No ofrecer una acción ficticia para terminar la creación. No iniciar P0, guardar en disco, crear perfiles ni alterar partidas.

## Composición propuesta para este bloque

Conservar la cabecera, el fondo, la jerarquía, los márgenes y la pestaña Ficha activa. Reutilizar la estética azul oscuro, oro y crema, Cormorant y el sistema de ayudas. No añadir marcas de prototipo, paneles vacíos, números simulados ni etiquetas técnicas.

| Zona | Contenido |
|---|---|
| Izquierda superior | Nombre destacado, modelo elegido, dificultad y clan confirmado con su emblema existente. |
| Izquierda inferior | Peinado, color del cabello cuando corresponda, forma y color de ojos y tez. Usar nombres localizados del catálogo. |
| Derecha | Retrato modular del personaje con las mismas capas, máscaras, anclajes y colores de Aspecto. Reutilizar el componente existente. |
| Pie | Volver a Aspecto. Mantener el foco visible y el botón accesible. |

El resumen es de solo lectura. No mostrar el color de pelo de un modelo calvo si no tiene aplicación visual. No modificar los datos al ocultar un campo. Evitar recortar el retrato o solapar textos largos. Usar los recursos actuales, sin retocar shader, máscaras, ilustraciones ni tipografía global. Mantener la regla cromática del Muro.

Textos editables ES/EN mediante GameLocale y los catálogos existentes. Ejemplos de claves visibles si faltan traducciones equivalentes

| ES | EN |
|---|---|
| Ficha | Character sheet |
| Identidad | Identity |
| Aspecto | Appearance |
| Volver a Aspecto | Back to Appearance |

## Pruebas y aceptación

Añade cobertura a los runners actuales o un runner específico según tests/README.md. Comprueba los valores reales del borrador y la vista, además de la transición de pantalla.

- Ruta directa con un aspecto distinto al predeterminado. Abre Ficha, vuelve, confirma el mismo clan y comprueba que se mantienen nombre, dificultad y cada rasgo.
- Ruta por cuestionario. Confirma la recomendación y prueba también elegir otro clan mediante el catálogo. Comprueba que se usa el clan finalmente elegido. Volver no reinicia el intento.
- Cambia un solo rasgo después de volver. Al entrar de nuevo debe actualizarse únicamente ese dato y su representación. Repite con cambio real de clan y verifica la política anterior.
- Comprueba ambos modelos, calvo, cresta punk, tez clara y oscura, y los nombres más largos admitidos. Cambiar idioma no modifica el personaje. No presentar códigos internos, valores nulos ni textos mezclados.
- Ejecuta las regresiones pertinentes de creación, cuestionario y Aspecto modular, además de la nueva cobertura. Verifica encuadre y legibilidad en 1280×720, 1920×1080 y pantalla completa con render real si está disponible. Si no puedes, indica qué queda sin comprobar. Una ejecución headless solo acredita las comprobaciones realizadas.
- Confirma que no se genera una partida ni se inicia P0. Separa problemas nuevos de avisos de cierre ya registrados.

Actualiza los informes de estado y progreso según el proyecto. Devuelve un resumen breve de cambios, archivos, pruebas con resultado real, pendientes y cómo abrir la Ficha con F5. Adjunta una captura si la has podido obtener. No hagas commits ni avances a características, ventajas, habilidades, Actitudes o cálculos de reglamento.
