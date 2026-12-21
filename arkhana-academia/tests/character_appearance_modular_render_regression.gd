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
	part.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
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

	part.texture = load(ASSETS + "heads/male_classic.webp")
	material.set_shader_parameter("source_texture", part.texture)
	material.set_shader_parameter("material_mask", load(ASSETS + "heads/male_classic_mask.png"))
	material.set_shader_parameter("eye_left", Vector2(258, 260))
	material.set_shader_parameter("eye_right", Vector2(360, 279))
	material.set_shader_parameter("skin_color", Vector3(89.0, 54.0, 35.0) / 255.0)
	material.set_shader_parameter("hair_color", Vector3(172.0, 88.0, 44.0) / 255.0)
	material.set_shader_parameter("original_skin", false)
	material.set_shader_parameter("refine_hair_edges", true)
	await process_frame
	await RenderingServer.frame_post_draw
	image = viewport.get_texture().get_image()
	var copper_tip := image.get_pixel(210, 285)
	_check(copper_tip.r > 0.5 and copper_tip.r > copper_tip.g * 1.5, "Dark-skin hair tip follows copper instead of turning black")
	material.set_shader_parameter("hair_color", Vector3(224.0, 217.0, 198.0) / 255.0)
	await process_frame
	await RenderingServer.frame_post_draw
	image = viewport.get_texture().get_image()
	var light_tip := image.get_pixel(210, 285)
	_check(light_tip.g > copper_tip.g + 0.2 and light_tip.b > copper_tip.b + 0.2, "Corrected hair tip responds to a different hair color")

	part.texture = load(ASSETS + "heads/male_punk.webp")
	material.set_shader_parameter("source_texture", part.texture)
	material.set_shader_parameter("material_mask", load(ASSETS + "heads/male_punk_mask.png"))
	material.set_shader_parameter("refine_hair_edges", false)
	await process_frame
	await RenderingServer.frame_post_draw
	image = viewport.get_texture().get_image()
	var scalp := image.get_pixel(135, 190)
	material.set_shader_parameter("hair_color", Vector3(172.0, 88.0, 44.0) / 255.0)
	await process_frame
	await RenderingServer.frame_post_draw
	image = viewport.get_texture().get_image()
	var recolored_scalp := image.get_pixel(135, 190)
	_check(scalp.r < 0.35 and _color_distance(scalp, recolored_scalp) < 0.02, "Shaved scalp stays skin-colored when hair color changes")

	for case in [
		{"head": "male_punk", "left": Vector2(258, 260), "right": Vector2(360, 279), "jaw": Vector2i(198, 328), "hair": Vector2i(250, 100), "refine": false},
		{"head": "female_braid", "left": Vector2(258, 235), "right": Vector2(368, 252), "jaw": Vector2i(291, 312), "hair": Vector2i(175, 355), "refine": true},
	]:
		part.texture = load(ASSETS + "heads/" + case["head"] + ".webp")
		material.set_shader_parameter("source_texture", part.texture)
		material.set_shader_parameter("material_mask", load(ASSETS + "heads/" + case["head"] + "_mask.png"))
		material.set_shader_parameter("eye_left", case["left"])
		material.set_shader_parameter("eye_right", case["right"])
		material.set_shader_parameter("refine_hair_edges", case["refine"])
		for original_skin in [true, false]:
			material.set_shader_parameter("original_skin", original_skin)
			material.set_shader_parameter("hair_color", Vector3(0.1, 0.9, 0.1))
			await process_frame
			await RenderingServer.frame_post_draw
			var green_image := viewport.get_texture().get_image()
			material.set_shader_parameter("hair_color", Vector3(0.9, 0.1, 0.8))
			await process_frame
			await RenderingServer.frame_post_draw
			var pink_image := viewport.get_texture().get_image()
			_check(_color_distance(green_image.get_pixelv(case["jaw"]), pink_image.get_pixelv(case["jaw"])) < 0.03, "Jaw shadow remains independent of hair color: " + case["head"])
			_check(_color_distance(green_image.get_pixelv(case["hair"]), pink_image.get_pixelv(case["hair"])) > 0.2, "Actual hair still follows its selected color: " + case["head"])

	viewport.size = Vector2i(768, 1024)
	part.size = Vector2(768, 1024)
	material.set_shader_parameter("image_size", Vector2(768, 1024))
	material.set_shader_parameter("body", true)
	for case in [
		{"model": "male", "cutout": Vector2i(344, 218), "gold": Vector2i(320, 219), "shirt": Vector2i(365, 240)},
		{"model": "female", "cutout": Vector2i(338, 231), "gold": Vector2i(318, 234), "shirt": Vector2i(355, 240)},
	]:
		part.texture = load(ASSETS + "bodies/" + case["model"] + ".webp")
		material.set_shader_parameter("source_texture", part.texture)
		material.set_shader_parameter("material_mask", load(ASSETS + "bodies/" + case["model"] + "_mask.png"))
		material.set_shader_parameter("neck_mask", load(ASSETS + "bodies/" + case["model"] + "_neck_mask.png"))
		material.set_shader_parameter("original_skin", true)
		await process_frame
		await RenderingServer.frame_post_draw
		image = viewport.get_texture().get_image()
		var cutout: Color = image.get_pixelv(case["cutout"])
		var gold: Color = image.get_pixelv(case["gold"])
		var shirt: Color = image.get_pixelv(case["shirt"])
		var source := part.texture.get_image()
		_check(source.get_pixelv(case["cutout"]).a > 0.9 and cutout.a < 0.05, "Light collar fringe is cut out locally: " + case["model"])
		_check(_color_distance(gold, source.get_pixelv(case["gold"])) < 0.08 and _color_distance(shirt, source.get_pixelv(case["shirt"])) < 0.08 and abs(gold.a - source.get_pixelv(case["gold"]).a) < 0.04, "Existing trim, shirt and trim alpha are preserved: " + case["model"])
		if case["model"] == "female":
			var edge := Vector2i(326, 231)
			var corrected := image.get_pixelv(edge)
			_check(_color_distance(corrected, source.get_pixelv(edge + Vector2i(0, 3))) < 0.08 and corrected.r < source.get_pixelv(edge).r - 0.1, "Uncut light fringe still receives the gold trim correction")
	viewport.queue_free()
	await process_frame
	print("MODULAR_RENDER_REGRESSION=" + ("PASS" if _failures == 0 else "FAIL (%d)" % _failures))
	quit(0 if _failures == 0 else 1)


func _color_distance(a: Color, b: Color) -> float:
	return maxf(absf(a.r - b.r), maxf(absf(a.g - b.g), absf(a.b - b.b)))


func _check(condition: bool, message: String) -> void:
	if condition:
		print("[PASS] " + message)
	else:
		_failures += 1
		push_error("[FAIL] " + message)
