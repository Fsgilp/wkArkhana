extends Node

var _popup: PopupMenu
var _cursor: CanvasLayer
var _cursor_was_visible := false
var _mouse_mode := Input.MOUSE_MODE_VISIBLE


func watch(popup: PopupMenu) -> void:
	popup.about_to_popup.connect(_open.bind(popup))
	popup.popup_hide.connect(_close.bind(popup))
	popup.tree_exiting.connect(_close.bind(popup))


func _open(popup: PopupMenu) -> void:
	if _popup == popup:
		return
	_restore()
	_popup = popup
	_cursor = PopochiuUtils.cursor
	_cursor_was_visible = _cursor.visible
	_mouse_mode = Input.get_mouse_mode()
	_cursor.visible = false
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)


func _close(popup: PopupMenu) -> void:
	if _popup == popup:
		_restore()


func close_active() -> void:
	if is_instance_valid(_popup):
		_popup.hide()
	_restore()


func _restore() -> void:
	if _popup == null:
		return
	Input.set_mouse_mode(_mouse_mode)
	if is_instance_valid(_cursor):
		_cursor.visible = _cursor_was_visible
	_popup = null
	_cursor = null


func _exit_tree() -> void:
	close_active()
