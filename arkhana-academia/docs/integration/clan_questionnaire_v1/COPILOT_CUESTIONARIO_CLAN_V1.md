# ARKHANA: La Academia — Año I
## UI-CREATE · Cuestionario de afinidad de clan V1

**Estado:** propuesta de diseño y contenido para aprobación del autor. Implementar cuando el autor autorice. El juego permanece como única fuente de verdad de las reglas; este paquete no contiene mecánicas oficiales de creación ni una prueba psicométrica.

## 1. Objetivo y fuentes
El sistema mixto de elección aprobado permite elegir directamente cualquiera de los 14 clanes jugables o responder un cuestionario opcional. El resultado orienta al jugador, pero nunca asigna el clan de forma obligatoria. Se basa en las descripciones del catálogo previamente definido para el selector directo (ARKHANA_SELECCION_CLAN_V1/clans_catalog.json), que referenciaba las páginas de Notion **Clanes** y **Resumen de Clanes**. Las 14 situaciones propuestas no son nuevos episodios canónicos ni tareas del calendario académico. No se asignará clan por sexo, tez, apariencia, nivel de dificultad, atributos, fase lunar, corrupción ni resultado de examen.

Revisar el índice de contexto, GDD V3, decisiones sobre creación de personaje y navegación, PROGRESS.md, IMPLEMENTATION_STATUS.md y el catálogo realmente integrado en el repositorio. Reconciliar IDs estables sin crear una segunda fuente de verdad:
- Clásicos: Phalantas, Helena, Kali, Irio, Orfeo, Alauri, Vessa.
- Elementales: Aldaleon, Brisea, Portos, Dominari.
- Natura: Vendhimia, Firan.
- Oscuro: Orestes.
- No seleccionar ni puntuar Hire, Auguste, Chronos o Sentimiento, de acuerdo con el catálogo de 14 clanes previamente definido.

Orestes se orienta hacia la investigación, curiosidad por lo desconocido y estudio, **no** hacia crueldad, corrupción o maldad. Los resultados no definen moralidad, personalidad definitiva ni reputación.

## 2. Flujo de usuario
1. Desde el paso Clan elegir «Realizar cuestionario». Mantener el borrador de Identidad (nombre, sexo, dificultad y demás campos existentes). No tocar un clan confirmado hasta que el jugador confirme otro.
2. Mostrar introducción integrada: no hay respuestas correctas, elegir la opción que mejor represente tu manera de actuar. 14 preguntas hipotéticas situadas en Kizo, con cuatro alternativas cada una. Una pregunta por pantalla. Indicador de progreso «Pregunta X de 14».
3. Orden fijo de preguntas. Barajar las cuatro opciones una sola vez por intento mediante Fisher-Yates y un RNG local al cuestionario, independiente del RNG de gameplay; registrar IDs en el estado temporal. No volver a barajar al retroceder, cambiar idioma o recrear el control.
4. Cada respuesta es una elección única. Habilitar Siguiente solo si está seleccionada. No autoavanzar. Anterior permite revisar y sustituir la respuesta; no acumular puntuación duplicada. La última pregunta ofrece «Ver afinidades». No permitir cálculo con respuestas ausentes o inválidas.
5. Conservar origen y borrador al volver dentro del flujo; mantener orden y respuestas si el jugador vuelve desde el selector directo sin confirmar. Ofrecer salida «Elegir clan directamente» y, desde resultados, «Ver los 14 clanes». La selección directa permanece intacta. Repetir cuestionario requiere confirmar que solo se descartan las respuestas de este intento. Mostrar confirmación si se abandona una sesión no conservable; no guardar partida.
6. Resultados: mostrar las 3 mayores afinidades (incluidos todos los empates en tercera posición) y destacar todos los clanes que empatan en puntuación máxima con exactamente el mismo tratamiento. Mostrar nombres, alias, breve razón localizada (basada en estas respuestas) y, usando el catálogo real, sus rasgos. No mostrar porcentaje de compatibilidad ni presentar números como una medición científica. No ocultar clanes empatados por orden alfabético. Si hacen falta más tarjetas, usar scroll/contenedor adaptativo.
7. Al pulsar una tarjeta, mostrar información de ese clan y permitir confirmar. Reutilizar, cuando sea posible, el mismo detalle del catálogo directo con diseños aprobados, ambas indumentarias y la variante de tez correspondiente al sexo y clan inspeccionado. Mostrar las imágenes ya integradas; no inventar arte, reglas ni rutas productivas. El jugador puede elegir cualquier clan elegible, incluso uno no recomendado.
8. Confirmar únicamente actualiza el ID del clan en el borrador, usando el contrato existente y continúa por el mismo flujo al paso Aspecto si está habilitado. Si Aspecto no tiene implementación validada, mantener el estado de selección y comunicar el bloqueo sin inventar una pantalla definitiva. No aplicar efectos reglamentarios, no crear perfil final ni escribir un guardado. Volver a Clan nunca modifica automáticamente la elección confirmada.
9. El cuestionario no consume tiempo, no pertenece a una clase, no da XP, no modifica PC ni altera estadísticas de juego. Es una herramienta de orientación del creador de personaje.

## 3. Puntuación determinista
Leer `clan_questionnaire.json`. IDs únicos para preguntas y respuestas; cada opción contiene exactamente dos entradas de peso: **+2** a una afinidad principal y **+1** a una complementaria. Los pesos nunca aparecen antes de responder, ni hay un «mejor» clan. Cada clan tiene cuatro apariciones principales y cuatro complementarias, en ocho preguntas distintas. Exposición máxima por clan: **12** puntos. Cada intento completo reparte **42** puntos entre los 14 clanes. No sumar puntos al entrar en una pantalla; recomputar desde las respuestas por ID cada vez que se solicita el resultado.

Pseudocódigo independiente del motor:
```
validar catálogo y 14 respuestas (cada ID pertenece a su pregunta)
puntos = {id_de_clan_elegible: 0}
para cada pregunta:
    opcion = respuesta_selecta_por_id
    para (clan_id, peso) de opcion.weights:
        puntos[clan_id] += peso
ordenados = ordenar por puntos DESC, id ASC solo para presentación estable
corte = puntos del tercer clan
recomendados = todos los clanes con puntos >= corte
primeros = todos los clanes con puntos == máximo
```
No usar el ID/orden alfabético para desempatar o elegir automáticamente. El orden alfabético interno solo mantiene presentación estable para empates. No añadir preferencias mecánicas por dificultad, identidad o estado anterior. El motor de juego debe excluir IDs no autorizados aun si el JSON ha sido alterado. Ante datos inválidos, informar/registrar un error y permitir selección directa; no continuar con resultados parciales ni fallar con un guardado generado.

El reparto 4+4 es equilibrio estructural, no garantiza igualdad de resultados para personas reales; los pesos son una propuesta editorial del autor. Si se cambian preguntas, pesos o número de opciones, repetir las pruebas y revisar el equilibrio. `questionnaire_engine.js` es un algoritmo de referencia ejecutable en Node para pruebas, no código de producción de Godot. Reimplementar de manera idiomática en GDScript o adaptar el servicio existente.

## 4. Localización, vista y recursos
- `clan_questionnaire.json`: definiciones versionadas, pesos y textos ES/EN. Es el banco de preguntas de referencia de esta propuesta. Al integrar, usar los IDs, pesos y claves derivadas; no guardar traducciones duplicadas en lógica.
- `clan_questionnaire_strings.csv`: claves únicas `CLAN_QUIZ_*` para importar/reconciliar en la localización vigente. Usar placeholders {current}, {total}, {clan} con el sistema de traducción real. Editables. No codificar español ni inglés en el controlador.
- `ARKHANA_CUESTIONARIO_CLAN_V1.html`: referencia autónoma, abre sin servidor y sin fuentes en Internet. Vista de preguntas, resultados, catálogo compacto, confirmación y cambio de elección dentro de la demo. No modificar por sí sola el proyecto ni guardados. Sus datos y recursos de presentación están embebidos; el HTML es una instantánea, no se actualiza al cambiar el JSON/CSV. La demo no tiene flujo de creación de personaje definitivo. No emular todas las funciones del catálogo de Godot.
- Reutilizar fondo de salón ya aprobado, tipografía Cormorant Garamond, oro, azul marino/pizarra, texto crema y animación ambiental existente. No introducir colores morados en ropa, telas, rasgos u ojos. Mantener el ajuste de movimiento y la interfaz existente. No incrustar HTML ni un navegador en Godot.
- Controles nativos de Godot, accesibles con ratón, teclado y mando si está implementado. Foco visible; Enter/Espacio seleccionan según controles; Escape vuelve conservando respuestas; navegación consistente. Tarjetas de respuestas de tamaño suficiente, textos multilínea sin truncar en ES/EN. Mantener resoluciones existentes y pantalla completa. Nada de marcas de prototipo ni texto de prueba en pantalla de juego.
- Incluir las traducciones de cualquier diálogo de confirmación que se añada y utilizar el tema existente.

## 5. Alcance y criterios de aceptación
- Abrir cuestionario desde la opción ya implementada; conservar método directo.
- Cada clan elegible puede recibir recomendación y elegirse. Todos los excluidos quedan fuera del resultado y del selector. No convertir la afinidad en obligación.
- Verificar 4+4 exposiciones por clan, 14 preguntas y 56 alternativas, 42 puntos repartidos por intento, máximo 12 por clan.
- Responder, retroceder, cambiar respuesta, avanzar, cambiar ES/EN y verificar que no se altera el orden ni se pierden selecciones. Validar entradas no válidas e intento incompleto.
- Forzar pruebas de empate en primer puesto y en límite de tercera plaza; ningún clan empatado desaparece. El jugador puede elegir un clan fuera del top. Probar cancelar/reiniciar y volver a método directo sin perder nombre, sexo o dificultad.
- Comprobar correctamente los recursos de indumentaria y tez ya existentes en el selector; no volver a generar los del catálogo.
- Probar visualmente en Godot a 1280×720 y 1920×1080, ventana y pantalla completa; navegar con teclado, ratón, comprobar cambios de idioma, textos largos, lista de todos los empatados y movimiento reducido.
- Ejecutar todas las pruebas existentes de UI-CREATE/UI0/UI-DEATH/P0 y nuevas pruebas de cálculo. Los ficheros de pruebas de este paquete son pruebas de referencia Node, no pruebas en Godot. No declarar aceptación visual si no puede verificarse.
- Actualizar PROGRESS.md, IMPLEMENTATION_STATUS.md y el índice de contexto; registrar propuesta, decisión de autor y resultados reales. No cambiar las 100 decisiones previas ni sustituir reglas oficiales. No tocar el addon Popochiu, el calendario, el combate, el guardado ni flujos ajenos.
- La ficha de características, la personalización física avanzada y el contrato de generación reglamentaria son las siguientes fases. No implementarlas en este cambio.

## 6. Instalación de la entrega
Descomprimir en `docs/integration/clan_questionnaire_v1/` dentro del proyecto arkhana-academia. La carpeta staging contiene `.gdignore`: no copiar ese archivo a recursos productivos. Reutilizar carpetas, escenas, localización y servicios reales; importar únicamente datos de cuestionario y traducciones necesarias. No dejar recursos productivos bajo la carpeta ignorada. La maqueta, JS y pruebas Node pueden permanecer en documentación. No instalar nuevas dependencias para realizar la integración.
