extends SceneTree

const SCENE := "res://game/gui/character_creation/character_creation.tscn"
var failures := 0
var calls := 0
var repeated := false
var faces := [5, 3, 2]
var output := ""


func _initialize() -> void:
	create_timer(90).timeout.connect(func() -> void: push_error("HD render regression timed out."); quit(1))
	_run.call_deferred()


func _check(condition: bool, message: String) -> void:
	if not condition:
		failures += 1
		push_error("[FAIL] " + message)


func _die() -> int:
	var value := 2
	if repeated:
		if calls < 4:
			value = [1, 5, 6, 3][calls]
	else:
		value = faces[calls % 3]
	calls += 1
	return value


func _open_case() -> Node:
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
	(attrs.find_child("AttributeRepeatOnes", true, false) as CheckButton).button_pressed = repeated
	attrs.call("_generate_rolls")
	attrs.find_child("CeremonialD6", true, false).set_process(false)
	return layer


func _capture(name: String) -> void:
	for frame in 4:
		await process_frame
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	var path := output.path_join(name + ".png")
	_check(not image.is_empty() and image.save_png(path) == OK, "Screenshot saved: " + path)


func _run() -> void:
	output = OS.get_environment("ARKHANA_CAPTURE_DIR")
	if output.is_empty() or not DirAccess.dir_exists_absolute(output):
		push_error("ARKHANA_CAPTURE_DIR must name an existing output directory.")
		quit(1)
		return
	root.get_node("GameLocale").set_locale("es")
	var layer := await _open_case()
	var attrs := layer.find_child("CharacterAttributes", true, false)
	var tray := attrs.find_child("CeremonialD6", true, false)
	tray._process(1.1)
	_check(attrs.get("_displayed_sum") == 10, "The 5,3,2 roll displays its recorded total")
	for i in 3:
		var face: int = [5, 3, 2][i]
		_check(tray.cubes[i].get_child(face - 1).global_basis.z.dot(Vector3.UP) > 0.999, "The correct numbered face is on top")
	for viewport_size in [Vector2i(1280, 720), Vector2i(1920, 1080)]:
		DisplayServer.window_set_size(viewport_size)
		root.size = viewport_size
		root.content_scale_size = viewport_size
		await _capture("dados_hd_532_%dx%d" % [viewport_size.x, viewport_size.y])
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	await _capture("dados_hd_532_pantalla_completa")
	_check(DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN, "Fullscreen mode is active")
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	await process_frame
	_check(DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_WINDOWED, "The window returns to windowed mode")
	attrs.call("end_presentation")
	layer.queue_free()
	await process_frame

	DisplayServer.window_set_size(Vector2i(1280, 720))
	root.size = Vector2i(1280, 720)
	root.content_scale_size = Vector2i(1280, 720)
	faces = [4, 4, 4]
	calls = 0
	layer = await _open_case()
	attrs = layer.find_child("CharacterAttributes", true, false)
	tray = attrs.find_child("CeremonialD6", true, false)
	tray._process(1.1)
	_check(attrs.get("_displayed_sum") == 12, "The 4,4,4 roll displays its recorded total")
	for cube in tray.cubes:
		_check(cube.get_child(3).global_basis.z.dot(Vector3.UP) > 0.999, "The four is on top")
	await _capture("dados_hd_444")
	attrs.call("end_presentation")
	layer.queue_free()
	await process_frame

	repeated = true
	calls = 0
	DisplayServer.window_set_size(Vector2i(1280, 720))
	root.size = Vector2i(1280, 720)
	root.content_scale_size = Vector2i(1280, 720)
	layer = await _open_case()
	attrs = layer.find_child("CharacterAttributes", true, false)
	tray = attrs.find_child("CeremonialD6", true, false)
	var expected := {"dice": [[1, 5], [6], [3]], "sum": 14}
	_check(attrs.get("groups")[0][0] == expected, "The stored reroll history is correct")
	tray._process(1.1)
	await _capture("dados_hd_repeticion_antes")
	tray._process(0.71)
	_check(tray.step == 1, "The reroll begins")
	var first: Transform3D = tray.cubes[0].transform
	var second: Transform3D = tray.cubes[1].transform
	var third: Transform3D = tray.cubes[2].transform
	tray._process(0.45)
	_check(not tray.cubes[0].transform.is_equal_approx(first), "The first die moves during the reroll")
	_check(tray.cubes[1].transform.is_equal_approx(second) and tray.cubes[2].transform.is_equal_approx(third), "The other two dice stay still")
	await _capture("dados_hd_repeticion_movimiento")
	tray._process(0.7)
	_check(attrs.get("_displayed_sum") == 14 and attrs.get("groups")[0][0] == expected, "The reroll displays 14 without altering the history")
	for i in 3:
		var face: int = [5, 6, 3][i]
		_check(tray.cubes[i].get_child(face - 1).global_basis.z.dot(Vector3.UP) > 0.999, "The reroll ends on the recorded face")
	await _capture("dados_hd_repeticion_resultado")
	attrs.call("end_presentation")
	layer.queue_free()
	await process_frame
	print("CEREMONIAL_HD_RENDER_REGRESSION=" + ("PASS" if failures == 0 else "FAIL (%d)" % failures))
	quit(0 if failures == 0 else 1)
