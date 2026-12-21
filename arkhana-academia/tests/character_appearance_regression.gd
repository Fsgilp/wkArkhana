extends SceneTree

const SCENE_PATH := "res://game/gui/character_creation/character_creation.tscn"
const APPEARANCE := preload("res://game/gui/character_creation/character_appearance.gd")
var failures := 0


func _initialize() -> void:
	create_timer(60).timeout.connect(func() -> void: push_error("Appearance regression timed out."); quit(1))
	call_deferred("_run")


func _check(condition: bool, message: String) -> void:
	if not condition:
		failures += 1
		push_error("[FAIL] " + message)


func _run() -> void:
	await process_frame
	var scene := load(SCENE_PATH) as PackedScene
	var layer := scene.instantiate()
	root.add_child(layer)
	current_scene = layer
	await process_frame
	await process_frame
	var creation := layer.get_node("CharacterCreation")
	var appearance := creation.find_child("AppearancePage", true, false)
	var selector := creation.find_child("DirectClanSelector", true, false)
	var name_input := creation.find_child("CharacterName", true, false) as LineEdit
	name_input.text = "Ada"
	creation.call("_select_difficulty", "hard")
	creation.call("_on_next_pressed")
	creation.call("_select_clan_method", "direct")
	selector.call("inspect", "phalantas")
	creation.call("_on_next_pressed")
	await process_frame
	_check(creation.get("_stage") == "appearance" and appearance.visible, "Confirming Phalantas opens appearance")
	_check(not (creation.find_child("CreationScreenVeil", true, false) as TextureRect).visible, "Approved appearance keeps its original background")
	_check(creation.get("_confirmed_clan") == "phalantas" and name_input.text == "Ada" and creation.get("_difficulty") == "hard", "Identity and clan remain in the draft")
	var figure := appearance.find_child("AppearanceFigure", true, false) as TextureRect
	var paths := {
		"base_academy": "res://assets/ui/character_creation/alumnos_base_atlas.webp",
		"base_expedition": "res://assets/ui/character_creation/field_previews/phalantas_expedicion_atlas.webp",
		"alt02_academy": "res://assets/ui/character_creation/appearance/phalantas/alt02_academy.webp",
		"alt02_expedition": "res://assets/ui/character_creation/appearance/phalantas/alt02_expedition.webp",
		"alt03_academy": "res://assets/ui/character_creation/appearance/phalantas/alt03_academy.webp",
		"alt03_expedition": "res://assets/ui/character_creation/appearance/phalantas/alt03_expedition.webp"
	}
	var manifest_file := FileAccess.open("res://assets/ui/character_creation/data/appearance_pilot_manifest.json", FileAccess.READ)
	var manifest: Dictionary = JSON.parse_string(manifest_file.get_as_text())
	for preset in manifest["presets"]:
		for attire in ["academy", "expedition"]:
			var path: String = paths[preset["id"] + "_" + attire]
			var texture := load(path) as Texture2D
			_check(FileAccess.get_sha256(path) == preset["outfits"][attire]["sha256"], "Pilot atlas matches supplied manifest hash")
			_check(texture != null and texture.get_size() == Vector2(1536, 1024) and texture.get_image().detect_alpha() != Image.ALPHA_NONE, "Pilot atlas has expected size and transparency: " + path)
	for sex in ["boy", "girl"]:
		appearance.call("open", "phalantas", sex)
		for id in ["base", "alt02", "alt03"]:
			appearance.call("_select_preset", id)
			for attire in ["academy", "expedition"]:
				appearance.call("_select_outfit", attire)
				var atlas := figure.texture as AtlasTexture
				var rect := Rect2(0 if sex == "boy" else 768, 0, 768, 1024)
				_check(atlas != null and atlas.atlas.resource_path == paths[id + "_" + attire] and atlas.region == rect, "%s %s %s displays correct atlas region" % [sex, id, attire])
				_check(appearance.get("preset_id") == id and appearance.get("outfit") == attire and figure.modulate == Color.WHITE, "Outfit preview preserves preset and has no tint")
	appearance.call("open", "phalantas", "boy")
	appearance.call("_select_preset", "alt02")
	appearance.call("_select_outfit", "expedition")
	creation.call("_on_back_pressed")
	creation.call("_on_next_pressed")
	_check(appearance.get("preset_id") == "alt02" and appearance.get("outfit") == "expedition", "Returning to the same identity preserves appearance")
	creation.call("_on_next_pressed")
	_check((appearance.find_child("AppearanceSheetPending", true, false) as Label).visible and creation.get("_stage") == "appearance", "Continue reports sheet is unavailable without changing systems")
	appearance.call("_reset_preset")
	_check(appearance.get("preset_id") == "base" and appearance.get("outfit") == "expedition", "Reset restores only preset")
	creation.call("_on_back_pressed")
	selector.call("inspect", "aldaleon")
	creation.call("_on_next_pressed")
	_check(creation.get("_stage") == "selector" and creation.get("_confirmed_clan") == "aldaleon", "Other clans retain their existing flow")
	selector.call("inspect", "phalantas")
	creation.call("_on_next_pressed")
	_check(appearance.get("preset_id") == "base", "Changing clan invalidates the former preset")
	appearance.call("_select_preset", "alt03")
	creation.call("_on_back_pressed")
	creation.call("_on_back_pressed")
	creation.call("_on_back_pressed")
	creation.call("_select_girl")
	creation.call("_on_next_pressed")
	creation.call("_select_clan_method", "direct")
	selector.call("inspect", "phalantas")
	creation.call("_on_next_pressed")
	_check(appearance.get("preset_id") == "base", "Changing sex invalidates the former preset")
	for viewport_size in [Vector2i(1280, 720), Vector2i(1920, 1080)]:
		root.size = viewport_size
		root.content_scale_size = viewport_size
		for locale in ["es", "en"]:
			root.get_node("GameLocale").set_locale(locale)
			await process_frame
			await process_frame
			var bounds := Rect2(Vector2.ZERO, creation.get_viewport_rect().size)
			var footer := creation.find_child("CreationFooter", true, false) as Control
			_check(bounds.encloses(appearance.get_global_rect()) and not appearance.get_global_rect().intersects(footer.get_global_rect()), "Appearance fits screen and footer")
			for id in ["base", "alt02", "alt03"]:
				var button := appearance.find_child("Preset_" + id, true, false) as Button
				_check(button != null and button.icon != null and button.text != "" and button.size.x >= button.get_combined_minimum_size().x, "Preset portrait and translated text fit")
			_check(figure.texture != null and figure.stretch_mode == TextureRect.STRETCH_KEEP_ASPECT_CENTERED, "Figure keeps aspect ratio")
	var textures: Dictionary = appearance.get("_textures")
	var missing: Texture2D = textures["alt02"]["expedition"]
	textures["alt02"]["expedition"] = null
	appearance.call("refresh")
	_check((appearance.find_child("Preset_alt02", true, false) as Button).disabled and (appearance.find_child("AppearanceNotice", true, false) as Label).text == TranslationServer.translate("appearance.outfit.unavailable"), "Missing artwork disables its preset and explains why")
	appearance.call("_select_preset", "alt02")
	_check(appearance.get("preset_id") == "base", "Unavailable art cannot be selected")
	textures["alt02"]["expedition"] = missing
	appearance.call("refresh")
	var quiz := creation.find_child("ClanQuestionnaire", true, false)
	quiz.set("result", {"recommendations": ["phalantas"], "leaders": ["phalantas"]})
	quiz.set("mode", "results")
	creation.call("_show_questionnaire")
	creation.call("_on_questionnaire_choose", "phalantas")
	_check(creation.get("_stage") == "appearance" and creation.get("_confirmed_clan") == "phalantas", "Choosing Phalantas from results opens appearance")
	creation.call("_on_back_pressed")
	_check(creation.get("_stage") == "quiz" and quiz.get("mode") == "results", "Appearance returns to questionnaire results")
	var configured_page := APPEARANCE.new()
	layer.add_child(configured_page)
	var catalog: Dictionary = selector.get("catalog")
	_check(configured_page.setup(creation.get("_font"), func(_control: Control, _key: String) -> void: pass, catalog), "Appearance initializes from the approved catalogue")
	configured_page.open("phalantas", "boy")
	for id in ["base", "alt02", "alt03"]:
		var button := configured_page.find_child("Preset_" + id, true, false) as Button
		_check(button != null and not button.disabled, "Approved preset is available without a debug flag: " + id)
	for clan in catalog["clans"]:
		if clan["id"] != "phalantas":
			_check(not configured_page.supports_clan(clan["id"]), "Unconfigured clan is unavailable: " + clan["id"])
	var test_profile: Dictionary = manifest.duplicate(true)
	test_profile["clan_id"] = "irio"
	test_profile["default_preset_id"] = "alt02"
	test_profile["presets"][0]["sexes"] = ["boy"]
	test_profile["presets"][1]["sex_traits"] = {"girl": {"hair_color_id": "brown", "eye_color_id": "brown", "skin_tone_id": "warm_fair"}}
	_check(configured_page._validate_profile("irio", test_profile), "A second approved profile follows the same configuration contract")
	configured_page.get("_profiles")["irio"] = test_profile
	configured_page.open("irio", "girl")
	_check(configured_page.preset_id == "alt02" and configured_page.is_valid_choice(), "Another configured clan uses its own default preset")
	_check((configured_page.find_child("AppearanceHeading", true, false) as Label).text.begins_with("Irio") and (configured_page.find_child("AppearanceEmblem", true, false) as TextureRect).texture.resource_path.ends_with("irio.png"), "Configured clan uses its own name and emblem")
	_check((configured_page.find_child("Preset_base", true, false) as Button).disabled and (configured_page.find_child("Preset_base", true, false) as Button).icon == null, "A preset restricted to the other sex is unavailable and has no portrait")
	_check((configured_page.find_child("Trait_hair", true, false) as Button).text.ends_with(TranslationServer.translate("appearance.hair.brown")), "Configured sex-specific traits are displayed")
	configured_page._select_preset("alt03")
	configured_page._reset_preset()
	_check(configured_page.preset_id == "alt02", "Reset uses the configured default")
	var unapproved: Dictionary = test_profile.duplicate(true)
	unapproved["status"] = "candidate"
	_check(not configured_page._validate_profile("irio", unapproved), "Unapproved configuration is rejected")
	_check(not configured_page._validate_profile("aldaleon", test_profile), "A profile cannot be assigned to another clan")
	configured_page.free()
	layer.queue_free()
	await process_frame
	print("CHARACTER_APPEARANCE_REGRESSION=" + ("PASS" if failures == 0 else "FAIL (%d)" % failures))
	quit(0 if failures == 0 else 1)
