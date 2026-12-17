# @popochiu-docs-ignore-class
@tool
extends PopochiuDialog


#region Virtual ####################################################################################
func _on_start() -> void:
	await C.Peludo.say(tr("¡Ey! Las runas de la puerta llevan siglos sin que nadie las ordene."))


func _on_build_options(existing_options: Array[PopochiuDialogOption]) -> Array[PopochiuDialogOption]:
	existing_options.append_array([
		create_option("ASK_RUNES", {"text": tr("¿Qué significan las runas?")}),
		create_option("ASK_DOOR", {"text": tr("¿Cómo se abre la puerta?")}),
		create_option("ASK_PELUDO", {"text": tr("¿Y tú quién eres?")}),
		create_option("GOODBYE", {"text": tr("Hasta luego.")})
	])
	return existing_options


func _option_selected(opt: PopochiuDialogOption) -> void:
	match opt.id:
		"ASK_RUNES":
			await D.say_selected()
			Globals.rune_clue_seen = true
			await C.Peludo.say(tr("Prueba primero el Sol, después la Hoja y al final la Luna. Si fallas, el mecanismo se reinicia."))
		"ASK_DOOR":
			await D.say_selected()
			await C.Peludo.say(tr("La llave está sobre la mesa. La cerradura solo obedecerá cuando las tres runas estén en orden."))
		"ASK_PELUDO":
			await D.say_selected()
			await C.Peludo.say(tr("Me llaman Peludo. Vigilo este dormitorio y procuro que nadie toque las plantas sin permiso."))
		"GOODBYE":
			await D.say_selected()
			stop()
			return

	_show_options()
	# Or remove this _option_selected function entirely and instead define
	# functions named after your options. 
	# For example with options "Option1", "DogJoke", "Surprise":
	#   func _on_option_option_1(opt): called when user picks "Option1"
	#   func _on_option_dog_joke(opt): called when user picks "DogJoke"
	#   func _on_option_surprise(opt): called when user picks "Surprise"


# Return a Dictionary of custom data to save for this PopochiuDialog.
# The Dictionary must contain only JSON-supported types: bool, int, float, String.
func _on_save() -> Dictionary:
	return {}


# Called when the game is loaded.
# The `data` Dictionary should match the structure returned by `_on_save()`.
func _on_load(data: Dictionary) -> void:
	prints(data)


#endregion
