extends SceneTree

const SCENE := "res://game/gui/character_creation/character_creation.tscn"
const PACKAGE := "res://docs/integration/character_appearance_modular_v2/"
const ASSETS := "res://assets/ui/character_creation/modular_v2/"
var failures := 0


func _initialize() -> void:
	create_timer(90).timeout.connect(func() -> void: push_error("Modular appearance regression timed out."); quit(1))
	call_deferred("_run")


func _check(condition: bool, message: String) -> void:
	if not condition:
		failures += 1
		push_error("[FAIL] " + message)


func _run() -> void:
	await process_frame
	var scene := (load(SCENE) as PackedScene).instantiate()
	root.add_child(scene)
	current_scene = scene
	await process_frame
	await process_frame
	var creation := scene.get_node("CharacterCreation")
	var appearance := creation.find_child("AppearancePage", true, false)
	var selector := creation.find_child("DirectClanSelector", true, false)
	var veil := creation.find_child("CreationScreenVeil", true, false) as TextureRect
	_check(veil != null and veil.visible, "Identity shares the appearance background treatment")
	_check(appearance.has_method("_randomize"), "Normal creation uses the modular appearance page")
	if not appearance.has_method("_randomize"):
		quit(1)
		return
	var manifest: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(PACKAGE + "appearance_modular_manifest.json"))
	for entry in manifest["resources"]:
		var path: String = ASSETS + entry["path"].trim_prefix("assets/")
		var image := load(path) as Texture2D
		_check(FileAccess.get_sha256(path) == entry["sha256"], "Resource hash: " + path)
		_check(image != null and image.get_size() == Vector2(entry["width"], entry["height"]), "Resource dimensions: " + path)
		if path.ends_with("_mask.png") and image != null:
			var source := Image.new()
			_check(source.load_png_from_buffer(FileAccess.get_file_as_bytes(path)) == OK, "Decode source mask: " + path)
			var imported := image.get_image()
			source.convert(Image.FORMAT_RGBA8)
			imported.convert(Image.FORMAT_RGBA8)
			_check(source.get_data() == imported.get_data(), "Mask import preserves data channels: " + path)
	var name_input := creation.find_child("CharacterName", true, false) as LineEdit
	name_input.text = "Ada"
	creation.call("_on_next_pressed")
	creation.call("_select_clan_method", "direct")
	selector.call("inspect", "vessa")
	creation.call("_on_next_pressed")
	await process_frame
	_check(creation.get("_stage") == "appearance" and appearance.visible, "Playable clans reach modular appearance")
	_check(veil.visible and veil.mouse_filter == Control.MOUSE_FILTER_IGNORE, "Modular appearance darkens the background without blocking input")
	_check(appearance.get("profile")["skin_color"] == "porcelain" and appearance.get("profile")["eye_shape"] == "almond", "Vessa defaults")
	var catalog: Dictionary = selector.get("catalog")
	for clan in catalog["clans"]:
		_check(appearance.call("supports_clan", clan["id"]), "Playable clan supported: " + clan["id"])
		creation.call("_on_back_pressed")
		selector.call("inspect", clan["id"])
		creation.call("_on_next_pressed")
		_check(creation.get("_stage") == "appearance" and appearance.get("profile")["clan_id"] == clan["id"] and appearance.call("is_valid_choice"), "Clan selection opens a valid modular profile: " + clan["id"])
	_check(not appearance.call("supports_clan", "hire") and not appearance.call("supports_clan", "auguste"), "Reserved clans remain excluded")
	for item in [["aldaleon", "deep_brown"], ["portos", "dark"]]:
		appearance.call("open", item[0], "boy")
		_check(appearance.get("profile")["skin_color"] == item[1], "Clan complexion default: " + item[0])
		appearance.call("_set_option", "skin_color", "fair")
		_check(appearance.get("profile")["skin_color"] == "fair", "Clan complexion is editable")
	appearance.call("open", "vessa", "boy")
	appearance.call("_set_option", "eye_shape", "open")
	_check(appearance.get("profile")["eye_shape"] == "open", "Vessa eye shape is editable")
	(appearance.find_child("Shape_natural", true, false) as Button).pressed.emit()
	_check(appearance.get("profile")["eye_shape"] == "natural", "Buttons apply appearance choices")
	var focus_button := appearance.find_child("Shape_open", true, false) as Button
	focus_button.grab_focus()
	_check(root.gui_get_focus_owner() == focus_button, "Appearance controls are keyboard-focusable")
	var data: Dictionary = appearance.get("_data")
	var preview := appearance.find_child("ModularPreview", true, false)
	var head: TextureRect = preview.get("_head")
	var body: TextureRect = preview.get("_body")
	var appearance_font := appearance.get("_font") as FontFile
	var shared_font := creation.get("_font") as FontFile
	_check(appearance_font != null and appearance_font != shared_font and appearance_font.multichannel_signed_distance_field and not shared_font.multichannel_signed_distance_field, "Scaled appearance uses its own resolution-independent font without changing other screens")
	for control_name in ["ModularClan", "Title_style", "Preset_classic", "View_face"]:
		var control := appearance.find_child(control_name, true, false) as Control
		_check(control.get_theme_font("font") == appearance_font, "Scaled text uses the resolution-independent font: " + control_name)
	for label_name in ["ModularCaption", "Title_style", "Value_style", "Value_hair", "Value_eye", "Value_skin"]:
		var label := appearance.find_child(label_name, true, false) as Label
		var backing := label.get_theme_stylebox("normal") as StyleBoxFlat
		_check(backing != null and backing.bg_color.a >= 0.85, "Appearance label has a legible dark backing: " + label_name)
		if backing != null:
			var worst_background := Color.WHITE.lerp(backing.bg_color, backing.bg_color.a)
			var foreground_luminance := label.get_theme_color("font_color").srgb_to_linear().get_luminance()
			var background_luminance := worst_background.srgb_to_linear().get_luminance()
			_check((foreground_luminance + 0.05) / (background_luminance + 0.05) >= 4.5, "Appearance label retains at least 4.5:1 contrast over white: " + label_name)
	_check(head.get_index() < body.get_index(), "Body and collar occlude the head")
	var uniforms: Array = (head.material as ShaderMaterial).shader.get_shader_uniform_list()
	var uniform_names: Array = []
	for uniform in uniforms:
		uniform_names.append(uniform["name"])
	for key in ["source_texture", "material_mask", "neck_mask", "skin_color", "eye_color", "hair_color", "eye_scale", "refine_hair_edges"]:
		_check(uniform_names.has(key), "Material shader exposes " + key)
	for case in [
		{"sex": "boy", "model": "male", "skin": Vector2i(354, 219), "shirt": Vector2i(365, 240)},
		{"sex": "girl", "model": "female", "skin": Vector2i(365, 237), "shirt": Vector2i(355, 240)}
	]:
		appearance.call("open", "phalantas", case["sex"])
		appearance.call("_set_option", "skin_color", "ebony")
		var body_material := body.material as ShaderMaterial
		var correction := body_material.get_shader_parameter("neck_mask") as Texture2D
		_check(correction != null and correction.resource_path == ASSETS + data["body"][case["model"]]["neck_mask"], "Body uses its own neckline correction")
		if correction == null:
			continue
		var correction_image := correction.get_image()
		var correction_source := Image.new()
		var correction_path: String = ASSETS + data["body"][case["model"]]["neck_mask"]
		_check(correction_source.load_png_from_buffer(FileAccess.get_file_as_bytes(correction_path)) == OK, "Decode neckline data mask")
		correction_image.convert(Image.FORMAT_RGBA8)
		correction_source.convert(Image.FORMAT_RGBA8)
		_check(correction_image.get_data() == correction_source.get_data(), "Neckline data mask imports without color loss")
		var skin_point: Vector2i = case["skin"]
		var shirt_point: Vector2i = case["shirt"]
		_check(correction_image.get_pixelv(skin_point).r > 0.5, "Exposed neck skin is included: " + case["model"])
		_check(correction_image.get_pixelv(shirt_point).r == 0.0, "Shirt remains outside neck correction: " + case["model"])
		var confined := true
		var covered := 0
		var collar_covered := 0
		var cutout_covered := 0
		for y in correction_image.get_height():
			for x in correction_image.get_width():
				var pixel := correction_image.get_pixel(x, y)
				if pixel.a != 1.0:
					confined = false
				if pixel.r > 0.0:
					covered += 1
					if x < 340 or x >= 390 or y < 210 or y >= 255:
						confined = false
				if pixel.g > 0.0:
					collar_covered += 1
					var collar_bounds := Rect2i(339, 216, 15, 6) if case["model"] == "male" else Rect2i(325, 230, 29, 6)
					if not collar_bounds.has_point(Vector2i(x, y)):
						confined = false
				if pixel.b > 0.0:
					cutout_covered += 1
					var cutout_bounds := Rect2i(338, 215, 21, 10) if case["model"] == "male" else Rect2i(323, 229, 23, 8)
					if not cutout_bounds.has_point(Vector2i(x, y)):
						confined = false
		_check(confined and covered > 0 and collar_covered > 0 and cutout_covered > 0, "Neck and collar corrections stay inside their intended regions: " + case["model"])
		_check(correction_image.get_pixelv(shirt_point).g == 0.0 and correction_image.get_pixelv(shirt_point).b == 0.0, "Shirt remains outside collar correction: " + case["model"])
		var head_color: Vector3 = (head.material as ShaderMaterial).get_shader_parameter("skin_color")
		var body_color: Vector3 = body_material.get_shader_parameter("skin_color")
		_check(head_color == body_color and not body_material.get_shader_parameter("original_skin"), "Head and neck receive the same selected complexion")
		appearance.call("_set_option", "skin_color", "fair")
		_check(body_material.get_shader_parameter("original_skin"), "Original fair artwork remains untinted")
	for sex in ["boy", "girl"]:
		appearance.call("open", "phalantas", sex)
		for style in data["hair_styles"]:
			appearance.call("_set_option", "hair_style", style["id"])
			_check(appearance.call("is_valid_choice"), "Both models support hairstyle " + style["id"])
			var model := "male" if sex == "boy" else "female"
			var head_data: Dictionary = data["parts"][model][style["id"]]
			var body_data: Dictionary = data["body"][model]
			var head_material := head.material as ShaderMaterial
			_check(head.texture.resource_path == ASSETS + head_data["image"] and (head_material.get_shader_parameter("material_mask") as Texture2D).resource_path == ASSETS + head_data["mask"], "Hairstyle uses its matching image and mask")
			_check(head_material.get_shader_parameter("refine_hair_edges") == head_data.get("refine_hair_edges", false), "Hair-edge refinement follows the model configuration")
			if style["id"] in ["punk", "crop", "bald"]:
				_check(not head_material.get_shader_parameter("refine_hair_edges"), "Shaved hairstyle is protected from hair-edge refinement: " + style["id"])
			for view in ["full", "face"]:
				appearance.call("_set_view", view)
				var head_eye := head.position + Vector2(head_data["eyes"][0][0] / head_data["width"], head_data["eyes"][0][1] / head_data["height"]) * head.size
				var body_eye := body.position + Vector2(body_data["eyes"][0][0] / body_data["width"], body_data["eyes"][0][1] / body_data["height"]) * body.size
				_check(head_eye.distance_to(body_eye) < 0.01 and head.texture.get_size() == Vector2(512, 512), "Native head and eye anchors align in %s: %s %s" % [view, sex, style["id"]])
			for collection in [["eye_color", "eye_colors"], ["skin_color", "skin_colors"], ["eye_shape", "eye_shapes"]]:
				for option in data[collection[1]]:
					var before: Dictionary = appearance.get("profile").duplicate()
					appearance.call("_set_option", collection[0], option["id"])
					var after: Dictionary = appearance.get("profile")
					_check(after[collection[0]] == option["id"], "Option selectable: " + option["id"])
					if collection[0] == "eye_shape":
						_check(is_equal_approx(float((head.material as ShaderMaterial).get_shader_parameter("eye_scale")), float(option["scale"])), "Eye shape uses the configured deformation")
					elif collection[0] in ["eye_color", "skin_color"]:
						var selected := Color(option["hex"])
						var expected := Vector3(selected.r, selected.g, selected.b)
						_check(head_material.get_shader_parameter(collection[0]) == expected, "Selected color reaches the head material: " + option["id"])
						if collection[0] == "skin_color":
							_check((body.material as ShaderMaterial).get_shader_parameter("skin_color") == expected, "Selected complexion reaches the body material: " + option["id"])
					for key in before:
						if key != collection[0]:
							_check(before[key] == after[key], "Selection preserves " + str(key))
			if style["id"] != "bald":
				for option in data["hair_colors"]:
					appearance.call("_set_option", "hair_color", option["id"])
					_check(appearance.get("profile")["hair_color"] == option["id"], "Hair color selectable: " + option["id"])
					var selected := Color(option["hex"])
					_check(head_material.get_shader_parameter("hair_color") == Vector3(selected.r, selected.g, selected.b), "Selected hair color reaches the material")
	appearance.call("_set_option", "hair_style", "classic")
	appearance.call("_set_option", "hair_color", "copper")
	appearance.call("_set_option", "hair_style", "bald")
	_check((appearance.find_child("Swatch_hair_copper", true, false) as Button).disabled, "Bald disables hair colors")
	appearance.call("_set_option", "hair_style", "classic")
	_check(appearance.get("profile")["hair_color"] == "copper", "Bald preserves the previous color")
	var before_view: Dictionary = appearance.get("profile").duplicate()
	appearance.call("_set_view", "face")
	_check(appearance.get("profile") == before_view and appearance.find_child("ModularPreview", true, false).get("view_mode") == "face", "Portrait shares the same profile")
	var frame := appearance.find_child("PortraitFrame", true, false) as Panel
	_check(frame.visible and (appearance.find_child("View_face", true, false) as Button).button_pressed, "Portrait displays its frame and active view button")
	appearance.call("_set_view", "full")
	_check(not frame.visible and (appearance.find_child("View_full", true, false) as Button).button_pressed, "Full-body view hides the portrait frame")
	appearance.call("_randomize")
	_check(appearance.call("is_valid_choice") and appearance.get("profile")["clan_id"] == "phalantas" and appearance.get("profile")["sex"] == "female", "Random affects appearance only")
	appearance.call("_reset")
	_check(appearance.get("profile")["hair_style"] == "classic" and appearance.get("profile")["skin_color"] == "fair", "Reset restores only appearance defaults")
	var saved_profile: Dictionary = appearance.get("profile").duplicate()
	var invalid_profile: Dictionary = saved_profile.duplicate()
	invalid_profile["clan_id"] = "hire"
	appearance.set("profile", invalid_profile)
	_check(not appearance.call("is_valid_choice"), "Invalid profiles cannot be confirmed")
	appearance.set("profile", saved_profile)
	var textures: Dictionary = preview.get("_textures")
	for key in ["mask", "neck_mask"]:
		var mask_path: String = data["body"][saved_profile["sex"]][key]
		var saved_mask: Texture2D = textures[mask_path]
		textures[mask_path] = null
		appearance.call("refresh")
		_check(not appearance.call("is_valid_choice") and (appearance.find_child("ModularHint", true, false) as Label).text == TranslationServer.translate("modular.error.assets"), "Missing artwork blocks confirmation with a visible error")
		_check(head.texture == null and body.texture == null, "Missing artwork does not display mismatched parts")
		textures[mask_path] = saved_mask
		appearance.call("refresh")
	appearance.call("_set_option", "eye_color", "blue")
	appearance.call("open", "phalantas", "girl")
	_check(appearance.get("profile")["eye_color"] == "blue", "Returning to the same character preserves choices")
	appearance.call("open", "portos", "girl")
	_check(appearance.get("profile")["skin_color"] == "dark" and appearance.get("profile")["eye_color"] == "brown", "Changing clan initializes its defaults")
	creation.set("_confirmed_clan", "portos")
	for viewport_size in [Vector2i(1280, 720), Vector2i(1920, 1080), Vector2i(1917, 926), Vector2i(1366, 768)]:
		root.size = viewport_size
		root.content_scale_size = viewport_size
		for locale in ["es", "en"]:
			root.get_node("GameLocale").set_locale(locale)
			await process_frame
			await process_frame
			_check((appearance.find_child("ModularCaption", true, false) as Label).text == TranslationServer.translate("modular.caption").to_upper(), "Caption uses localized uppercase: " + locale)
			_check((appearance.find_child("ModularPreviewClan", true, false) as Label).text == catalog["clans"].filter(func(clan: Dictionary) -> bool: return clan["id"] == appearance.get("profile")["clan_id"])[0]["name"], "Preview displays selected clan: " + locale)
			for group in [["style", "hair_styles"], ["hair", "hair_colors"], ["eye", "eye_colors"], ["skin", "skin_colors"], ["shape", "eye_shapes"]]:
				for option in data[group[1]]:
					var key: String = "modular." + group[0] + "." + option["id"]
					_check(TranslationServer.translate(key) != key, "Translated option: " + key + " " + locale)
			var bounds := Rect2(Vector2.ZERO, creation.get_viewport_rect().size)
			var board := appearance.find_child("ModularArtboard", true, false) as Control
			var footer := creation.find_child("CreationFooter", true, false) as Control
			_check(bounds.encloses(board.get_global_rect()) and not board.get_global_rect().intersects(footer.get_global_rect()), "Artboard and footer fit: %s %s" % [viewport_size, locale])
			for control_name in ["Preset_braid", "Swatch_hair_green", "Swatch_eye_black", "Swatch_skin_ebony", "Shape_open", "Modular_random", "View_face"]:
				var control := appearance.find_child(control_name, true, false) as Control
				_check(board.get_global_rect().grow(0.1).encloses(control.get_global_rect()), "Visible controls fit artboard: %s (%s / %s)" % [control_name, control.get_global_rect(), board.get_global_rect()])
			for group in ["_style_buttons", "_shape_buttons", "_view_buttons"]:
				for button in appearance.get(group).values():
					_check(button.size.x + 0.1 >= button.get_combined_minimum_size().x, "Translated button fits: %s %s" % [button.name, locale])
	creation.call("_on_next_pressed")
	await process_frame
	_check(creation.get("_stage") == "appearance" and (appearance.find_child("AppearanceSheetPending", true, false) as Label).visible, "Ficha remains unavailable")
	_check(not (appearance.find_child("ModularArtboard", true, false) as Control).get_global_rect().intersects((creation.find_child("CreationFooter", true, false) as Control).get_global_rect()), "Pending message does not obscure navigation")
	creation.call("_on_back_pressed")
	_check(creation.get("_stage") == "selector", "Back returns to clan selection")
	_check(veil.visible, "Clan selector retains the shared background treatment")
	var quiz := creation.find_child("ClanQuestionnaire", true, false)
	quiz.set("result", {"recommendations": ["orfeo"], "leaders": ["orfeo"]})
	quiz.set("mode", "results")
	creation.call("_show_questionnaire")
	_check(not veil.visible, "Questionnaire retains its existing background")
	creation.call("_on_questionnaire_choose", "orfeo")
	_check(creation.get("_stage") == "appearance" and appearance.get("profile")["clan_id"] == "orfeo", "Questionnaire enters modular appearance")
	creation.call("_on_back_pressed")
	_check(creation.get("_stage") == "quiz", "Modular appearance returns to questionnaire")
	scene.queue_free()
	await process_frame
	print("MODULAR_APPEARANCE_V2_REGRESSION=" + ("PASS" if failures == 0 else "FAIL (%d)" % failures))
	quit(0 if failures == 0 else 1)
