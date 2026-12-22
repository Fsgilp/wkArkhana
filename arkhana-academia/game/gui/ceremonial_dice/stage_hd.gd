extends RefCounted

const VELVET := preload("res://game/gui/ceremonial_dice/velvet.png")
const FRAME := 0.94

static func build(world: Node3D) -> void:
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color("#071226")
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color("#d0dffe")
	env.environment.ambient_light_energy = 0.37
	world.add_child(env)
	var cam := Camera3D.new()
	world.add_child(cam)
	cam.fov = 17.0
	cam.position = Vector3(0, 1.07, 0) + Vector3(0, 0.82, 0.57236) * 14.6
	cam.rotation.x = -atan2(0.82, 0.57236)
	var key := DirectionalLight3D.new()
	key.rotation_degrees = Vector3(-57, 34, 0)
	key.light_color = Color("#ffdfb4")
	key.light_energy = 0.74
	world.add_child(key)
	var fill := DirectionalLight3D.new()
	fill.rotation_degrees = Vector3(-33, -120, 0)
	fill.light_color = Color("#bfdbff")
	fill.light_energy = 0.46
	world.add_child(fill)
	# A camera-aligned backplate avoids perspective cropping of the embroidery.
	var plate := MeshInstance3D.new()
	var quad := QuadMesh.new()
	plate.mesh = quad
	var cloth := StandardMaterial3D.new()
	cloth.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	cloth.albedo_texture = VELVET
	plate.material_override = cloth
	cam.add_child(plate)
	plate.position.z = -23.0
	var viewport := world.get_viewport()
	var resize := func():
		var size := viewport.get_visible_rect().size
		var height := 46.0 * tan(deg_to_rad(cam.fov * 0.5))
		quad.size = Vector2(height * size.x / maxf(size.y, 1), height * FRAME)
	viewport.size_changed.connect(resize)
	resize.call()
