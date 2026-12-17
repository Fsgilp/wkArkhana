# @popochiu-docs-ignore-class
@tool
extends PopochiuHotspot
# You can use `E.queue([])` in any of the methods in this script to trigger a sequence of events.
# Use `await E.queue([])` to pause execution until the sequence completes.


#region Virtual ####################################################################################
# When the hotspot is clicked
func _on_click() -> void:
	await C.player.walk_to_clicked()
	if Globals.door_unlocked:
		if not await DailySchedule.enter_internal_room("Herbolaria"):
			await C.player.say(DailySchedule.last_error)
	elif I.LlaveHerbolaria.quantity_owned == 0:
		await C.player.say(tr("Necesito encontrar la llave antes de probar la puerta."))
	elif not Globals.runes_solved:
		await C.player.say(tr("La llave encaja, pero el mecanismo de las runas sigue bloqueado."))
	else:
		await C.player.say(tr("La llave está lista. Selecciónala en el inventario para abrir la puerta."))


# Called when the hotspot is double-clicked
func _on_double_click() -> void:
	# Replace the call to E.command_fallback() with your own logic.
	PopochiuUtils.e.command_fallback()
	# Example: on an exit hotspot you could instantly change rooms instead of waiting for the player
	# to walk there.
#	await R.current = R.NewRoom


# When the hotspot is right clicked
func _on_right_click() -> void:
	# Replace the call to E.command_fallback() with your own logic.
	PopochiuUtils.e.command_fallback()
	# Example: make the player face this hotspot and say a line:
#	await C.player.face_clicked()
#	await C.player.say("A window")


# Called when the hotspot is middle clicked
func _on_middle_click() -> void:
	# Replace the call to E.command_fallback() with your own logic.
	PopochiuUtils.e.command_fallback()


# Called when the hotspot is clicked and there is an inventory item selected
func _on_item_used(_item: PopochiuInventoryItem) -> void:
	await C.player.walk_to_clicked()
	if _item != I.LlaveHerbolaria:
		await C.player.say(tr("Ese objeto no sirve para la cerradura."))
		return
	if not Globals.runes_solved:
		await C.player.say(tr("La llave gira un poco, pero las runas aún no están alineadas."))
		return

	if not DailySchedule.can_enter_internal_room("Herbolaria", true):
		await C.player.say(tr("No queda una visita disponible para llegar a ese lugar."))
		return

	Globals.door_unlocked = true
	await I.LlaveHerbolaria.remove()
	await C.player.say(tr("La llave gira. La puerta de la Sala de Herbolaria se abre."))
	if not await DailySchedule.enter_internal_room("Herbolaria"):
		Globals.door_unlocked = false
		await I.LlaveHerbolaria.add()
		await C.player.say(DailySchedule.last_error)


# Called when the hotspot starts moving
func _on_movement_started() -> void:
	pass


# Called when the hotspot stops moving
func _on_movement_ended() -> void:
	pass


#endregion

#region Public #####################################################################################
# Add functions here that are triggered by GUI commands.
#
# If you name the functions following the `on_<command_id>` pattern, they will be automatically
# called when the corresponding command is triggered in the GUI.
#
# For example, if your GUI provides a `look_at` command you could add:
#
#func on_look_at() -> void:
#	pass
#
# This function will be called whenever the `look_at` command is triggered in the GUI while this
# hotspot is the target.
# This keeps the code way more tidy and organized with GUIs with many different commands,
# as opposed to having a single `match` statement in the general-use methods.


#endregion
