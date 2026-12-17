extends Node

signal locale_changed(locale: String)

const CONFIG_PATH := "user://settings.cfg"
const DEFAULT_LOCALE := "es"
const SUPPORTED_LOCALES := ["es", "en"]
const TRANSLATIONS := {
	"en": {
		"Mañana": "Morning",
		"Mediodía": "Midday",
		"Tarde": "Afternoon",
		"Noche": "Evening",
		"Jornada %d · %s": "Day %d · %s",
		"Visitas: %d / %d": "Visits: %d / %d",
		"Primero debería encontrar una pista para ordenar los símbolos.": "I should find a clue to order the symbols first.",
		"Las runas ya han quedado alineadas.": "The runes are already aligned.",
		"La luz se apaga. El orden era incorrecto; debo empezar de nuevo.": "The light goes out. That order was wrong; I have to start again.",
		"Las tres runas brillan. El mecanismo de la puerta ya está preparado.": "All three runes glow. The door mechanism is ready.",
		"La runa responde. Todavía falta otra.": "The rune responds. One more to go.",
		"Estoy en el dormitorio de la Academia. La puerta junto a Peludo parece cerrada.": "I'm in the Academy dormitory. The door beside Peludo looks locked.",
		"La Sala de Herbolaria está abierta. La planta luminosa parece reaccionar a mi presencia.": "The Herbology Room is open. The glowing plant seems to react to my presence.",
		"Ya tengo la llave.": "I already have the key.",
		"Una llave ornamentada. Podría abrir la puerta de la sala contigua.": "An ornate key. It might open the door to the next room.",
		"Necesito encontrar la llave antes de probar la puerta.": "I need to find the key before trying the door.",
		"La llave encaja, pero el mecanismo de las runas sigue bloqueado.": "The key fits, but the rune mechanism is still locked.",
		"La llave está lista. Selecciónala en el inventario para abrir la puerta.": "The key is ready. Select it in the inventory to open the door.",
		"Ese objeto no sirve para la cerradura.": "That object won't work in the lock.",
		"La llave gira un poco, pero las runas aún no están alineadas.": "The key turns a little, but the runes aren't aligned yet.",
		"La llave gira. La puerta de la Sala de Herbolaria se abre.": "The key turns. The door to the Herbology Room opens.",
		"No necesito esa llave; la puerta es el verdadero problema.": "I don't need that key; the door is the real problem.",
		"La planta sigue brillando suavemente.": "The plant continues to glow softly.",
		"La planta responde a las runas y florece. El primer acertijo de la Academia está resuelto.": "The plant responds to the runes and blooms. The Academy's first puzzle is solved.",
		"La nota dice: Sol, Hoja, Luna. Un error reiniciará el mecanismo.": "The note says: Sun, Leaf, Moon. A mistake will reset the mechanism.",
		"¡Ey! Las runas de la puerta llevan siglos sin que nadie las ordene.": "Hey! No one has put the door runes in order for centuries.",
		"¿Qué significan las runas?": "What do the runes mean?",
		"¿Cómo se abre la puerta?": "How do I open the door?",
		"¿Y tú quién eres?": "And who are you?",
		"Hasta luego.": "See you later.",
		"Prueba primero el Sol, después la Hoja y al final la Luna. Si fallas, el mecanismo se reinicia.": "Try the Sun first, then the Leaf, and finally the Moon. If you get it wrong, the mechanism resets.",
		"La llave está sobre la mesa. La cerradura solo obedecerá cuando las tres runas estén en orden.": "The key is on the table. The lock will only open when the three runes are in order.",
		"Me llaman Peludo. Vigilo este dormitorio y procuro que nadie toque las plantas sin permiso.": "They call me Peludo. I watch over this dormitory and make sure no one touches the plants without permission.",
		"Fondo provisional del dormitorio": "Temporary dormitory background",
		"Fondo provisional de la Sala de Herbolaria": "Temporary Herbology Room background",
		"Planta decorativa provisional": "Temporary decorative plant",
		"Llave ornamentada": "Ornate key",
		"Llave Herbolaria": "Herbology Key",
		"Libro con una pista sobre las runas": "Book with a clue about the runes",
		"Runa del sol": "Sun rune",
		"Runa de la hoja": "Leaf rune",
		"Runa de la luna": "Moon rune",
		"Puerta cerrada hacia la Sala de Herbolaria": "Locked door to the Herbology Room",
		"Planta luminosa": "Glowing plant",
		"Planta luminosa de la Academia": "Glowing Academy plant",
		"Protagonista provisional": "Temporary protagonist",
		"Volver al Dormitorio de la Academia": "Return to the Academy Dormitory",
		"Escala de profundidad": "Depth scale",
		"Peludo": "Peludo",
		"Ya no queda una visita disponible.": "No visits remain today.",
		"Ese destino no existe en el mapa de esta fase.": "That destination is not on this chapter's map.",
		"La Herbolaria sigue cerrada. Resuelve el mecanismo del dormitorio.": "The Herbology Room is still locked. Solve the dormitory mechanism.",
		"Ya has agotado las tres visitas de hoy. Descansa para continuar.": "You've used all three visits today. Rest to continue.",
		"Espera a que termine el viaje actual.": "Wait for the current trip to finish.",
		"No se puede iniciar un viaje durante otra transición.": "You can't start a trip during another transition.",
		"No se pudo cargar el destino «%s».": "Couldn't load destination \"%s\".",
		"El viaje a «%s» no llegó a completarse.": "The trip to \"%s\" didn't complete.",
		"No se puede cambiar de sala durante otra transición.": "You can't change rooms during another transition.",
		"No queda una visita disponible para llegar a ese lugar.": "No visits remain to travel to that location.",
		"El cambio de sala a «%s» no llegó a completarse.": "The room change to \"%s\" didn't complete.",
		"No se puede descansar durante un viaje.": "You can't rest while travelling.",
		"Completa las tres visitas antes de cerrar el día.": "Complete all three visits before ending the day.",
		"No se puede descansar durante otra transición.": "You can't rest during another transition.",
		"No se pudo cargar el Dormitorio para cerrar la jornada.": "Couldn't load the Dormitory to end the day.",
		"No se pudo regresar al Dormitorio para cerrar la jornada.": "Couldn't return to the Dormitory to end the day.",
		"Language": "Language",
		"Map": "Map",
		"Rest": "Rest",
		"Close map": "Close",
		"Dormitorio": "Dormitory",
		"Sala de Herbolaria": "Herbology Room"
	},
	"es": {
		"Open": "Abrir",
		"Pick Up": "Recoger",
		"Push": "Empujar",
		"Close": "Cerrar",
		"Look At": "Mirar",
		"Pull": "Tirar",
		"Give": "Dar",
		"Talk To": "Hablar con",
		"Use": "Usar",
		"Walk To": "Caminar a",
		"Walk to": "Caminar a",
		"Pick up": "Recoger",
		"Look at": "Mirar",
		"Talk to": "Hablar con",
		"on": "sobre",
		"to": "a",
		"Can't open that": "No puedo abrir eso.",
		"Not picking that up": "No voy a recoger eso.",
		"I don't want to push that": "No quiero empujar eso.",
		"Can't close that": "No puedo cerrar eso.",
		"I have nothing to say about that": "No tengo nada que decir sobre eso.",
		"I don't want to pull that": "No quiero tirar de eso.",
		"What?": "¿Qué?",
		"Emmmm...": "Ehhh...",
		"I don't want to do that": "No quiero hacer eso.",
		"Game saved": "Partida guardada",
		"Game loaded": "Partida cargada",
		"Choose a slot to save the game": "Elige una ranura para guardar la partida",
		"Choose the slot to load": "Elige la ranura que quieres cargar",
		"Cancel": "Cancelar",
		"Are you sure you want to quit?": "¿Seguro que quieres salir?",
		"Nothing to show yet": "Aún no hay nada que mostrar",
		"slot 1": "Ranura 1",
		"slot 2": "Ranura 2",
		"slot 3": "Ranura 3",
		"slot 4": "Ranura 4",
		"Settings": "Ajustes",
		"Show hover text centered": "Mostrar texto centrado",
		"Classic sentence": "Frase clásica",
		"Save": "Guardar",
		"Load": "Cargar",
		"History": "Historial",
		"Quit game": "Salir del juego",
		"Resume game": "Volver al juego",
		"OK": "Aceptar",
		"Language": "Idioma",
		"Map": "Mapa",
		"Rest": "Descansar",
		"Close map": "Cerrar",
		"Dormitorio": "Dormitorio",
		"Sala de Herbolaria": "Sala de Herbolaria"
	}
}

var current_locale := DEFAULT_LOCALE
var _config := ConfigFile.new()


func _ready() -> void:
	_register_translations()

	var error := _config.load(CONFIG_PATH)
	if error != OK and error != ERR_FILE_NOT_FOUND:
		push_error("Could not load language settings: %s" % error_string(error))

	var saved_locale: Variant = _config.get_value("language", "locale", DEFAULT_LOCALE)
	if typeof(saved_locale) != TYPE_STRING or not SUPPORTED_LOCALES.has(saved_locale):
		push_warning("Unsupported saved language; using Spanish.")
		saved_locale = DEFAULT_LOCALE

	_apply_locale(saved_locale)


func set_locale(locale: String) -> void:
	if not SUPPORTED_LOCALES.has(locale):
		push_error("Unsupported language locale: " + locale)
		return

	_apply_locale(locale)
	_config.set_value("language", "locale", locale)
	var error := _config.save(CONFIG_PATH)
	if error != OK:
		push_error("Could not save language settings: %s" % error_string(error))


func register_csv_translations(path: String, description: String) -> bool:
	if not FileAccess.file_exists(path):
		push_error("%s localization CSV is missing: %s" % [description, path])
		return false
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		push_error(
			"Could not open %s localization CSV: %s"
			% [description, error_string(FileAccess.get_open_error())]
		)
		return false
	var header := file.get_csv_line()
	if header.size() < 3 or header[0] != "keys" or header[1] != "es" or header[2] != "en":
		push_error("%s localization CSV must have keys, es and en columns." % description)
		file.close()
		return false

	var translations := {"es": Translation.new(), "en": Translation.new()}
	translations["es"].locale = "es"
	translations["en"].locale = "en"
	var seen_keys: Dictionary = {}
	var line_number := 1
	while not file.eof_reached():
		line_number += 1
		var row := file.get_csv_line()
		if row.is_empty() or row.size() == 1 and row[0].is_empty():
			continue
		if row.size() != 3 or row[0].is_empty():
			push_error("%s localization CSV has an invalid row at line %d." % [description, line_number])
			file.close()
			return false
		if seen_keys.has(row[0]):
			push_error("%s localization CSV has duplicate key: %s" % [description, row[0]])
			file.close()
			return false
		seen_keys[row[0]] = true
		if not row[1].is_empty():
			translations["es"].add_message(row[0], row[1])
		if not row[2].is_empty():
			translations["en"].add_message(row[0], row[2])
	file.close()

	TranslationServer.add_translation(translations["es"])
	TranslationServer.add_translation(translations["en"])
	return true


func _apply_locale(locale: String) -> void:
	current_locale = locale
	TranslationServer.set_locale(locale)
	locale_changed.emit(locale)


func _register_translations() -> void:
	for locale in TRANSLATIONS:
		var translation := Translation.new()
		translation.locale = locale
		var messages: Dictionary = TRANSLATIONS[locale]
		if locale == "es":
			messages = {}
			for source in TRANSLATIONS["en"]:
				messages[source] = source
			messages.merge(TRANSLATIONS["es"], true)
		for source in messages:
			translation.add_message(source, messages[source])
		TranslationServer.add_translation(translation)
