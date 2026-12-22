extends SceneTree

var _failures := 0
var _menu: Control
var _menu_layer: CanvasLayer
var _temp_paths: Array[String] = []


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	await process_frame
	var scene := load("res://game/gui/main_menu/main_menu.tscn") as PackedScene
	if not _expect(scene != null, "Native Godot main menu scene loads"):
		_finish()
		return
	_menu_layer = scene.instantiate() as CanvasLayer
	if not _expect(_menu_layer != null, "Main menu is isolated in a screen-space CanvasLayer"):
		_finish()
		return
	root.add_child(_menu_layer)
	_menu = _menu_layer.get_node("MainMenu") as Control
	await process_frame
	var viewport_size := _menu.get_viewport_rect().size
	var menu_background := _menu.find_child("AcademyBackground", true, false) as Control
	var full_rect_background := (
		menu_background != null
		and menu_background.position.is_zero_approx()
		and menu_background.size.is_equal_approx(viewport_size)
	)
	if not _expect(
		_menu_layer.layer > 15
		and _menu.size.is_equal_approx(viewport_size)
		and full_rect_background,
		"Screen-space menu and approved background cover the viewport above Popochiu's camera layers"
	):
		_finish()
		return
	var popochiu_gui: Control = root.get_node("G").gui
	root.get_node("G").show_interface()
	if not _expect(
		not popochiu_gui.visible,
		"Popochiu gameplay GUI stays hidden if startup room requests it while the menu is active"
	):
		_finish()
		return
	if not _expect(
		menu_background != null and _menu.find_child("BrandLogo", true, false) != null,
		"Approved background and transparent logo are used by the menu"
	):
		_finish()
		return
	var buttons: Dictionary = _menu.get("_buttons_by_key")
	if not _expect(buttons.size() == 6, "All six main-menu actions are built"):
		_finish()
		return
	var initial_locale := TranslationServer.get_locale()
	TranslationServer.set_locale("es")
	_menu.call("_localize", "es")
	var spanish_new_game: Button = buttons["MENU_NEW_GAME"]
	var spanish_label := spanish_new_game.text == "Nueva partida"
	TranslationServer.set_locale("en")
	_menu.call("_localize", "en")
	var english_label := spanish_new_game.text == "New game"
	TranslationServer.set_locale(initial_locale)
	_menu.call("_localize", initial_locale)
	if not _expect(spanish_label and english_label, "Menu action labels switch using runtime CSV translations"):
		_finish()
		return

	var spanish_import := load(
		"res://assets/ui/main_menu/data/menu_strings.es.translation"
	) as Translation
	var english_import := load(
		"res://assets/ui/main_menu/data/menu_strings.en.translation"
	) as Translation
	if not _expect(
		spanish_import != null
		and english_import != null
		and spanish_import.get_message("MENU_NEW_GAME") == "Nueva partida"
		and english_import.get_message("MENU_NEW_GAME") == "New game",
		"Godot imports the authored CSV into native es/en Translation resources"
	):
		_finish()
		return

	if not await _test_menu_views():
		_finish()
		return

	if not _test_editable_csv_content() or not _test_editable_credits_content():
		_finish()
		return

	var characters: Node = root.get_node("C")
	var schedule: Node = root.get_node("DailySchedule")
	var engine: Node = root.get_node("E")
	var rooms: Node = root.get_node("R")
	var character_id: String = characters.player.script_name
	var valid_save := {
		"player": {"room": "Dormitorio", "id": character_id},
		"globals": {
			"custom_data": {
				"daily_schedule": {
					"schema_version": schedule.get("SCHEMA_VERSION")
				}
			}
		}
	}
	var incompatible_save := valid_save.duplicate(true)
	incompatible_save["globals"]["custom_data"]["daily_schedule"]["schema_version"] = 999
	var accepts_current: bool = bool(_menu.call("_is_compatible_save", valid_save))
	var rejects_future: bool = not bool(
		_menu.call("_is_compatible_save", incompatible_save)
	)
	var rejects_malformed: bool = not bool(
		_menu.call("_is_compatible_save", {"player": []})
	)
	if not _expect(
		accepts_current and rejects_future and rejects_malformed,
		"Continue/load compatibility check validates Popochiu room, player and schedule schema"
	):
		_finish()
		return

	if not _expect(
		ResourceLoader.exists("res://game/rooms/dormitorio/room_dormitorio.tscn"),
		"Original P0 Dormitorio entry remains available"
	):
		_finish()
		return

	current_scene = _menu_layer
	root.get_node("MenuLauncher").launch_new_game()
	for _frame in 600:
		if engine.in_room and is_instance_valid(rooms.current):
			break
		await process_frame
	if not _expect(
		engine.in_room
		and is_instance_valid(rooms.current)
		and rooms.current.script_name == "Dormitorio"
		and schedule.visits_used == 0
		and popochiu_gui.visible,
		"Direct P0 launcher restores the game GUI and does not charge a visit"
	):
		_finish()
		return
	_finish()


func _test_menu_views() -> bool:
	if not await _test_confirmation_layout():
		return false
	_menu.call("_open_view", "options")
	await process_frame
	var dialog_panel := _menu.find_child("MenuDialogPanel", true, false) as Control
	var viewport_rect := Rect2(Vector2.ZERO, _menu.get_viewport_rect().size)
	var options_title := _contains_label_text(
		_menu, str(_menu.call("_csv_text", "OPTIONS_TITLE"))
	)
	var option_controls: Array[Node] = _menu.find_children("*", "OptionButton", true, false)
	var options_footer: VBoxContainer = _menu.get("_dialog_footer")
	if not _expect(
		viewport_rect.encloses(dialog_panel.get_global_rect())
		and options_title
		and option_controls.size() == 2
		and options_footer.get_child_count() == 1,
		"Responsive dialog stays inside the viewport and keeps its primary action fixed"
	):
		return false
	_menu.call("_open_view", "credits")
	await process_frame
	var credits_name := _contains_label_text(_menu, "Fernando Gil")
	var third_party_name := _contains_label_text(_menu, "The Cormorant Project Authors")
	if not _expect(
		credits_name and third_party_name,
		"Credits view reads contributor and typeface attribution from JSON"
	):
		return false
	var license_button: Button
	for node in _menu.find_children("*", "Button", true, false):
		var candidate := node as Button
		if candidate.text == str(_menu.call("_csv_text", "MENU_LICENSE")):
			license_button = candidate
			break
	if license_button == null:
		_expect(false, "Credits expose the bundled typeface license")
		return false
	license_button.emit_signal("pressed")
	await process_frame
	await process_frame
	var dialog_scroll: ScrollContainer = _menu.get("_dialog_scroll")
	var license_text := _find_rich_text(_menu, "SIL OPEN FONT LICENSE")
	var back_button: Button
	for node in _menu.find_children("*", "Button", true, false):
		var candidate := node as Button
		if candidate.text == str(_menu.call("_csv_text", "MENU_BACK")):
			back_button = candidate
			break
	var license_scrollable := (
		license_text != null
		and dialog_scroll.get_v_scroll_bar().max_value
			> dialog_scroll.get_v_scroll_bar().page
	)
	var back_visible: bool = (
		back_button != null
		and back_button.get_parent() == _menu.get("_dialog_footer")
		and dialog_panel.get_global_rect().encloses(back_button.get_global_rect())
	)
	if not _expect(
		license_scrollable and back_visible,
		"License text scrolls while its Back action remains visible in the fixed footer"
	):
		return false
	var wheel_down := InputEventMouseButton.new()
	wheel_down.button_index = MOUSE_BUTTON_WHEEL_DOWN
	wheel_down.pressed = true
	wheel_down.position = dialog_scroll.get_global_rect().get_center()
	_menu.call("_input", wheel_down)
	await process_frame
	if not _expect(
		dialog_scroll.scroll_vertical > 0,
		"Mouse-wheel input over the license text scrolls the dialog"
	):
		return false
	var wheel_position := dialog_scroll.scroll_vertical
	var page_down := InputEventKey.new()
	page_down.keycode = KEY_PAGEDOWN
	page_down.pressed = true
	_menu.call("_input", page_down)
	var page_scrolled := dialog_scroll.scroll_vertical > wheel_position
	var page_up := InputEventKey.new()
	page_up.keycode = KEY_PAGEUP
	page_up.pressed = true
	_menu.call("_input", page_up)
	var returned_up := dialog_scroll.scroll_vertical <= wheel_position
	var end_key := InputEventKey.new()
	end_key.keycode = KEY_END
	end_key.pressed = true
	_menu.call("_input", end_key)
	var scrollbar := dialog_scroll.get_v_scroll_bar()
	var reached_end := dialog_scroll.scroll_vertical == int(scrollbar.max_value - scrollbar.page)
	var home_key := InputEventKey.new()
	home_key.keycode = KEY_HOME
	home_key.pressed = true
	_menu.call("_input", home_key)
	var returned_home := dialog_scroll.scroll_vertical == 0
	if not _expect(page_scrolled, "Page Down scrolls the active modal"):
		return false
	if not _expect(returned_up, "Page Up scrolls back toward the start"):
		return false
	if not _expect(reached_end and returned_home, "End and Home reach the modal's end and start"):
		return false
	dialog_scroll.scroll_vertical = int(
		dialog_scroll.get_v_scroll_bar().max_value
		- dialog_scroll.get_v_scroll_bar().page
	)
	await process_frame
	var back_stays_visible := back_button.is_visible_in_tree()
	if not _expect(back_stays_visible, "Scrolling the license does not scroll away its Back action"):
		return false
	back_button.emit_signal("pressed")
	await process_frame
	if not _expect(
		_menu.get("_current_view") == "credits",
		"License Back returns to credits"
	):
		return false
	var escape := InputEventKey.new()
	escape.keycode = KEY_ESCAPE
	escape.pressed = true
	_menu.call("_open_view", "license")
	await process_frame
	_menu.call("_input", escape)
	await process_frame
	if not _expect(
		_menu.get("_current_view") == "credits",
		"Escape from the license returns to credits"
	):
		return false
	_menu.call("_input", escape)
	await process_frame
	if not _expect(
		_menu.get("_current_view") == "" and not (_menu.get("_overlay") as Control).visible,
		"Escape closes a modal window even when a text control had focus"
	):
		return false
	return true


func _test_confirmation_layout() -> bool:
	var original_size := root.size
	var original_content_size := root.content_scale_size
	var original_locale := TranslationServer.get_locale()
	for viewport_size in [Vector2i(1920, 1080), Vector2i(1280, 720), Vector2i(800, 600)]:
		root.size = viewport_size
		root.content_scale_size = viewport_size
		await process_frame
		for locale in ["es", "en"]:
			TranslationServer.set_locale(locale)
			for action in ["new_game", "exit"]:
				_menu.call("_open_view", "options")
				await process_frame
				_menu.call("_show_confirmation", action)
				await process_frame
				await process_frame
				var panel := _menu.find_child("MenuDialogPanel", true, false) as Control
				var footer: VBoxContainer = _menu.get("_dialog_footer")
				var row := footer.get_child(0) as HBoxContainer
				if not _expect(row != null and row.get_child_count() == 2, "Confirmation has two actions in one row"):
					return false
				var cancel := row.get_child(0) as Button
				var confirm := row.get_child(1) as Button
				var cancel_rect := cancel.get_global_rect()
				var confirm_rect := confirm.get_global_rect()
				var view_rect := Rect2(Vector2.ZERO, _menu.get_viewport_rect().size)
				var warning_visible := true
				if action == "new_game":
					var content: VBoxContainer = _menu.get("_dialog_content")
					var warning := content.get_child(0) as Label
					warning_visible = panel.get_global_rect().encloses(warning.get_global_rect())
				var expected_method := "_confirm_new_game" if action == "new_game" else "_confirm_exit"
				var connected := false
				for connection in confirm.pressed.get_connections():
					if connection.callable.get_method() == expected_method:
						connected = true
				if not _expect(
					cancel.text == str(_menu.call("_csv_text", "MENU_CANCEL"))
					and confirm.text == str(_menu.call("_csv_text", "MENU_CONFIRM"))
					and view_rect.size.is_equal_approx(Vector2(viewport_size))
					and view_rect.encloses(panel.get_global_rect())
					and panel.get_global_rect().encloses(cancel_rect)
					and panel.get_global_rect().encloses(confirm_rect)
					and warning_visible
					and panel.get_global_rect().get_center().distance_to(view_rect.get_center()) <= 1.0
					and panel.get_global_rect().size.y < view_rect.size.y * 0.5
					and is_equal_approx(cancel_rect.position.y, confirm_rect.position.y)
					and absf(cancel_rect.size.x - confirm_rect.size.x) <= 1.0
					and confirm_rect.position.x - cancel_rect.end.x <= 12.1 * panel.scale.x
					and confirm_rect.position.x >= cancel_rect.end.x
					and connected,
					"Confirmation actions are adjacent, localized and inside a compact dialog (%s, %s, %s)" % [viewport_size, locale, action]
				):
					return false
				cancel.emit_signal("pressed")
				if not _expect(
					_menu.get("_current_view") == "" and not (_menu.get("_overlay") as Control).visible,
					"Cancel closes the confirmation without starting an action"
				):
					return false
	root.size = original_size
	root.content_scale_size = original_content_size
	TranslationServer.set_locale(original_locale)
	await process_frame
	return true


func _contains_label_text(parent: Node, expected: String) -> bool:
	for node in parent.find_children("*", "Label", true, false):
		if (node as Label).text.contains(expected):
			return true
	return false


func _contains_rich_text(parent: Node, expected: String) -> bool:
	return _find_rich_text(parent, expected) != null


func _find_rich_text(parent: Node, expected: String) -> RichTextLabel:
	for node in parent.find_children("*", "RichTextLabel", true, false):
		var label := node as RichTextLabel
		if label.text.contains(expected):
			return label
	return null


func _test_editable_csv_content() -> bool:
	var path := "user://ui0_menu_strings_test.csv"
	_temp_paths.append(path)
	var file := FileAccess.open(path, FileAccess.WRITE)
	if not _expect(file != null, "Can create isolated localization fixture"):
		return false
	file.store_string("keys,es,en\nMENU_UI0_PROBE,Texto editable,Editable text\n")
	file.close()
	_menu.call("_load_menu_translations", path)
	var initial_locale := TranslationServer.get_locale()
	TranslationServer.set_locale("es")
	var spanish := TranslationServer.translate("MENU_UI0_PROBE") == "Texto editable"
	TranslationServer.set_locale("en")
	var english := TranslationServer.translate("MENU_UI0_PROBE") == "Editable text"
	TranslationServer.set_locale(initial_locale)
	return _expect(spanish and english, "Menu CSV parser registers author-editable Spanish/English strings")


func _test_editable_credits_content() -> bool:
	var path := "user://ui0_credits_test.json"
	_temp_paths.append(path)
	var file := FileAccess.open(path, FileAccess.WRITE)
	if not _expect(file != null, "Can create isolated credits fixture"):
		return false
	file.store_string(
		JSON.stringify({
			"schema_version": 1,
			"sections": [
				{
					"id": "ui0_test",
					"heading_key": "CREDITS_WORLD",
					"entries": [{"name": "Editable contributor", "role_key": "CREDITS_DEVELOPMENT"}]
				},
				{"id": "empty", "heading_key": "CREDITS_ART", "entries": []}
			],
			"third_party": []
		})
	)
	file.close()
	var catalog: Dictionary = _menu.call("_load_credit_catalog", path)
	var sections: Array = catalog.get("sections", [])
	var parsed_entry: Dictionary = sections[0].get("entries", [{}])[0] if not sections.is_empty() else {}
	return _expect(
		sections.size() == 1
		and parsed_entry.get("name", "") == "Editable contributor"
		and parsed_entry.get("role_key", "") == "CREDITS_DEVELOPMENT",
		"Credits JSON entries and localized role keys are loaded while empty sections are hidden"
	)


func _expect(condition: bool, description: String) -> bool:
	if condition:
		print("[PASS] " + description)
	else:
		push_error("[FAIL] " + description)
		_failures += 1
	return condition


func _finish() -> void:
	for path in _temp_paths:
		if FileAccess.file_exists(path):
			var error := DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
			if error != OK:
				push_error("Could not remove temporary UI0 test file: " + path)
				_failures += 1
	if is_instance_valid(_menu_layer):
		_menu_layer.queue_free()
	elif is_instance_valid(_menu):
		_menu.queue_free()
	await process_frame
	print("MENU_UI0_REGRESSION=%s" % ("PASS" if _failures == 0 else "FAIL"))
	quit(0 if _failures == 0 else 1)
