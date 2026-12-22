extends SceneTree

const DICE := preload("res://game/gui/ceremonial_dice/trait_dice.gd")
const STAGE := preload("res://game/gui/ceremonial_dice/stage_hd.gd")
var failures := 0


func _initialize() -> void:
	_run.call_deferred()


func check(ok: bool, message: String) -> void:
	if not ok:
		failures += 1
		push_error("[FAIL] " + message)


func _run() -> void:
	var view := SubViewport.new()
	view.size = Vector2i(710, 245)
	view.own_world_3d = true
	root.add_child(view)
	var world := Node3D.new()
	view.add_child(world)
	STAGE.build(world)
	var camera := world.get_child(1) as Camera3D
	var tray := DICE.new()
	world.add_child(tray)
	tray.set_process(false)
	var max_x := 0.0
	var max_y := 0.0
	var min_gap := 10.0
	var cases := 0
	for a in range(1, 7):
		for b in range(0, 7):
			var digits := [a] if b == 0 else [a, b]
			check(tray.present(digits), "Recorded digits accepted")
			for frame in 65:
				tray._process(1.0 / 60)
				if digits.size() == 2:
					min_gap = minf(min_gap, tray.cubes[0].position.distance_to(tray.cubes[1].position))
				for i in digits.size():
					var cube: Node3D = tray.cubes[i]
					for corner in 8:
						var point := Vector3(1 if corner & 1 else -1, 1 if corner & 2 else -1, 1 if corner & 4 else -1)
						var local := camera.to_local(cube.to_global(point * DICE.H))
						var half: float = -local.z * tan(deg_to_rad(camera.fov * 0.5))
						max_y = maxf(max_y, absf(local.y) / half)
						max_x = maxf(max_x, absf(local.x) / (half * 710.0 / 245.0))
			for i in digits.size():
				check(tray.cubes[i].get_child(digits[i] - 1).global_basis.z.y > 0.999, "Recorded face on top")
			check(tray.cubes[1].visible == (digits.size() == 2), "Single secondary uses one die")
			tray.skip()
			cases += 1
	check(max_x < 1.0 and max_y < 1.0, "Dice remain inside viewport during animation")
	check(min_gap >= 2.0 * (sqrt(3.0) * (DICE.H - DICE.R) + DICE.R), "Dice do not overlap during animation")
	check(not tray.present([1.0, 2]) and not tray.present([1, 7]) and not tray.present([]), "Invalid digits rejected")
	check(AudioServer.get_bus_index("SFX") >= 0 and tray.player.bus == &"SFX", "Impacts use SFX bus")
	view.free()
	print("TRAIT_DICE cases=%d bounds=%f,%f gap=%f failures=%d" % [cases, max_x, max_y, min_gap, failures])
	quit(1 if failures else 0)
