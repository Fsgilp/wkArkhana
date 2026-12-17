# @popochiu-docs-ignore-class
extends "res://addons/popochiu/engine/objects/gui/templates/9_verb_high_res/9_verb_high_res_gui.gd"

@onready var _history_popup: PopochiuPopup = %HistoryPopup
@onready var _quit_popup: PopochiuPopup = %"9VerbQuitPopup"


func _ready() -> void:
	super()
	GameLocale.locale_changed.connect(_refresh_popup_titles)
	_refresh_popup_titles(GameLocale.current_locale)


func _refresh_popup_titles(_locale: String) -> void:
	_history_popup.title = tr("History")
	_quit_popup.title = tr("Quit game")
	for command in [
		"Open", "Pick Up", "Push", "Close", "Look At", "Pull", "Give", "Talk To", "Use"
	]:
		_set_text(_9_verb_panel, command, command)

	var settings_texts := {
		"ClassicSentence": "Classic sentence",
		"LanguageLabel": "Language",
		"Save": "Save",
		"Load": "Load",
		"History": "History",
		"Quit": "Quit game",
		"Cancel": "Resume game",
		"Ok": "OK"
	}
	for control in settings_texts:
		_set_text(settings_popup, control, settings_texts[control])

	_set_text(_quit_popup, "Question", "Are you sure you want to quit?")
	_set_text(_quit_popup, "Ok", "OK")
	_set_text(_quit_popup, "Cancel", "Cancel")
	_set_text(history_popup, "Empty", "Nothing to show yet")
	_set_text(save_and_load_popup, "Ok", "OK")
	_set_text(save_and_load_popup, "Cancel", "Cancel")
	for index in range(1, 5):
		_set_text(save_and_load_popup, "BtnSlot%d" % index, "slot %d" % index)


func _set_text(root: Node, node_name: String, source: String) -> void:
	var node := root.find_child(node_name, true, false)
	if node is Label or node is Button:
		node.text = tr(source)


#region Virtual ####################################################################################
# Called when the GUI is blocked and should not handle input events.
func _on_blocked(props := { blocking = true }) -> void:
	super(props)


# Called when the GUI is unblocked and can handle input events again.
func _on_unblocked() -> void:
	super()


# Called to hide the GUI.
func _on_hidden() -> void:
	super()


# Called to show the GUI.
func _on_shown() -> void:
	super()


# Called when `G.show_system_text()` is triggered.
# `super()` shows `msg` in the SystemText component. Override or extend if needed.
func _on_system_text_shown(msg: String) -> void:
	super(msg)


# Called when the player closes the SystemText component (for example by
# clicking the screen anywhere).
func _on_system_text_hidden() -> void:
	super()


# Called when the mouse enters (hovers) a `clickable`.
func _on_mouse_entered_clickable(clickable: PopochiuClickable) -> void:
	if PopochiuUtils.g.is_blocked:
		return

	PopochiuUtils.cursor.show_cursor(PopochiuUtils.cursor.get_type_name(clickable.cursor))
	if clickable.get("suggested_command"):
		_9_verb_panel.highlight_command(clickable.suggested_command)
	if PopochiuUtils.i.active:
		_show_command_on(PopochiuUtils.i.active.description, clickable.description)
	else:
		PopochiuUtils.g.show_hover_text(tr(clickable.description))


# Called when the mouse exits a `clickable`.
func _on_mouse_exited_clickable(clickable: PopochiuClickable) -> void:
	super(clickable)


# Called when the mouse enters (hovers) an `inventory_item`.
func _on_mouse_entered_inventory_item(inventory_item: PopochiuInventoryItem) -> void:
	if PopochiuUtils.e.current_command == NineVerbCommands.Commands.WALK_TO:
		_return_to_walk_to = true
		PopochiuUtils.e.current_command = NineVerbCommands.Commands.USE
	_9_verb_panel.highlight_command(NineVerbCommands.Commands.LOOK_AT)
	PopochiuUtils.cursor.show_cursor()
	if PopochiuUtils.i.active:
		_show_command_on(PopochiuUtils.i.active.description, inventory_item.description)
	else:
		PopochiuUtils.g.show_hover_text(tr(inventory_item.description))


# Called when the mouse exits an `inventory_item`.
func _on_mouse_exited_inventory_item(inventory_item: PopochiuInventoryItem) -> void:
	super(inventory_item)


# Called when a dialog line is spoken by a `PopochiuCharacter` (i.e. when
# `PopochiuCharacter.say()` is called).
func _on_dialog_line_started() -> void:
	super()


# Called when a dialog line finishes (for example after the player clicks the
# screen to dismiss it).
func _on_dialog_line_finished() -> void:
	super()


# Called when a `dialog` starts (after calling `PopochiuDialog.start()`).
func _on_dialog_started(dialog: PopochiuDialog) -> void:
	super(dialog)


# Called when a `dialog` finishes (after calling `PopochiuDialog.stop()`).
func _on_dialog_finished(dialog: PopochiuDialog) -> void:
	super(dialog)


# Called when an inventory `item` is selected (for example, by clicking it).
func _on_inventory_item_selected(item: PopochiuInventoryItem) -> void:
	if not item:
		PopochiuUtils.e.current_command = NineVerbCommands.Commands.WALK_TO
		PopochiuUtils.g.show_hover_text()
	else:
		_show_command_on(item.description)


# Called by `PopochiuCursor` to get the name of the cursor texture to show.
func _get_cursor_name() -> String:
	return super()


func _on_game_saved() -> void:
	PopochiuUtils.g.show_system_text(tr("Game saved"))


func _show_command_on(item_1_name: String, item_2_name := "") -> void:
	var preposition := tr("on")
	if PopochiuUtils.e.current_command == NineVerbCommands.Commands.GIVE:
		preposition = tr("to")
	PopochiuUtils.g.show_hover_text("%s %s %s %s", [
		tr(PopochiuUtils.e.get_current_command_name()),
		tr(item_1_name),
		preposition,
		tr(item_2_name)
	])


#endregion
