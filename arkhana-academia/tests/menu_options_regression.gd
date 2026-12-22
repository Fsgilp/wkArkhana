extends SceneTree

const SCENE := "res://game/gui/main_menu/main_menu.tscn"
var failures := 0


func _initialize() -> void:
	create_timer(60).timeout.connect(func() -> void: push_error("Options regression timed out."); quit(1))
	_run.call_deferred()


func check(ok: bool, message: String) -> void:
	if not ok:
		failures += 1
		push_error("[FAIL] " + message)


func _cursor_roundtrip(option: OptionButton) -> void:
	var cursor := root.get_node("Cursor") as CanvasLayer
	var mode := Input.get_mouse_mode()
	var visible := cursor.visible
	option.show_popup()
	await process_frame
	check(option.get_popup().visible and Input.get_mouse_mode() == Input.MOUSE_MODE_VISIBLE and not cursor.visible, option.name + " exposes the system cursor")
	option.get_popup().hide()
	await process_frame
	check(Input.get_mouse_mode() == mode and cursor.visible == visible, option.name + " restores the previous cursor")


func _click(control: Control) -> void:
	var event := InputEventMouseButton.new()
	event.position = control.get_global_rect().get_center()
	event.button_index = MOUSE_BUTTON_LEFT
	event.pressed = true
	root.push_input(event, true)
	event = event.duplicate()
	event.pressed = false
	root.push_input(event, true)
	await process_frame


func _test_main_menu_text(menu: Node, output: String) -> void:
	var original_size := root.size
	var original_scale := root.content_scale_size
	var original_locale := TranslationServer.get_locale()
	root.content_scale_size = Vector2i(1920, 1080)
	for locale in ["es", "en"]:
		TranslationServer.set_locale(locale)
		menu.call("_localize", locale)
		for viewport_size in [Vector2i(1280, 720), Vector2i(1920, 1080)]:
			if DisplayServer.get_name() != "headless":
				DisplayServer.window_set_size(viewport_size)
			root.size = viewport_size
			for frame in 5:
				await process_frame
			var bounds := (menu as Control).get_viewport_rect()
			var column := menu.find_child("MenuColumn", true, false) as Control
			var brand := menu.find_child("Brand", true, false) as Control
			var actions := menu.find_child("MenuActions", true, false) as Control
			check(bounds.encloses(column.get_global_rect()) and brand.get_global_rect().end.y <= actions.get_global_rect().position.y, "Brand and menu fit without overlap %s %s" % [locale, viewport_size])
			for key in ["MENU_NEW_GAME", "MENU_CONTINUE", "MENU_LOAD_GAME", "MENU_OPTIONS", "MENU_CREDITS", "MENU_EXIT"]:
				var button := menu.find_child(key, true, false) as Button
				var font := button.get_theme_font("font") as FontFile
				var physical_font_size := button.get_theme_font_size("font_size") * float(viewport_size.y) / bounds.size.y
				check(font != null and font.multichannel_signed_distance_field and physical_font_size >= 22.0, "%s is large enough and scalable" % key)
				check(bounds.encloses(button.get_global_rect()) and button.size.x >= button.get_combined_minimum_size().x and button.size.y >= button.get_combined_minimum_size().y, "%s fits without clipping" % key)
			if DisplayServer.get_name() != "headless" and not output.is_empty():
				await RenderingServer.frame_post_draw
				check(root.get_texture().get_image().save_png(output.path_join("menu_inicial_%s_%dx%d.png" % [locale, viewport_size.x, viewport_size.y])) == OK, "Main-menu screenshot saved")
	TranslationServer.set_locale(original_locale)
	root.size = original_size
	root.content_scale_size = original_scale
	menu.call("_localize", original_locale)
	await process_frame


func _test_credits(menu: Node, output: String) -> void:
	menu.call("_open_view", "credits")
	for locale in ["es", "en"]:
		TranslationServer.set_locale(locale)
		menu.call("_localize", locale)
		for viewport_size in [Vector2i(1280, 720), Vector2i(1920, 1080)]:
			if DisplayServer.get_name() != "headless":
				DisplayServer.window_set_size(viewport_size)
			root.size = viewport_size
			root.content_scale_size = viewport_size
			for frame in 5:
				await process_frame
			var panel := menu.find_child("MenuDialogPanel", true, false) as Control
			var content: VBoxContainer = menu.get("_dialog_content")
			var scroll: ScrollContainer = menu.get("_dialog_scroll")
			var license := menu.find_child("CreditsLicense", true, false) as Button
			var back := menu.find_child("CreditsBack", true, false) as Button
			var bounds := Rect2(Vector2.ZERO, Vector2(viewport_size))
			var last_text := content.get_child(content.get_child_count() - 1) as Label
			var gap := license.get_global_rect().position.y - last_text.get_global_rect().end.y
			check(bounds.encloses(panel.get_global_rect()) and panel.get_global_rect().encloses(license.get_global_rect()) and panel.get_global_rect().encloses(back.get_global_rect()), "Credits fit %s %s" % [locale, viewport_size])
			check(license.get_parent() == back.get_parent() and license.position.y == back.position.y and license.get_global_rect().end.x < back.get_global_rect().position.x, "Credits actions are adjacent")
			check(scroll.get_global_rect().encloses(last_text.get_global_rect()) and gap >= 0.0 and gap <= 45.0 * panel.scale.y, "Credits text and actions remain close and unclipped")
			check(license.get_theme_stylebox("normal") != license.get_theme_stylebox("hover") and back.get_theme_stylebox("normal") != license.get_theme_stylebox("normal"), "Credits actions have distinct visual states")
			check((last_text.get_theme_font("font") as FontFile).multichannel_signed_distance_field, "Credits text uses a scalable font")
			if DisplayServer.get_name() != "headless" and not output.is_empty():
				await RenderingServer.frame_post_draw
				check(root.get_texture().get_image().save_png(output.path_join("creditos_%s_%dx%d.png" % [locale, viewport_size.x, viewport_size.y])) == OK, "Credits screenshot saved")
	var license := menu.find_child("CreditsLicense", true, false) as Button
	await _click(license)
	check(menu.get("_current_view") == "license", "License button opens license")
	var footer: VBoxContainer = menu.get("_dialog_footer")
	await _click(footer.get_child(0) as Button)
	check(menu.get("_current_view") == "credits", "License Back returns to credits")
	await _click(menu.find_child("CreditsBack", true, false) as Button)
	check(menu.get("_current_view") == "", "Credits Back closes the dialog")

	var original: Dictionary = menu.get("_credits")
	var expanded := original.duplicate(true)
	for index in 12:
		expanded["sections"].append({"heading_key": "CREDITS_WORLD", "entries": [{"name": "Test contributor"}]})
	expanded["third_party"].append(expanded["third_party"][0].duplicate(true))
	menu.set("_credits", expanded)
	menu.call("_open_view", "credits")
	for frame in 5:
		await process_frame
	var scroll: ScrollContainer = menu.get("_dialog_scroll")
	var back := menu.find_child("CreditsBack", true, false) as Button
	check(scroll.get_v_scroll_bar().max_value > scroll.get_v_scroll_bar().page and back.is_visible_in_tree(), "Additional credits scroll with Back fixed")
	var content: VBoxContainer = menu.get("_dialog_content")
	var license_buttons: Array[Button] = []
	for child in content.get_children():
		if child is Button and child.text == menu.call("_csv_text", "MENU_LICENSE"):
			license_buttons.append(child)
	check(license_buttons.size() == 2, "Multiple licenses remain available")
	if license_buttons.size() == 2:
		scroll.scroll_vertical = int(scroll.get_v_scroll_bar().max_value - scroll.get_v_scroll_bar().page)
		await process_frame
		check(scroll.get_global_rect().encloses(license_buttons[1].get_global_rect()), "Last license is reachable by scrolling")
		await _click(license_buttons[1])
		check(menu.get("_current_view") == "license", "An additional license opens")
	menu.set("_credits", original)
	menu.call("_close_view")
	if menu.get("_current_view") == "credits":
		menu.call("_close_view")
	await process_frame


func _test_game_dialogs(menu: Node, output: String) -> void:
	var fixture_paths: Array[String] = []
	if OS.get_environment("ARKHANA_TEST_SAVES") == "isolated":
		for slot in [1, 2]:
			if FileAccess.file_exists("user://save_%d.json" % slot):
				check(false, "Refusing to overwrite an existing save fixture")
				return
		var valid_save := {
			"player": {"room": "Dormitorio", "id": root.get_node("C").player.script_name},
			"description": "Prueba de partida guardada"
		}
		for slot in [1, 2]:
			var path := "user://save_%d.json" % slot
			var file := FileAccess.open(path, FileAccess.WRITE)
			if file == null:
				check(false, "Could not create an isolated save fixture")
				break
			fixture_paths.append(path)
			file.store_string(JSON.stringify(valid_save if slot == 1 else {"player": []}))
			file.close()

	for locale in ["es", "en"]:
		TranslationServer.set_locale(locale)
		menu.call("_localize", locale)
		for viewport_size in [Vector2i(1280, 720), Vector2i(1920, 1080), Vector2i(800, 600)]:
			if DisplayServer.get_name() != "headless":
				DisplayServer.window_set_size(viewport_size)
			root.size = viewport_size
			root.content_scale_size = viewport_size
			menu.call("_show_confirmation", "new_game")
			for frame in 5:
				await process_frame
			var panel := menu.find_child("MenuDialogPanel", true, false) as Control
			var bounds := Rect2(Vector2.ZERO, Vector2(viewport_size))
			var cancel := menu.find_child("ConfirmationCancel", true, false) as Button
			var confirm := menu.find_child("ConfirmationConfirm", true, false) as Button
			var content: VBoxContainer = menu.get("_dialog_content")
			var scroll: ScrollContainer = menu.get("_dialog_scroll")
			var warning := content.get_child(0) as Label
			check(bounds.encloses(panel.get_global_rect()) and panel.get_global_rect().encloses(cancel.get_global_rect()) and panel.get_global_rect().encloses(confirm.get_global_rect()), "New game dialog fits %s %s" % [locale, viewport_size])
			check(scroll.get_global_rect().encloses(warning.get_global_rect()) and warning.get_theme_font_size("font_size") >= 21 and (warning.get_theme_font("font") as FontFile).multichannel_signed_distance_field, "New game warning is legible and unclipped")
			check(cancel.get_theme_stylebox("normal") != confirm.get_theme_stylebox("normal") and cancel.get_theme_stylebox("normal") != cancel.get_theme_stylebox("hover"), "Confirmation buttons have distinct visual states")
			if DisplayServer.get_name() != "headless" and not output.is_empty() and viewport_size != Vector2i(800, 600):
				await RenderingServer.frame_post_draw
				check(root.get_texture().get_image().save_png(output.path_join("nueva_partida_%s_%dx%d.png" % [locale, viewport_size.x, viewport_size.y])) == OK, "New game screenshot saved")
			await _click(cancel)
			check(menu.get("_current_view") == "", "Cancel does not start a game")

			menu.call("_open_view", "load")
			for frame in 5:
				await process_frame
			panel = menu.find_child("MenuDialogPanel", true, false) as Control
			scroll = menu.get("_dialog_scroll")
			var back := menu.find_child("LoadBack", true, false) as Button
			check(bounds.encloses(panel.get_global_rect()) and panel.get_global_rect().encloses(back.get_global_rect()), "Load dialog fits %s %s" % [locale, viewport_size])
			for slot in [1, 2, 3, 4]:
				var button := menu.find_child("SaveSlot%d" % slot, true, false) as Button
				var detail := menu.find_child("SaveDetail%d" % slot, true, false) as Label
				check(button.get_theme_font_size("font_size") >= 24 and detail.get_theme_font_size("font_size") >= 21 and (detail.get_theme_font("font") as FontFile).multichannel_signed_distance_field, "Save slot %d uses readable text" % slot)
				check(button.size.x >= button.get_combined_minimum_size().x and detail.size.x >= detail.get_combined_minimum_size().x and button.get_global_rect().end.x <= detail.get_global_rect().position.x, "Save slot %d is not clipped or overlapping" % slot)
			if fixture_paths.size() == 2:
				var first := menu.find_child("SaveSlot1", true, false) as Button
				var second := menu.find_child("SaveSlot2", true, false) as Button
				var third := menu.find_child("SaveSlot3", true, false) as Button
				var buttons: Dictionary = menu.get("_buttons_by_key")
				check(not first.disabled and second.disabled and third.disabled and not (buttons["MENU_CONTINUE"] as Button).disabled and menu.call("_latest_valid_slot") == 1, "Continue and slot states preserve save validation")
				var loads_slot := false
				for connection in first.pressed.get_connections():
					if connection.callable.get_method() == "_launch_saved_game" and connection.callable.get_bound_arguments() == [1]:
						loads_slot = true
				check(loads_slot, "The valid save button loads its own slot")
			if DisplayServer.get_name() != "headless" and not output.is_empty() and viewport_size != Vector2i(800, 600):
				await RenderingServer.frame_post_draw
				check(root.get_texture().get_image().save_png(output.path_join("cargar_partida_%s_%dx%d.png" % [locale, viewport_size.x, viewport_size.y])) == OK, "Load screenshot saved")
			await _click(back)
			check(menu.get("_current_view") == "", "Back closes the load dialog")
	if fixture_paths.size() == 2:
		var long_save := {
			"player": {"room": "Dormitorio", "id": root.get_node("C").player.script_name},
			"description": "A long save description with several words that must wrap. ".repeat(10)
		}
		var file := FileAccess.open(fixture_paths[0], FileAccess.WRITE)
		if file == null:
			check(false, "Could not update the isolated save fixture")
		else:
			file.store_string(JSON.stringify(long_save))
			file.close()
			menu.call("_open_view", "load")
			for frame in 5:
				await process_frame
			var scroll: ScrollContainer = menu.get("_dialog_scroll")
			var detail := menu.find_child("SaveDetail1", true, false) as Label
			check(detail.get_line_count() > 2 and scroll.get_v_scroll_bar().max_value > scroll.get_v_scroll_bar().page, "Long save descriptions wrap and scroll")
			scroll.scroll_vertical = int(scroll.get_v_scroll_bar().max_value - scroll.get_v_scroll_bar().page)
			await process_frame
			var last_row := menu.find_child("SaveRow4", true, false) as Control
			check(scroll.get_global_rect().encloses(last_row.get_global_rect()), "Last save slot is reachable after a long description")
			menu.call("_close_view")
	for path in fixture_paths:
		check(DirAccess.remove_absolute(ProjectSettings.globalize_path(path)) == OK, "Isolated save fixture removed")
	menu.call("_refresh_saves")


func _run() -> void:
	var output := OS.get_environment("ARKHANA_CAPTURE_DIR")
	await process_frame
	var layer := (load(SCENE) as PackedScene).instantiate()
	root.add_child(layer)
	current_scene = layer
	for frame in 4:
		await process_frame
	var menu := layer.get_node("MainMenu")
	var initial_locale := TranslationServer.get_locale()
	var initial_size := root.size
	var initial_scale := root.content_scale_size
	await _test_main_menu_text(menu, output)
	menu.call("_open_view", "options")
	for locale in ["es", "en"]:
		TranslationServer.set_locale(locale)
		menu.call("_localize", locale)
		for viewport_size in [Vector2i(1280, 720), Vector2i(1920, 1080)]:
			if DisplayServer.get_name() != "headless":
				DisplayServer.window_set_size(viewport_size)
			root.size = viewport_size
			root.content_scale_size = viewport_size
			for frame in 5:
				await process_frame
			var panel := menu.find_child("MenuDialogPanel", true, false) as Control
			var actions := menu.find_child("OptionsActions", true, false) as Control
			var reset := menu.find_child("OptionsReset", true, false) as Button
			var save := menu.find_child("OptionsSave", true, false) as Button
			var bounds := Rect2(Vector2.ZERO, Vector2(viewport_size))
			check(bounds.encloses(panel.get_global_rect()), "Options panel fits %s %s" % [locale, viewport_size])
			check(panel.get_global_rect().encloses(actions.get_global_rect()) and reset.position.y == save.position.y and reset.get_global_rect().end.x < save.get_global_rect().position.x, "Actions are together and fit %s %s" % [locale, viewport_size])
			var last_option := menu.find_child("OptionsAmbience", true, false) as Control
			var action_gap := actions.get_global_rect().position.y - last_option.get_global_rect().end.y
			check(action_gap >= 0.0 and action_gap <= 30.0 * panel.scale.y, "Actions remain close to the options")
			for node_name in ["OptionsFullscreen", "OptionsLanguage", "OptionsMotion", "OptionsAmbience", "OptionsReset", "OptionsSave"]:
				var control := menu.find_child(node_name, true, false) as Control
				check(panel.get_global_rect().encloses(control.get_global_rect()) and control.size.x >= control.get_combined_minimum_size().x and control.size.y >= control.get_combined_minimum_size().y, "%s fits %s %s" % [node_name, locale, viewport_size])
				if node_name in ["OptionsFullscreen", "OptionsLanguage", "OptionsMotion", "OptionsAmbience"]:
					var label := control.get_parent().get_child(0) as Label
					var scroll: ScrollContainer = menu.get("_dialog_scroll")
					check(scroll.get_global_rect().encloses(control.get_global_rect()) and label.get_global_rect().end.x <= control.get_global_rect().position.x, "%s row is not clipped or overlapping" % node_name)
					check((label.get_theme_font("font") as FontFile).multichannel_signed_distance_field, "%s label uses a scalable font" % node_name)
			check(reset.get_theme_stylebox("normal") != reset.get_theme_stylebox("hover") and save.get_theme_stylebox("normal") != reset.get_theme_stylebox("normal"), "Actions have distinct visual states")
			if DisplayServer.get_name() != "headless" and not output.is_empty():
				await RenderingServer.frame_post_draw
				check(root.get_texture().get_image().save_png(output.path_join("opciones_%s_%dx%d.png" % [locale, viewport_size.x, viewport_size.y])) == OK, "Options screenshot saved")
	var language := menu.find_child("OptionsLanguage", true, false) as OptionButton
	var ambience := menu.find_child("OptionsAmbience", true, false) as OptionButton
	var fullscreen := menu.find_child("OptionsFullscreen", true, false) as CheckButton
	var motion := menu.find_child("OptionsMotion", true, false) as CheckButton
	check(fullscreen.get_theme_icon("checked") != fullscreen.get_theme_icon("unchecked") and motion.get_theme_icon("checked") != motion.get_theme_icon("unchecked"), "Switches distinguish on and off")
	check(language.get_popup().get_theme_icon("radio_checked") != language.get_popup().get_theme_icon("radio_unchecked"), "Dropdown selection is distinct")
	var options_font := language.get_theme_font("font") as FontFile
	check(options_font != null and options_font.multichannel_signed_distance_field, "Options use a scalable font")
	check(motion.button_pressed == menu.get("_ambience_motion") and language.selected == (0 if root.get_node("GameLocale").current_locale == "es" else 1), "Controls reflect existing settings")
	await _cursor_roundtrip(language)
	await _cursor_roundtrip(ambience)
	if DisplayServer.get_name() != "headless":
		language.show_popup()
		await process_frame
		var escape := InputEventKey.new()
		escape.keycode = KEY_ESCAPE
		escape.pressed = true
		Input.parse_input_event(escape)
		await process_frame
		check(not language.get_popup().visible, "Escape closes the native dropdown")
		escape.pressed = false
		Input.parse_input_event(escape)
	var cursor := root.get_node("Cursor") as CanvasLayer
	var mode := Input.get_mouse_mode()
	var visible := cursor.visible
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	cursor.visible = false
	await _cursor_roundtrip(language)
	Input.set_mouse_mode(mode)
	cursor.visible = visible
	language.show_popup()
	await process_frame
	menu.call("_render_view", "options")
	await process_frame
	check(Input.get_mouse_mode() == mode and cursor.visible == visible, "Rebuilding options while a popup is open restores the cursor")
	language = menu.find_child("OptionsLanguage", true, false) as OptionButton
	language.show_popup()
	await process_frame
	menu.call("_close_view")
	await process_frame
	check(not language.get_popup().visible and Input.get_mouse_mode() == mode and cursor.visible == visible, "Closing options dismisses the dropdown and restores the cursor")

	if OS.get_environment("ARKHANA_TEST_SETTINGS") == "isolated":
		menu.call("_open_view", "options")
		await process_frame
		motion = menu.find_child("OptionsMotion", true, false) as CheckButton
		var before_motion: bool = menu.get("_ambience_motion")
		await _click(motion)
		var config := ConfigFile.new()
		check(menu.get("_ambience_motion") != before_motion and config.load("user://main_menu_settings.cfg") == OK and config.get_value("menu", "ambient_motion") != before_motion, "Clicking the switch updates and saves its setting")
		language = menu.find_child("OptionsLanguage", true, false) as OptionButton
		language.show_popup()
		await process_frame
		language.select(1)
		language.item_selected.emit(1)
		await process_frame
		check(root.get_node("GameLocale").current_locale == "en" and Input.get_mouse_mode() == mode and cursor.visible == visible, "Selecting a language rebuilds the menu and restores the cursor")
		ambience = menu.find_child("OptionsAmbience", true, false) as OptionButton
		ambience.select(1)
		ambience.item_selected.emit(1)
		check(menu.get("_ambience") == "dawn", "Selecting an ambience updates its setting")
		await _click(menu.find_child("OptionsReset", true, false) as Button)
		check(menu.get("_ambience") == "sunset" and menu.get("_ambience_motion") and root.get_node("GameLocale").current_locale == "es", "Restore defaults preserves its behavior")
		await _click(menu.find_child("OptionsSave", true, false) as Button)
		check(menu.get("_current_view") == "", "Save button closes options")

	await _test_credits(menu, output)
	await _test_game_dialogs(menu, output)

	var game_gui := root.get_node("G").gui as Control
	var gui_visible := game_gui.visible
	var legacy := game_gui.find_child("LanguageOption", true, false) as OptionButton
	var settings := legacy.find_parent("9VerbSettingsPopup") as Control
	var settings_visible := settings.visible
	game_gui.show()
	settings.show()
	await process_frame
	await _cursor_roundtrip(legacy)
	settings.visible = settings_visible
	game_gui.visible = gui_visible

	TranslationServer.set_locale(initial_locale)
	root.size = initial_size
	root.content_scale_size = initial_scale
	layer.queue_free()
	await process_frame
	print("MENU_OPTIONS_REGRESSION=" + ("PASS" if failures == 0 else "FAIL (%d)" % failures))
	quit(0 if failures == 0 else 1)
