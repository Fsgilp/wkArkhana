extends SceneTree

const SCENE := "res://game/gui/character_creation/character_creation.tscn"
var failures := 0
var calls := 0
var faces := [1, 1, 1, 1, 3, 6, 3, 6, 5, 2]


func _initialize() -> void:
	create_timer(120).timeout.connect(func() -> void: push_error("B04 render regression timed out."); quit(1))
	_run.call_deferred()


func check(ok: bool, message: String) -> void:
	if not ok:
		failures += 1
		push_error("[FAIL] " + message)


func d6() -> int:
	calls += 1
	return faces[(calls - 1) % faces.size()]


func _test_sheet_pages(creation: Node, output: String) -> void:
	var sheet := creation.find_child("CharacterSheet", true, false)
	var previous := sheet.find_child("SheetPreviousPage", true, false) as Button
	var next_page := sheet.find_child("SheetNextPage", true, false) as Button
	for locale in ["es", "en"]:
		root.get_node("GameLocale").set_locale(locale)
		for viewport_size in [Vector2i(1280, 720), Vector2i(1920, 1080)]:
			DisplayServer.window_set_size(viewport_size)
			root.size = viewport_size
			root.content_scale_size = viewport_size
			while sheet.get("_current_page") != "identity":
				previous.pressed.emit()
			for page in ["identity", "attributes", "corruption", "traits"]:
				for frame in 5:
					await process_frame
				var board := sheet.find_child("SheetArtboard", true, false) as Control
				var page_node: Control = sheet.get("_pages")[page]
				var nav := sheet.find_child("SheetPageNavigation", true, false) as Control
				var footer := creation.find_child("CreationFooter", true, false) as Control
				check(sheet.get("_current_page") == page and page_node.visible and board.get_global_rect().encloses(page_node.get_global_rect()) and board.get_global_rect().encloses(nav.get_global_rect()) and not board.get_global_rect().intersects(footer.get_global_rect()), "Sheet page %s fits %s %s" % [page, locale, viewport_size])
				if page == "attributes":
					for key in ["FUE", "AGI", "CON", "INT", "ITC", "PRE"]:
						var name_label := sheet.find_child("SheetStat_" + key, true, false) as Label
						var base := sheet.find_child("SheetBase_" + key, true, false) as Label
						var value := sheet.find_child("SheetFinal_" + key, true, false) as Label
						check(page_node.get_global_rect().encloses(base.get_global_rect()) and page_node.get_global_rect().encloses(value.get_global_rect()) and not value.text.is_empty() and base.get_theme_font_size("font_size") > name_label.get_theme_font_size("font_size") and value.get_theme_font_size("font_size") > name_label.get_theme_font_size("font_size"), "Attribute %s values fit and are emphasized" % key)
				if page == "traits":
					var details := sheet.find_child("SheetTraitsDetails", true, false) as RichTextLabel
					check(page_node.get_global_rect().encloses(details.get_global_rect()) and details.scroll_active and not details.get_parsed_text().contains("TRAIT_"), "Trait effects are translated and scrollable")
				await RenderingServer.frame_post_draw
				check(root.get_texture().get_image().save_png(output.path_join("ficha_pagina_%s_%s_%dx%d.png" % [page, locale, viewport_size.x, viewport_size.y])) == OK, "Sheet page screenshot saved")
				if page != "traits":
					next_page.pressed.emit()


func _run() -> void:
	var output := OS.get_environment("ARKHANA_CAPTURE_DIR")
	if output.is_empty() or not DirAccess.dir_exists_absolute(output):
		push_error("ARKHANA_CAPTURE_DIR must name an existing directory.")
		quit(1)
		return
	var layer := (load(SCENE) as PackedScene).instantiate()
	root.add_child(layer)
	current_scene = layer
	for frame in 4:
		await process_frame
	root.get_node("GameLocale").set_locale("es")
	var creation := layer.get_node("CharacterCreation")
	(creation.find_child("CharacterName", true, false) as LineEdit).text = "Prueba"
	creation.call("_on_next_pressed")
	creation.call("_select_clan_method", "direct")
	creation.find_child("DirectClanSelector", true, false).call("inspect", "phalantas")
	creation.call("_on_next_pressed")
	creation.call("_on_next_pressed")
	(creation.find_child("SheetAttributes", true, false) as Button).pressed.emit()
	var attrs := creation.find_child("CharacterAttributes", true, false)
	attrs.set("_die_provider", func() -> int: return 3)
	attrs.call("_generate_rolls")
	attrs.call("end_presentation")
	(attrs.find_child("AttributeConfirm", true, false) as Button).pressed.emit()
	(creation.find_child("SheetCorruption", true, false) as Button).pressed.emit()
	var corruption := creation.find_child("InitialCorruption", true, false)
	corruption.set("die_provider", func() -> int: return 5)
	corruption.call("start")
	creation.call("_on_back_pressed")
	(creation.find_child("SheetTraits", true, false) as Button).pressed.emit()
	var panel := creation.find_child("TraitsPanel", true, false)
	var tray := panel.find_child("TraitsD6", true, false)
	panel.set("die_provider", d6)
	panel.call("start")
	tray.set_process(false)
	check(tray.active and not (panel.find_child("TraitsSkip", true, false) as Button).disabled, "Animation starts with an enabled skip button")
	for i in 4:
		check(panel.get("rows")[i].text == panel.call("_category", i), "Future results start hidden")
	for i in 4:
		tray._process(1.1)
		check(panel.get("rows")[i].text.contains(str(panel.get("data").rows[i].id).substr(1)), "Completed roll appears")
		for j in range(i + 1, 4):
			check(panel.get("rows")[j].text == panel.call("_category", j), "Unfinished rolls remain hidden")
		if i == 0:
			for viewport_size in [Vector2i(1280, 720), Vector2i(1920, 1080)]:
				DisplayServer.window_set_size(viewport_size)
				root.size = viewport_size
				root.content_scale_size = viewport_size
				for frame in 5:
					await process_frame
				await RenderingServer.frame_post_draw
				check(root.get_texture().get_image().save_png(output.path_join("revelacion_primera_tirada_%dx%d.png" % [viewport_size.x, viewport_size.y])) == OK, "Progressive reveal screenshot saved")
		tray._process(0.8)
	check(panel.get("secondary") and not tray.cubes[1].visible, "Secondary uses exactly one die (secondary=%s, visible=%s, playing=%s, active=%s)" % [panel.get("secondary"), tray.cubes[1].visible, panel.get("playing"), tray.active])
	tray.accents_enabled = false
	tray._process(0.7)
	check(tray.player.playing and tray.player.bus == &"SFX", "Trait impact starts on SFX")
	check(tray.lights[0].light_energy == 0.0, "Disabled accents do not flash")
	tray.sound_enabled = false
	check(not tray.player.playing, "Disabling sound stops the impact")
	tray.sound_enabled = true
	tray.accents_enabled = true
	tray._process(0.25)
	for viewport_size in [Vector2i(1280, 720), Vector2i(1920, 1080)]:
		DisplayServer.window_set_size(viewport_size)
		root.size = viewport_size
		root.content_scale_size = viewport_size
		for frame in 5:
			await process_frame
		await RenderingServer.frame_post_draw
		check(root.get_texture().get_image().save_png(output.path_join("secundario_es_%dx%d.png" % [viewport_size.x, viewport_size.y])) == OK, "Secondary screenshot saved")
	var saved: Dictionary = panel.get("record").snapshot()
	var skip_button := panel.find_child("TraitsSkip", true, false) as Button
	var click := InputEventMouseButton.new()
	click.position = skip_button.get_global_rect().get_center()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	root.push_input(click, true)
	click = click.duplicate()
	click.pressed = false
	root.push_input(click, true)
	await process_frame
	check(not tray.active and not panel.get("playing") and panel.get("record").snapshot() == saved, "Clicking skip preserves the trait rolls")
	check(calls == 10, "Four pairs and two distinct secondaries generated")
	for locale in ["es", "en"]:
		root.get_node("GameLocale").set_locale(locale)
		for viewport_size in [Vector2i(1280, 720), Vector2i(1920, 1080)]:
			DisplayServer.window_set_size(viewport_size)
			root.size = viewport_size
			root.content_scale_size = viewport_size
			panel.call("inspect_row", 0)
			for frame in 6:
				await process_frame
			await RenderingServer.frame_post_draw
			var board: Control = panel.get("board")
			var footer := creation.find_child("CreationFooter", true, false) as Control
			var header := creation.find_child("CreationHeader", true, false) as Control
			check(panel.get_global_rect().encloses(board.get_global_rect()), "Board fits %s %s" % [locale, viewport_size])
			check(not board.get_global_rect().intersects(footer.get_global_rect()) and not board.get_global_rect().intersects(header.get_global_rect()), "Board avoids navigation")
			for node_name in ["TraitsTitle", "TraitsHeading", "TraitsDiceContainer", "TraitsSlots", "TraitsDetailScroll", "TraitsLegend", "TraitsRoll", "TraitsSpeed", "TraitsSkip", "TraitRow0", "TraitRow1", "TraitRow2", "TraitRow3"]:
				var control := panel.find_child(node_name, true, false) as Control
				check(board.get_global_rect().encloses(control.get_global_rect()), "%s fits %s %s" % [node_name, locale, viewport_size])
			var image := root.get_texture().get_image()
			check(not image.is_empty() and image.save_png(output.path_join("ventajas_%s_%dx%d.png" % [locale, viewport_size.x, viewport_size.y])) == OK, "Traits screenshot saved")
			creation.call("_on_back_pressed")
			for frame in 5:
				await process_frame
			await RenderingServer.frame_post_draw
			var sheet := creation.find_child("CharacterSheet", true, false)
			var sheet_board := sheet.find_child("SheetArtboard", true, false) as Control
			var summary := sheet.find_child("SheetTraitsSummary", true, false) as Control
			check(sheet_board.get_global_rect().encloses(summary.get_global_rect()), "Sheet summary fits")
			check(root.get_texture().get_image().save_png(output.path_join("ficha_b04_%s_%dx%d.png" % [locale, viewport_size.x, viewport_size.y])) == OK, "Sheet screenshot saved")
			(creation.find_child("SheetTraits", true, false) as Button).pressed.emit()
	check(calls == 10, "Reopening, resizing and translations never reroll")
	var rows: Array = panel.get("rows")
	var scroll := panel.find_child("TraitsDetailScroll", true, false) as ScrollContainer
	check(scroll.focus_mode == Control.FOCUS_ALL and rows[0].focus_mode == Control.FOCUS_ALL, "Details and result rows are keyboard-focusable")
	creation.call("_schedule_help", rows[0])
	await create_timer(0.35).timeout
	check((creation.find_child("ContextHelp", true, false) as Control).visible, "Trait row contextual help opens")
	creation.call("_hide_help")
	rows[0].grab_focus()
	await process_frame
	var tab := InputEventKey.new()
	tab.keycode = KEY_TAB
	tab.pressed = true
	Input.parse_input_event(tab)
	await process_frame
	check(root.gui_get_focus_owner() == rows[1], "Tab navigates between result rows")
	tab.pressed = false
	Input.parse_input_event(tab)
	var render_data: Dictionary = panel.get("data").duplicate(true)
	for locale in ["es", "en"]:
		root.get_node("GameLocale").set_locale(locale)
		for prefix in ["V", "D"]:
			for a in range(1, 7):
				for b in range(1, 7):
					var id := "%s%d%d" % [prefix, a, b]
					var data: Dictionary = panel.get("data").duplicate(true)
					data.rows[0] = {"id": id, "pair": [a, b], "status": "active"}
					panel.set("data", data)
					panel.call("inspect_row", 0)
					var row: Button = rows[0]
					var font := row.get_theme_font("font")
					var font_size := row.get_theme_font_size("font_size")
					var width := row.size.x - row.get_theme_stylebox("normal").get_minimum_size().x
					for line in row.text.split("\n"):
						check(font.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x <= width, "%s name fits in %s" % [id, locale])
					check(not panel.get("detail").text.contains("TRAIT_"), "%s effect translated in %s" % [id, locale])
		var long_data: Dictionary = render_data.duplicate(true)
		long_data.rows[2] = {"id": "D61", "pair": [6, 1], "status": "active", "face": 2}
		long_data.rows[3] = {"id": "D61", "pair": [6, 1], "status": "duplicate"}
		panel.set("data", long_data)
		panel.call("inspect_row", 3)
		rows[3].grab_focus()
		for viewport_size in [Vector2i(1280, 720), Vector2i(1920, 1080)]:
			DisplayServer.window_set_size(viewport_size)
			root.size = viewport_size
			root.content_scale_size = viewport_size
			for frame in 5:
				await process_frame
			await RenderingServer.frame_post_draw
			check(root.get_texture().get_image().save_png(output.path_join("detalle_largo_simulado_%s_%dx%d.png" % [locale, viewport_size.x, viewport_size.y])) == OK, "Long detail screenshot saved")
	creation.call("_on_back_pressed")
	var sheet_long := creation.find_child("CharacterSheet", true, false)
	await _test_sheet_pages(creation, output)
	for i in 3:
		sheet_long.call("_change_page", -1)
	sheet_long.call("refresh_sheet", "WWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWW", creation.get("_difficulty"))
	for viewport_size in [Vector2i(1280, 720), Vector2i(1920, 1080)]:
		DisplayServer.window_set_size(viewport_size)
		root.size = viewport_size
		root.content_scale_size = viewport_size
		for frame in 5:
			await process_frame
		await RenderingServer.frame_post_draw
		var long_board := sheet_long.find_child("SheetArtboard", true, false) as Control
		check(sheet_long.get_global_rect().encloses(long_board.get_global_rect()), "Sheet fits with a long name")
		check(root.get_texture().get_image().save_png(output.path_join("ficha_nombre_largo_%dx%d.png" % [viewport_size.x, viewport_size.y])) == OK, "Long-name sheet screenshot saved")
	layer.queue_free()
	await process_frame
	print("B04_RENDER_REGRESSION=" + ("PASS" if failures == 0 else "FAIL (%d)" % failures))
	quit(0 if failures == 0 else 1)
