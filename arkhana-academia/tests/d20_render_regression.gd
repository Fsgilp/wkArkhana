extends SceneTree

const SCENE := "res://tests/preview_d20/preview.tscn"
var failures := 0
var output := ""
var preview: Control
var tray: Node3D


func _initialize() -> void:
	create_timer(120).timeout.connect(func() -> void: push_error("D20 render regression timed out."); quit(1))
	_run.call_deferred()


func _check(condition: bool, message: String) -> void:
	if not condition:
		failures += 1
		push_error("[FAIL] " + message)


func _capture(name: String) -> void:
	for frame in 4:
		await process_frame
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	var background := image.get_pixel(4, 4)
	_check(background.b > background.r and background.b < 0.3, "Preview covers the top-left corner")
	var path := output.path_join(name + ".png")
	_check(not image.is_empty() and image.save_png(path) == OK, "Screenshot saved: " + path)


func _start(values: Array) -> void:
	if tray.active:
		tray.skip()
	preview.values = values.duplicate()
	var total: int = values.reduce(func(a, b): return a + b, 0)
	_check(tray.play_roll({"values": values, "sum": total}), "Recorded roll starts")
	tray.set_process(false)


func _settle(values: Array) -> void:
	tray._process(1.3)
	var expected: int = values.reduce(func(a, b): return a + b, 0)
	_check(tray.total == expected and preview.readout.text.contains(str(expected)), "Recorded sum appears")
	for i in values.size():
		_check(tray.cubes[i].get_child(values[i] - 1).global_basis.z.dot(Vector3.UP) > 0.99999, "Recorded face is on top")


func _button(text: String) -> Button:
	for child in preview.board.get_children():
		if child is HBoxContainer:
			for button in child.get_children():
				if button is Button and button.text == text:
					return button
	push_error("Missing preview button: " + text)
	failures += 1
	return null


func _run() -> void:
	output = OS.get_environment("ARKHANA_CAPTURE_DIR")
	if output.is_empty() or not DirAccess.dir_exists_absolute(output):
		push_error("ARKHANA_CAPTURE_DIR must name an existing output directory.")
		quit(1)
		return
	DisplayServer.window_set_size(Vector2i(1280, 720))
	root.size = Vector2i(1280, 720)
	root.content_scale_size = Vector2i(1280, 720)
	var layer := (load(SCENE) as PackedScene).instantiate()
	root.add_child(layer)
	current_scene = layer
	preview = layer.get_node("Preview")
	await process_frame
	tray = preview.tray
	tray.set_process(false)
	_check(preview.values == [1, 20, 13] and tray.active, "F6 preview starts the supplied example")
	_settle([1, 20, 13])
	for viewport_size in [Vector2i(1280, 720), Vector2i(1920, 1080)]:
		DisplayServer.window_set_size(viewport_size)
		root.size = viewport_size
		root.content_scale_size = viewport_size
		await _capture("d20_1_20_13_%dx%d" % [viewport_size.x, viewport_size.y])
		_check(root.get_visible_rect().encloses(preview.board.get_global_rect()), "Preview fits the window")
	_start([17, 7, 5])
	_settle([17, 7, 5])
	_check(preview.readout.text.contains("29"), "17,7,5 displays 29")
	for viewport_size in [Vector2i(1280, 720), Vector2i(1920, 1080)]:
		DisplayServer.window_set_size(viewport_size)
		root.size = viewport_size
		root.content_scale_size = viewport_size
		await _capture("d20_17_7_5_%dx%d" % [viewport_size.x, viewport_size.y])
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	await _capture("d20_17_7_5_pantalla_completa")
	_check(DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN, "Fullscreen mode is active")
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	await process_frame
	_check(DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_WINDOWED, "Windowed mode is restored")

	var original: Array = preview.values.duplicate()
	_button("2D20").pressed.emit()
	_check(preview.values == original and tray.active, "A new input while active is rejected")
	_button("Omitir").pressed.emit()
	_check(not tray.active and tray.total == 29, "Skipping retains the result")
	for count in [1, 2, 3]:
		_button("%dD20" % count).pressed.emit()
		tray.set_process(false)
		_check(tray.active and preview.values.size() == count, "Preview supports %dD20" % count)
		_button("Omitir").pressed.emit()
		_check(not tray.active, "Preview can skip %dD20" % count)
	_start([1, 20, 13])
	_button("×2").pressed.emit()
	tray._process(0.5)
	_check(is_equal_approx(tray.speed, 2.0) and is_equal_approx(tray._time, 1.0), "Double speed advances presentation only")
	_check(tray.total == 34, "Speed does not change the result")
	for sound in [0, 1, 2]:
		tray._play(0, sound)
		_check(tray._players[0].playing, "D20 sound %d starts" % sound)
	_button("Sonido").pressed.emit()
	_check(not tray.audio_enabled and not tray._players[0].playing, "Disabling audio stops the current sound")
	tray._play(0, 0)
	_check(not tray._players[0].playing, "Muted audio stays silent")
	_button("Destellos").pressed.emit()
	tray._process(0.3)
	_check(not tray.accents_enabled and tray.lights[0].light_energy == 0.0 and tray.lights[1].light_energy == 0.0, "Disabled accents do not light up")
	tray.skip()
	_button("Sonido").pressed.emit()
	_button("Destellos").pressed.emit()
	_button("×2").pressed.emit()

	DisplayServer.window_set_size(Vector2i(1280, 720))
	root.size = Vector2i(1280, 720)
	root.content_scale_size = Vector2i(1280, 720)
	var montage: Image
	for group in 7:
		var faces := []
		for value in range(group * 3 + 1, mini(group * 3 + 4, 21)):
			faces.append(value)
		_start(faces)
		_settle(faces)
		for frame in 3:
			await process_frame
		await RenderingServer.frame_post_draw
		var image := tray.get_viewport().get_texture().get_image()
		image.convert(Image.FORMAT_RGBA8)
		if montage == null:
			montage = Image.create(image.get_width(), image.get_height() * 7, false, Image.FORMAT_RGBA8)
		montage.blit_rect(image, Rect2i(Vector2i.ZERO, image.get_size()), Vector2i(0, group * image.get_height()))
	_check(montage.save_png(output.path_join("d20_caras_01_a_20.png")) == OK, "All-faces montage saved")
	_start([6, 9])
	_settle([6, 9])
	await _capture("d20_6_9_subrayados")
	tray.skip()
	layer.queue_free()
	await process_frame
	await RenderingServer.frame_post_draw
	print("D20_RENDER_REGRESSION=" + ("PASS" if failures == 0 else "FAIL (%d)" % failures))
	quit(0 if failures == 0 else 1)
