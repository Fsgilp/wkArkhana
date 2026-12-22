extends SceneTree

const SCENE := "res://game/gui/character_creation/character_creation.tscn"
var failures := 0
var calls := 0


func _initialize() -> void:
	create_timer(120).timeout.connect(func() -> void: push_error("B03 render regression timed out."); quit(1))
	_run.call_deferred()


func check(ok: bool, message: String) -> void:
	if not ok:
		failures += 1
		push_error("[FAIL] " + message)


func d6() -> int:
	return 3


func d20() -> int:
	calls += 1
	return [17, 7, 5][(calls - 1) % 3]


func _run() -> void:
	var output := OS.get_environment("ARKHANA_CAPTURE_DIR")
	if output.is_empty() or not DirAccess.dir_exists_absolute(output):
		push_error("ARKHANA_CAPTURE_DIR must name an existing output directory.")
		quit(1)
		return
	var layer := (load(SCENE) as PackedScene).instantiate()
	root.add_child(layer)
	current_scene = layer
	for frame in 4:
		await process_frame
	var creation := layer.get_node("CharacterCreation")
	(creation.find_child("CharacterName", true, false) as LineEdit).text = "Prueba"
	creation.call("_on_next_pressed")
	creation.call("_select_clan_method", "direct")
	creation.find_child("DirectClanSelector", true, false).call("inspect", "phalantas")
	creation.call("_on_next_pressed")
	creation.call("_on_next_pressed")
	(creation.find_child("SheetAttributes", true, false) as Button).pressed.emit()
	var attrs := creation.find_child("CharacterAttributes", true, false)
	attrs.set("_die_provider", d6)
	attrs.call("_generate_rolls")
	attrs.call("end_presentation")
	(attrs.find_child("AttributeConfirm", true, false) as Button).pressed.emit()
	for frame in 4:
		await process_frame
	await RenderingServer.frame_post_draw
	check(root.get_texture().get_image().save_png(output.path_join("ficha_antes_corrupcion.png")) == OK, "Initial sheet captured")
	var pc_button := creation.find_child("SheetCorruption", true, false) as Button
	creation.call("_schedule_help", pc_button)
	await create_timer(0.35).timeout
	check((creation.find_child("ContextHelp", true, false) as Control).visible, "Sheet help opens on request")
	pc_button.pressed.emit()
	var panel := creation.find_child("InitialCorruption", true, false)
	var tray := panel.find_child("CorruptionD20", true, false)
	for frame in 4:
		await process_frame
	await RenderingServer.frame_post_draw
	check(not (creation.find_child("ContextHelp", true, false) as Control).visible, "Programmatic focus does not obscure the new panel with help")
	check(root.get_texture().get_image().save_png(output.path_join("corrupcion_antes_tirada.png")) == OK, "Before-roll panel captured")
	creation.call("_schedule_help", panel.get("roll"))
	await create_timer(0.35).timeout
	for frame in 5:
		await process_frame
	var help := creation.find_child("ContextHelp", true, false) as Control
	check(help.visible and help.size.y < root.get_visible_rect().size.y * 0.4, "Contextual help fits the screen")
	creation.call("_hide_help")
	panel.set("die_provider", d20)
	panel.call("start")
	tray.set_process(false)
	check(tray.active and not (panel.find_child("SkipPC", true, false) as Button).disabled, "Animation starts with an enabled skip button")
	tray._process(1.4)
	check(panel.get("record").snapshot() == {"values": [17, 7, 5], "sum": 29}, "Displayed result matches draft")
	for i in 3:
		check(tray.cubes[i].get_child([17, 7, 5][i] - 1).global_basis.z.dot(Vector3.UP) > 0.99999, "Recorded face on top")
	for locale in ["es", "en"]:
		root.get_node("GameLocale").set_locale(locale)
		for viewport_size in [Vector2i(1280, 720), Vector2i(1920, 1080)]:
			DisplayServer.window_set_size(viewport_size)
			root.size = viewport_size
			root.content_scale_size = viewport_size
			for frame in 5:
				await process_frame
			await RenderingServer.frame_post_draw
			var board: Control = panel.get("board")
			var footer := creation.find_child("CreationFooter", true, false) as Control
			var header := creation.find_child("CreationHeader", true, false) as Control
			check(panel.get_global_rect().encloses(board.get_global_rect()), "Board fits %s %s" % [locale, viewport_size])
			check(not board.get_global_rect().intersects(footer.get_global_rect()) and not board.get_global_rect().intersects(header.get_global_rect()), "Board avoids header and footer")
			for node_name in ["CorruptionTitle", "CorruptionDescription", "CorruptionDiceContainer", "CorruptionResult", "CorruptionLegend", "RollPC", "SpeedPC", "SkipPC"]:
				var control := panel.find_child(node_name, true, false) as Control
				check(board.get_global_rect().encloses(control.get_global_rect()), "Control fits: %s %s %s" % [node_name, locale, viewport_size])
			var image := root.get_texture().get_image()
			check(not image.is_empty() and image.save_png(output.path_join("corrupcion_%s_%dx%d.png" % [locale, viewport_size.x, viewport_size.y])) == OK, "Screenshot saved")
	check(calls == 3, "Rendering and language do not generate dice")
	tray._play(0, 0)
	check(tray._players[0].playing and tray._players[0].bus == &"Master", "Impact starts on the global audio bus")
	tray.audio_enabled = false
	check(not tray._players[0].playing, "Disabling audio stops the impact")
	var skip_button := panel.find_child("SkipPC", true, false) as Button
	var click := InputEventMouseButton.new()
	click.position = skip_button.get_global_rect().get_center()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	root.push_input(click, true)
	click = click.duplicate()
	click.pressed = false
	root.push_input(click, true)
	await process_frame
	check(not tray.active and panel.get("record").snapshot() == {"values": [17, 7, 5], "sum": 29}, "Clicking skip preserves the corruption roll")
	creation.call("_on_back_pressed")
	for frame in 4:
		await process_frame
	await RenderingServer.frame_post_draw
	var sheet_button := creation.find_child("SheetCorruption", true, false) as Button
	var total := creation.find_child("SheetCorruptionTotal", true, false) as Label
	check(not sheet_button.visible and total.is_visible_in_tree() and total.text.contains("29") and total.size.x >= total.get_combined_minimum_size().x, "Sheet shows corruption as a read-only page")
	check(root.get_texture().get_image().save_png(output.path_join("ficha_con_corrupcion.png")) == OK, "Sheet result captured")
	layer.queue_free()
	await process_frame
	print("B03_RENDER_REGRESSION=" + ("PASS" if failures == 0 else "FAIL (%d)" % failures))
	quit(0 if failures == 0 else 1)
