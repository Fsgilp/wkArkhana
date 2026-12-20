extends SceneTree

const ASSETS := "res://assets/ui/character_creation/modular_v2/"
const SHADER := preload("res://game/gui/character_creation/modular_material.gdshader")

var _failures := 0


func _initialize() -> void:
	create_timer(30).timeout.connect(func() -> void: push_error("Render regression timed out."); quit(1))
	call_deferred("_run")


func _run() -> void:
	var viewport := SubViewport.new()
	viewport.size = Vector2i(512, 512)
	viewport.transparent_bg = true
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(viewport)
	var part := TextureRect.new()
	part.size = Vector2(512, 512)
	part.texture = load(ASSETS + "heads/female_braid.webp")
	var material := ShaderMaterial.new()
	material.shader = SHADER
	material.set_shader_parameter("source_texture", part.texture)
	material.set_shader_parameter("material_mask", load(ASSETS + "heads/female_braid_mask.png"))
	material.set_shader_parameter("eye_left", Vector2(258, 235))
	material.set_shader_parameter("eye_right", Vector2(368, 252))
	material.set_shader_parameter("skin_color", Vector3(66.0, 41.0, 30.0) / 255.0)
	material.set_shader_parameter("eye_color", Vector3(54.0, 124.0, 117.0) / 255.0)
	material.set_shader_parameter("hair_color", Vector3(224.0, 217.0, 198.0) / 255.0)
	part.material = material
	viewport.add_child(part)
	await process_frame
	await RenderingServer.frame_post_draw
	var image := viewport.get_texture().get_image()
	if image == null or image.is_empty():
		push_error("A real rendering driver is required for the modular render regression.")
		quit(1)
		return
	var fair_white := image.get_pixel(290, 235)
	material.set_shader_parameter("original_skin", false)
	await process_frame
	await RenderingServer.frame_post_draw
	image = viewport.get_texture().get_image()
	var white := image.get_pixel(290, 235)
	var iris := image.get_pixel(270, 245)
	var pupil := image.get_pixel(260, 235)
	var highlight := image.get_pixel(255, 225)
	var skin := image.get_pixel(300, 235)
	_check(white.r > 0.80 and fair_white.r - white.r < 0.15, "Dark skin preserves the eye white")
	_check(iris.g > 0.5 and iris.g > iris.r * 1.6, "The lower iris receives the selected eye color")
	_check(pupil.r < 0.15 and pupil.g < 0.15 and highlight.r > 0.9, "Pupil and catchlight remain intact")
	_check(skin.r < 0.35 and skin.g < 0.25, "Nearby facial skin still receives the chosen tone")
	part.texture = load(ASSETS + "heads/male_bald.webp")
	material.set_shader_parameter("source_texture", part.texture)
	material.set_shader_parameter("material_mask", load(ASSETS + "heads/male_bald_mask.png"))
	material.set_shader_parameter("eye_left", Vector2(262, 236))
	material.set_shader_parameter("eye_right", Vector2(371, 253))
	material.set_shader_parameter("original_skin", true)
	await process_frame
	await RenderingServer.frame_post_draw
	image = viewport.get_texture().get_image()
	var lower_iris := image.get_pixel(261, 250)
	_check(lower_iris.g > 0.6 and lower_iris.g > lower_iris.r * 1.5, "Bald model's lower iris follows the selected eye color")
	viewport.queue_free()
	await process_frame
	print("MODULAR_RENDER_REGRESSION=" + ("PASS" if _failures == 0 else "FAIL (%d)" % _failures))
	quit(0 if _failures == 0 else 1)


func _check(condition: bool, message: String) -> void:
	if condition:
		print("[PASS] " + message)
	else:
		_failures += 1
		push_error("[FAIL] " + message)
