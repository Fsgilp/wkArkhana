extends SceneTree

const SCENE := "res://game/gui/character_creation/character_creation.tscn"
var failures := 0
var calls := 0


func _initialize() -> void:
	create_timer(90).timeout.connect(func() -> void: push_error("Dice render regression timed out."); quit(1))
	_run.call_deferred()


func _die() -> int:
	var value: int = [1, 6, 3][calls % 3]
	calls += 1
	return value


func _check(condition: bool, message: String) -> void:
	if not condition:
		failures += 1
		push_error("[FAIL] " + message)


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
	attrs.set("_die_provider", _die)
	attrs.call("_generate_rolls")
	var tray := attrs.find_child("CeremonialD6", true, false)
	tray.set_process(false)
	var dice_viewport := attrs.find_child("CeremonialDiceViewport", true, false) as SubViewport
	var sound_started := false
	for delta in [0.15, 0.2, 0.2, 0.2, 0.3]:
		tray._process(delta)
		sound_started = sound_started or tray.player.playing
		await process_frame
		await RenderingServer.frame_post_draw
		var frame_image := dice_viewport.get_texture().get_image()
		var clipped := 0
		for x in range(0, frame_image.get_width(), 2):
			for y in [0, frame_image.get_height() - 1]:
				var color := frame_image.get_pixel(x, y)
				if color.r > 0.35 and color.r > color.b * 1.3:
					clipped += 1
		_check(clipped == 0, "Dice remain inside the viewport during bounces")
	_check(sound_started and tray.player.stream != null, "Bounce starts the supplied synthetic sound")
	_check(attrs.get("_displayed_sum") == 10, "The settled roll displays its recorded total")
	for locale in ["es", "en"]:
		root.get_node("GameLocale").set_locale(locale)
		for viewport_size in [Vector2i(1280, 720), Vector2i(1920, 1080)]:
			DisplayServer.window_set_size(viewport_size)
			root.size = viewport_size
			root.content_scale_size = viewport_size
			for frame in 5:
				await process_frame
			await RenderingServer.frame_post_draw
			var viewport := attrs.find_child("CeremonialDiceViewport", true, false) as SubViewport
			var dice_image := viewport.get_texture().get_image()
			_check(not dice_image.is_empty() and dice_image.get_width() > 0, "3D viewport rendered")
			var purple := 0
			var gold := 0
			for y in range(0, dice_image.get_height(), 3):
				for x in range(0, dice_image.get_width(), 3):
					var color := dice_image.get_pixel(x, y)
					if color.r > 0.3 and color.b > color.g * 1.3 and color.b > color.r * 1.1:
						purple += 1
					if color.r > 0.35 and color.g > 0.2 and color.r > color.b * 1.3 and color.g > color.b * 1.2:
						gold += 1
			_check(purple > 3 and gold > 100, "Purple eye and gold faces appear in the rendered dice")
			var image := root.get_texture().get_image()
			var path := output.path_join("dados_%s_%dx%d.png" % [locale, viewport_size.x, viewport_size.y])
			_check(not image.is_empty() and image.save_png(path) == OK, "Screenshot saved: " + path)
	attrs.call("end_presentation")
	layer.queue_free()
	await process_frame
	print("CEREMONIAL_DICE_RENDER_REGRESSION=" + ("PASS" if failures == 0 else "FAIL (%d)" % failures))
	quit(0 if failures == 0 else 1)
