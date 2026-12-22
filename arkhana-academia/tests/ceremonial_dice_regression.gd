extends SceneTree

const TRAY := preload("res://game/gui/ceremonial_dice/ceremonial.gd")
var failures := 0
var signals_seen := 0
var result := 0
var settled_seen := 0


func _initialize() -> void:
	_run.call_deferred()


func _check(condition: bool, message: String) -> void:
	if not condition:
		failures += 1
		push_error("[FAIL] " + message)


func _run() -> void:
	var tray := TRAY.new()
	root.add_child(tray)
	tray.finished.connect(func(value: int) -> void: signals_seen += 1; result = value)
	tray.settled.connect(func(_value: int) -> void: settled_seen += 1)
	for face in range(1, 7):
		_check(tray.play_roll({"dice": [[face], [face], [face]], "sum": face * 3}), "Valid roll starts")
		tray.skip()
		tray.skip()
		_check(signals_seen == face and result == face * 3 and not tray.active, "Skip finishes exactly once")
		for cube in tray.cubes:
			var top: MeshInstance3D = cube.get_child(face - 1)
			var bottom: MeshInstance3D = cube.get_child(6 - face)
			_check(top.global_basis.z.dot(Vector3.UP) > 0.999 and bottom.global_basis.z.dot(Vector3.DOWN) > 0.999, "Correct top and opposite face")
			_check(top.material_override.albedo_texture != null, "Face has a texture")
			_check(top.material_override.albedo_texture.resource_path.ends_with("f%d.svg" % face), "Face uses its supplied design")
	for invalid in [
		{"dice": [[1], [2], [3]], "sum": 42},
		{"dice": [[1, 1], [2], [3]], "sum": 6},
		{"dice": [[2, 4], [2], [3]], "sum": 9},
		{"dice": [[7], [2], [3]], "sum": 12},
		{"dice": [[1], [2]], "sum": 3},
	]:
		_check(not tray.play_roll(invalid) and signals_seen == 6, "Invalid histories are rejected")
	_check(tray.play_roll({"dice": [[1, 1, 5], [6], [3]], "sum": 14}), "Repeated ones start")
	_check(not tray.play_roll({"dice": [[2], [2], [2]], "sum": 6}), "Active presentation rejects another roll")
	tray.set_process(false)
	tray._process(1.81)
	var unchanged: Transform3D = tray.cubes[1].transform
	_check(tray.step == 1, "First repetition starts")
	for frame in 250:
		tray._process(0.02)
		_check(tray.cubes[1].transform.is_equal_approx(unchanged), "Other dice remain stationary")
		if not tray.active:
			break
	_check(not tray.active and signals_seen == 7 and result == 14 and settled_seen == 1, "All repeats settle once and finish with the recorded result")
	_check(tray.play_roll({"dice": [[2], [3], [4]], "sum": 9}), "Speed test starts")
	tray.speed = 2.0
	tray._process(0.5)
	_check(is_equal_approx(tray.duration, 1.0), "Double speed advances twice as fast")
	tray.skip()
	_check(result == 9 and signals_seen == 8, "Speed leaves the recorded result unchanged")
	tray.speed = 1.0
	_check(tray.play_roll({"dice": [[1], [6], [3]], "sum": 10}), "Accent test starts")
	tray._process(1.38)
	_check(tray.lights[0].light_energy > 0.0 and tray.lights[1].light_energy > 0.0 and tray.lights[2].light_energy == 0.0, "Only the eye and emblem receive a pulse")
	tray.accents_enabled = false
	tray._process(0.01)
	_check(tray.lights[0].light_energy == 0.0 and tray.lights[1].light_energy == 0.0, "Accents can be disabled")
	tray.skip()
	_check(result == 10 and signals_seen == 9, "Accents leave the recorded result unchanged")
	tray.free()
	await process_frame
	print("CEREMONIAL_DICE_REGRESSION=" + ("PASS" if failures == 0 else "FAIL (%d)" % failures))
	quit(0 if failures == 0 else 1)
