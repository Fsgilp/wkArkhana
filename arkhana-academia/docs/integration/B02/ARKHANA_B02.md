# ARKHANA · B02 · Generación de características

## Encargo para Copilot

Tras verificar que B01 permite ir de Aspecto a Ficha y volver sin perder el borrador, implementa exclusivamente las seis características iniciales dentro de Ficha. Si B01 todavía falta, informa de la dependencia antes de cambiar su interfaz. Revisa AGENTS.md, Git, el índice y el código actual. Conserva el flujo modular V2, ambas rutas de clan, el resto del trabajo local y Popochiu. No iniciar VS1, la partida ni un guardado. No instalar nada.

Esta carpeta contiene fuentes de referencia y un .gdignore para mantenerlas fuera de la importación de Godot. Copia o adapta el módulo a game/systems/ y el runner a tests/ según convenciones. Cambia preload a la ruta res:// efectiva. No quites el .gdignore ni dependas en ejecución de docs. Reutiliza el catálogo de clanes. Mapea IDs existentes a claves del módulo de manera explícita si difieren. No dupliques tablas en la interfaz.

## Fuentes de Notion consultadas el 22 de diciembre de 2026

- [Capítulo 2](https://app.notion.com/p/53311da0869f488084030357d3d67470) y [Creación de personaje](https://app.notion.com/p/6f7eb80cf3384d51bdfe774a7ac8922f). Apartados Características, Personajes Experimentados y Características mínimas.
- [Ejemplo de creación](https://app.notion.com/p/2adffd3facc980adaa6dc15a64c8e1a7), pasos 2 y 3. Dezlagar combina las dos opciones. Es una graduada de 17 años. No trasladar su profesión ni sus bonificaciones a los alumnos.
- [Clanes](https://app.notion.com/p/e4c31faed66d4d489d36fb761afc4a4b) y [Resumen de Clanes](https://app.notion.com/p/2adffd3facc98071a0cafa571598e4f3). Solo se aplican los modificadores de las seis características de los 14 clanes jugables. Sin modificador por edad y sin efectos de dificultad inventados. Las páginas no acreditan un número de versión global.

## Reglas y adaptación de interfaz

Un control para una serie o tres series y una casilla independiente para repetir unos permiten las cuatro combinaciones. No son niveles de dificultad. Propuesta inicial de interfaz con una serie y repetición desactivada.

| Series | Repetir unos | Tiradas y asignación |
|---|---|---|
| Una | No | Seis sumas de 3D6 en orden fijo |
| Una | Sí | Igual, relanzando únicamente cada dado que dé 1 hasta que cambie |
| Tres | No | 18 sumas de 3D6, elegir un grupo completo y distribuirlo libremente |
| Tres | Sí | Mismo reparto, repitiendo unos en cada dado |

Con una serie se toma el orden del capítulo como criterio de implementación. Las sumas originales van de 3 a 18 o de 6 a 18 al repetir unos. Con tres series no mezclar filas. Identificar resultados por índice, ya que las sumas pueden coincidir. Registrar cada dado y sus reintentos para la ayuda desplegable. Los relanzamientos son individuales e independientes. Si el proveedor de dados falla, no confirmar resultados parciales.

| Código | Característica | Clanes con ajuste de Base |
|---|---|---|
| FUE | Fuerza | Aldaleon +10, Dominari e Irio −5 |
| AGI | Agilidad | Brisea +10, Portos y Alauri −5 |
| CON | Constitución | Portos +10, Vessa −5 |
| INT | Inteligencia | Dominari +10, Orfeo −5 |
| ITC | Intuición | Aldaleon y Phalantas −5 |
| PRE | Presencia | Brisea y Helena −5 |

Vendhimia, Firan, Orestes y Kali no ajustan estas seis características. Sus otros efectos quedan fuera de B02. El −20 de Kali afecta a la reserva máxima inicial de Arkhana. No restarlo de una característica. No habilitar Hire, Auguste, Chronos ni Sentimiento.

Calcular Base provisional = máximo(1, suma asignada + ajuste del clan). Final inicial = 2 × Base. No limitar la Base a 18 después de modificadores. El reglamento cita expresamente el mínimo ante Desventajas y prohíbe valores nulos o negativos. Aplicar también el suelo de 1 a penalizaciones de clan es la interpretación adoptada para B02. Conservar tirada y ajuste originales para que B03 pueda resolver el orden de futuros efectos. Tras la creación, las modificaciones suelen afectar a Final salvo excepción explícita.

## Interacción propuesta y estado

1. Desde el resumen de Ficha, abrir Características. Mostrar dos controles de método, ayuda previa y Generar. Usar Cormorant y la interfaz azul, oro y crema. Textos ES/EN editables y sin etiquetas internas.
2. Generar solo por acción explícita. Usar un generador local de Godot e inyectar una función que devuelva enteros de 1 a 6. No reiniciar el azar por dado. Con tres series mostrar filas comparables, seleccionar una y asignar por clic o teclado. Permitir intercambiar valores sin depender de arrastre. Mostrar qué posiciones quedan libres.
3. Mostrar seis filas con Tirada, Clan, Base y Final inicial. Ayudas de significado y desglose. No mezclar INT e ITC aunque los ejemplos usen otro orden. Mantener el retrato existente donde quepa. Evitar solapamientos a 1280×720 y 1920×1080.
4. Guardar método, series, historial, índice elegido y asignación en el borrador en memoria. Confirmar solo cuando haya seis valores válidos. Volver a Ficha y poder revisar. No ofrecer tiradas ilimitadas. El reglamento consultado no fija la política de regeneración voluntaria. Para esta primera integración, conservar las tiradas del borrador y no añadir un botón de repetir todo.
5. Volver atrás, cambiar idioma o retocar Aspecto no vuelven a tirar. Si cambia el clan, recalcular desde las tiradas con el nuevo ajuste una sola vez, respetando la política de Aspecto de B01. Las operaciones de consulta no consumen visitas ni conceden experiencia. No calcular aún profesión, PC, ventajas, habilidades, Actitudes, Vida o Aguante.

## Aceptación

El runner aislado usa datos inyectados. El caso de Dezlagar comprueba el reparto de sumas preestablecidas. No presupone que los tres dados de cada suma se hayan publicado. Para probar sin proyecto, desde una copia temporal de los dos scripts en la misma carpeta ejecutar godot --headless --script test_attributes.gd. El proveedor de dados con 128 unos seguidos se trata como entrada defectuosa de forma defensiva. No es una regla del juego.

En el proyecto, ejecutar con Godot 4.7 el runner adaptado, las pruebas existentes de B01, creación, cuestionario de clan y Aspecto. Añadir comprobaciones de ida y vuelta por ambas rutas, cambios de idioma, confirmación incompleta y cambio de clan sin nuevos dados. Revisar visualmente en ventana y pantalla completa con render real si está disponible. Indicar lo no ejecutado. Actualizar índice e informes sin reescribir historial. Entregar archivos, resultados y pasos de prueba manual. Detenerse al terminar B02.
