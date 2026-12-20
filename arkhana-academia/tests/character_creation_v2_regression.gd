extends SceneTree

const CREATION_SCENE_PATH := "res://game/gui/character_creation/character_creation.tscn"
const MAIN_MENU_SCENE_PATH := "res://game/gui/main_menu/main_menu.tscn"
const STRINGS_PATH := "res://assets/ui/character_creation/data/character_creation_strings.csv"

var _failures := 0
var _creation_layer: CanvasLayer
var _creation: Control


func _initialize() -> void:
	create_timer(60.0).timeout.connect(func() -> void:
		push_error("Character creation regression timed out.")
		quit(1)
	)
	call_deferred("_run")


func _run() -> void:
	await process_frame
	var initial_saves := _snapshot_saves()
	var scene := load(CREATION_SCENE_PATH) as PackedScene
	if not _expect(scene != null, "Native character creation scene loads"):
		_finish()
		return

	_creation_layer = scene.instantiate() as CanvasLayer
	if not _expect(_creation_layer != null and _creation_layer.layer > 20, "Character creation uses an isolated screen-space layer"):
		_finish()
		return
	root.add_child(_creation_layer)
	current_scene = _creation_layer
	_creation = _creation_layer.get_node("CharacterCreation") as Control
	await process_frame
	await process_frame
	TranslationServer.set_locale("es")
	_creation.call("_refresh_text")

	var background := _creation.find_child("AcademySalonBackground", true, false) as TextureRect
	var portrait := _creation.find_child("CharacterPortrait", true, false) as TextureRect
	var name_input := _creation.find_child("CharacterName", true, false) as LineEdit
	var boy := _creation.find_child("BoyButton", true, false) as Button
	var girl := _creation.find_child("GirlButton", true, false) as Button
	var next_button := _creation.find_child("NextButton", true, false) as Button
	var context_help := _creation.find_child("ContextHelp", true, false) as PanelContainer
	if not _expect(
		background != null
		and background.texture != null
		and portrait != null
		and portrait.texture is AtlasTexture
		and name_input != null
		and boy != null
		and girl != null
		and next_button != null,
		"Salon, one atlas split between boy/girl and native identity controls exist"
	):
		_finish()
		return
	await create_timer(0.3).timeout
	if not _expect(name_input.has_focus() and not context_help.visible, "Initial focus does not show help before interaction"):
		_finish()
		return
	var gui: Control = root.get_node("G").gui
	root.get_node("G").show_interface()
	if not _expect(not gui.visible, "Popochiu GUI stays hidden throughout creation"):
		_finish()
		return

	if not _expect(
		_creation.get("_difficulty") == "normal"
		and (_creation.find_child("NormalDifficulty", true, false) as Button).button_pressed
		and boy.button_pressed and not girl.button_pressed
		and next_button.disabled,
		"Initial selection is boy and Normal; an empty name cannot continue"
	):
		_finish()
		return

	for viewport_size in [Vector2i(1280, 720), Vector2i(1920, 1080)]:
		root.size = viewport_size
		root.content_scale_size = viewport_size
		await process_frame
		await process_frame
		var bounds := Rect2(Vector2.ZERO, _creation.get_viewport_rect().size)
		var identity_panel := _creation.find_child("IdentityPanel", true, false) as Control
		var portrait_panel := _creation.find_child("PortraitPanel", true, false) as Control
		var footer := _creation.find_child("CreationFooter", true, false) as Control
		var header := _creation.find_child("CreationHeader", true, false) as Control
		if not _expect(
			bounds.size.is_equal_approx(Vector2(viewport_size))
			and bounds.encloses(identity_panel.get_global_rect())
			and bounds.encloses(portrait_panel.get_global_rect())
			and bounds.encloses(footer.get_global_rect())
			and not identity_panel.get_global_rect().intersects(portrait_panel.get_global_rect())
			and not identity_panel.get_global_rect().intersects(footer.get_global_rect())
			and not identity_panel.get_global_rect().intersects(header.get_global_rect()),
			"Identity panels and footer fit without overlapping at %s" % str(viewport_size)
		):
			_finish()
			return
		for locale in ["es", "en"]:
			TranslationServer.set_locale(locale)
			_creation.call("_refresh_text")
			await process_frame
			await process_frame
			for control_name in [
				"NameLabel", "CharacterName", "SexLabel", "BoyButton", "GirlButton",
				"DifficultyLabel", "EasyDifficulty", "NormalDifficulty", "HardDifficulty"
			]:
				var control := _creation.find_child(control_name, true, false) as Control
				var min_size := control.get_combined_minimum_size()
				if not _expect(
					identity_panel.get_global_rect().encloses(control.get_global_rect())
					and control.size.x + 0.1 >= min_size.x
					and control.size.y + 0.1 >= min_size.y,
					"%s fits the identity panel in %s at %s" % [control_name, locale, str(viewport_size)]
				):
					_finish()
					return
			for control_name in ["BackButton", "MotionButton", "FullscreenButton", "NextButton"]:
				var control := _creation.find_child(control_name, true, false) as Control
				if not _expect(
					bounds.encloses(control.get_global_rect())
					and control.size.x + 0.1 >= control.get_combined_minimum_size().x,
					"%s remains visible in %s at %s" % [control_name, locale, str(viewport_size)]
				):
					_finish()
					return
	TranslationServer.set_locale("es")
	_creation.call("_refresh_text")
	var body_label := _creation.find_child("NameLabel", true, false) as Label
	var footer_button := _creation.find_child("BackButton", true, false) as Button
	var scale_to_720p := 1280.0 / 1920.0
	if not _expect(
		body_label.get_theme_font_size("font_size") * scale_to_720p >= 18.0
		and footer_button.get_theme_font_size("font_size") * scale_to_720p >= 16.0
		and boy.get_theme_font_size("font_size") * scale_to_720p >= 18.0,
		"Text sizes remain readable when the 1920x1080 canvas scales to 1280x720"
	):
		_finish()
		return

	var atlas_texture := portrait.texture as AtlasTexture
	if not _expect(
		atlas_texture.region == Rect2(0, 0, 768, 1024),
		"The boy portrait uses the first 768x1024 atlas region without duplicating the texture"
	):
		_finish()
		return

	girl.call("emit_signal", "pressed")
	await process_frame
	var girl_texture := portrait.texture as AtlasTexture
	if not _expect(
		girl_texture != null
		and girl_texture.region == Rect2(768, 0, 768, 1024)
		and girl_texture.atlas == atlas_texture.atlas
		and girl.button_pressed and not boy.button_pressed,
		"The girl preview switches to the second 768x1024 region"
	):
		_finish()
		return

	name_input.text = "Ada"
	name_input.text_changed.emit("Ada")
	for value in ["easy", "normal", "hard"]:
		_creation.call("_select_difficulty", value)
		await process_frame
		var chosen: String = str(_creation.get("_difficulty"))
		var selected: Button = _creation.find_child(value.capitalize() + "Difficulty", true, false)
		if not _expect(
			chosen == value and selected.button_pressed,
			"Difficulty control visibly selects " + value + " as a temporary draft choice"
		):
			_finish()
			return
	_creation.set("_difficulty", "normal")
	_creation.call("_update_difficulty")
	if not _expect(
		not next_button.disabled,
		"A non-empty name enables navigation to Clan"
	):
		_finish()
		return

	var focused := root.gui_get_focus_owner()
	if is_instance_valid(focused):
		focused.release_focus()
	for viewport_size in [Vector2i(1280, 720), Vector2i(1920, 1080)]:
		root.size = viewport_size
		root.content_scale_size = viewport_size
		await process_frame
		for control_name in ["CharacterName", "BoyButton", "GirlButton", "EasyDifficulty", "NormalDifficulty", "HardDifficulty"]:
			var control := _creation.find_child(control_name, true, false) as Control
			control.grab_focus()
			await create_timer(0.3).timeout
			await process_frame
			var help := _creation.find_child("ContextHelp", true, false) as PanelContainer
			var help_text := _creation.find_child("ContextHelpText", true, false) as RichTextLabel
			if not _expect(
				control.has_focus()
				and help.visible
				and help.mouse_filter == Control.MOUSE_FILTER_IGNORE
				and help_text.text == TranslationServer.translate(control.get_meta("help_key"))
				and Rect2(Vector2.ZERO, _creation.get_viewport_rect().size).encloses(help.get_global_rect()),
				"Keyboard help for %s fits at %s" % [control_name, str(viewport_size)]
			):
				_finish()
				return
			if viewport_size == Vector2i(1920, 1080) and control_name == "CharacterName":
				var name_label := _creation.find_child("NameLabel", true, false) as Control
				var identity_panel := _creation.find_child("IdentityPanel", true, false) as Control
				var top_margin := name_label.get_global_rect().position.y - identity_panel.get_global_rect().position.y
				var bottom_margin := identity_panel.get_global_rect().end.y - help.get_global_rect().end.y
				if not _expect(
					not help.get_global_rect().intersects(name_label.get_global_rect())
					and identity_panel.get_global_rect().encloses(help.get_global_rect())
					and absf(top_margin - bottom_margin) <= 40.0,
					"Identity fields and name help form a visually centered group (margins %.1f / %.1f)" % [top_margin, bottom_margin]
				):
					_finish()
					return
	var escape := InputEventKey.new()
	escape.keycode = KEY_ESCAPE
	escape.pressed = true
	root.push_input(escape)
	await process_frame
	if not _expect(
		not (_creation.find_child("ContextHelp", true, false) as Control).visible,
		"Escape hides contextual help"
	):
		_finish()
		return
	boy.mouse_entered.emit()
	await create_timer(0.3).timeout
	if not _expect(
		(_creation.find_child("ContextHelp", true, false) as Control).visible,
		"Hovering a control shows contextual help"
	):
		_finish()
		return
	boy.mouse_exited.emit()
	if not _expect(
		not (_creation.find_child("ContextHelp", true, false) as Control).visible,
		"Leaving a control hides contextual help"
	):
		_finish()
		return

	next_button.emit_signal("pressed")
	await process_frame
	var clan_page := _creation.find_child("ClanPage", true, false) as Control
	var direct := _creation.find_child("DirectMethod", true, false) as Button
	var quiz := _creation.find_child("QuizMethod", true, false) as Button
	var draft_hint := _creation.find_child("DraftClanHint", true, false) as Label
	await create_timer(0.3).timeout
	if not _expect(
		clan_page != null
		and clan_page.visible
		and direct != null
		and quiz != null
		and draft_hint != null
		and str(direct.text).find("Prototipo") == -1
		and str(draft_hint.text).find("cuestionario") >= 0
		and direct.has_focus()
		and not direct.button_pressed and not quiz.button_pressed
		and not context_help.visible,
		"Clan method step starts with focus but no automatic help"
	):
		_finish()
		return

	for viewport_size in [Vector2i(1280, 720), Vector2i(1920, 1080)]:
		root.size = viewport_size
		root.content_scale_size = viewport_size
		await process_frame
		await process_frame
		var bounds := Rect2(Vector2.ZERO, _creation.get_viewport_rect().size)
		var panel := _creation.find_child("ClanPanel", true, false) as Control
		var footer := _creation.find_child("CreationFooter", true, false) as Control
		var title := _creation.find_child("ClanMethodTitle", true, false) as Control
		var help_space := _creation.find_child("ClanHelpSpace", true, false) as Control
		for locale in ["es", "en"]:
			TranslationServer.set_locale(locale)
			_creation.call("_refresh_text")
			await process_frame
			await process_frame
			if not _expect(
				bounds.encloses(panel.get_global_rect())
				and panel.get_global_rect().encloses(direct.get_global_rect())
				and panel.get_global_rect().encloses(quiz.get_global_rect())
				and panel.get_global_rect().encloses(draft_hint.get_global_rect())
				and not direct.get_global_rect().intersects(quiz.get_global_rect())
				and not panel.get_global_rect().intersects(footer.get_global_rect())
				and direct.size.y + 0.1 >= direct.get_combined_minimum_size().y
				and quiz.size.y + 0.1 >= quiz.get_combined_minimum_size().y
				and direct.size.y >= panel.size.y * 0.30
				and is_equal_approx(direct.size.y, quiz.size.y),
				"Clan controls fill the panel in %s without overlapping at %s" % [locale, str(viewport_size)]
			):
				_finish()
				return
			for control in [direct, quiz]:
				control.mouse_entered.emit()
				await create_timer(0.3).timeout
				await process_frame
				await process_frame
				if not _expect(
					context_help.visible
					and (_creation.find_child("ContextHelpText", true, false) as RichTextLabel).text == TranslationServer.translate(control.get_meta("help_key"))
					and help_space.get_global_rect().encloses(context_help.get_global_rect())
					and not context_help.get_global_rect().intersects(title.get_global_rect())
					and not context_help.get_global_rect().intersects(direct.get_global_rect())
					and not context_help.get_global_rect().intersects(quiz.get_global_rect())
					and not context_help.get_global_rect().intersects(draft_hint.get_global_rect()),
					"Hovered clan help has its own space in %s at %s" % [locale, str(viewport_size)]
				):
					_finish()
					return
				control.mouse_exited.emit()
	TranslationServer.set_locale("es")
	_creation.call("_refresh_text")
	quiz.emit_signal("pressed")
	await process_frame
	if not _expect(
		_creation.get("_stage") == "quiz" and quiz.button_pressed and not direct.button_pressed and next_button.disabled,
		"Quiz opens without assigning a clan or starting a game"
	):
		_finish()
		return
	_creation.call("_on_back_pressed")
	await process_frame
	if is_instance_valid(root.gui_get_focus_owner()):
		root.gui_get_focus_owner().release_focus()
	for control in [direct, quiz]:
		control.grab_focus()
		await create_timer(0.3).timeout
		await process_frame
		var help := _creation.find_child("ContextHelp", true, false) as PanelContainer
		var help_text := _creation.find_child("ContextHelpText", true, false) as RichTextLabel
		if not _expect(
			help.visible
			and help_text.text == TranslationServer.translate(control.get_meta("help_key"))
			and Rect2(Vector2.ZERO, _creation.get_viewport_rect().size).encloses(help.get_global_rect()),
			"Clan method help is localized and stays inside the viewport"
		):
			_finish()
			return
	direct.emit_signal("pressed")
	await process_frame
	var selector := _creation.find_child("DirectClanSelector", true, false) as Control
	var figure := _creation.find_child("ClanFigure", true, false) as TextureRect
	var field := _creation.find_child("FieldOutfit", true, false) as Button
	var academy := _creation.find_child("AcademyOutfit", true, false) as Button
	if not _expect(selector.visible and _creation.get("_stage") == "selector" and _creation.get("_confirmed_clan") == "", "Direct method opens the catalogue without confirming a clan"):
		_finish()
		return
	field.emit_signal("pressed")
	var previews: Dictionary = selector.get("previews")
	var catalog: Dictionary = selector.get("catalog")
	var expected_ids := ["phalantas", "helena", "kali", "irio", "orfeo", "alauri", "vessa", "aldaleon", "brisea", "portos", "dominari", "vendhimia", "firan", "orestes"]
	var catalog_ids: Array = []
	for clan: Dictionary in catalog["clans"]:
		catalog_ids.append(clan["id"])
	if not _expect(catalog_ids == expected_ids and previews.size() == 14, "Exactly the 14 authorized clan IDs match the visual catalogue"):
		_finish()
		return
	for viewport_size in [Vector2i(1280, 720), Vector2i(1920, 1080)]:
		root.size = viewport_size
		root.content_scale_size = viewport_size
		for locale in ["es", "en"]:
			TranslationServer.set_locale(locale)
			_creation.call("_refresh_text")
			await process_frame
			await process_frame
			var bounds := Rect2(Vector2.ZERO, _creation.get_viewport_rect().size)
			var list := selector.find_child("ClanCatalog", true, false) as ScrollContainer
			var details := selector.find_child("ClanDetailsPanel", true, false) as Control
			var preview := selector.find_child("ClanPreview", true, false) as Control
			var footer := _creation.find_child("CreationFooter", true, false) as Control
			if not _expect(
				bounds.encloses(selector.get_global_rect())
				and not list.get_global_rect().intersects(details.get_global_rect())
				and not details.get_global_rect().intersects(preview.get_global_rect())
				and not selector.get_global_rect().intersects(footer.get_global_rect())
				and preview.get_global_rect().encloses(figure.get_global_rect())
				and list.follow_focus,
				"Selector columns and footer fit in %s at %s" % [locale, str(viewport_size)]
			):
				_finish()
				return
			for clan: Dictionary in catalog["clans"]:
				var id: String = clan["id"]
				var clan_button := selector.find_child("Clan_" + id, true, false) as Button
				var emblem_path := "res://assets/ui/character_creation/emblems/" + id + ".png"
				var text_width := clan_button.get_theme_font("font").get_string_size(clan_button.text, HORIZONTAL_ALIGNMENT_LEFT, -1, clan_button.get_theme_font_size("font_size")).x
				if not _expect(
					clan_button.icon != null
					and clan_button.icon.resource_path == emblem_path
					and clan_button.text == clan["name"]
					and clan_button.size.x >= text_width + 88.0 + 16.0
					and clan_button.get_global_rect().position.x >= list.get_global_rect().position.x
					and clan_button.get_global_rect().end.x <= list.get_global_rect().end.x,
					"Clan name and emblem fit the list for %s in %s at %s" % [id, locale, str(viewport_size)]
				):
					_finish()
					return
				clan_button.emit_signal("pressed")
				await process_frame
				await process_frame
				var detail_heading := selector.find_child("ClanDetailHeading", true, false) as HBoxContainer
				var detail_icon := detail_heading.find_child("Emblem_" + id, true, false) as TextureRect
				var detail_name := detail_heading.find_child("ClanDetailName", true, false) as Label
				if not _expect(
					detail_icon != null and detail_icon.texture == clan_button.icon
					and detail_heading.size.x >= detail_heading.get_combined_minimum_size().x
					and details.get_global_rect().encloses(detail_heading.get_global_rect())
					and not detail_icon.get_global_rect().intersects(detail_name.get_global_rect()),
					"Clan detail name and emblem fit for %s in %s at %s" % [id, locale, str(viewport_size)]
				):
					_finish()
					return
				var key := "CLAN_" + str(clan["id"]).to_upper() + "_"
				var required := ["ALIAS", "DESCRIPTION", "CANONICAL_COLORS"]
				if clan["element"] != null:
					required.append("ELEMENT")
				for index in clan["bonuses"].size():
					required.append("BONUSES_" + str(index + 1))
				for index in clan["penalties"].size():
					required.append("PENALTIES_" + str(index + 1))
				for suffix in required:
					if not _expect(TranslationServer.translate(key + suffix) != key + suffix, "Translated clan detail exists: %s%s (%s)" % [key, suffix, locale]):
						_finish()
						return
	TranslationServer.set_locale("es")
	_creation.call("_refresh_text")
	root.size = Vector2i(1280, 720)
	root.content_scale_size = Vector2i(1280, 720)
	await process_frame
	await process_frame
	var last_clan := selector.find_child("Clan_orestes", true, false) as Button
	var clan_scroll := selector.find_child("ClanCatalog", true, false) as ScrollContainer
	last_clan.grab_focus()
	await process_frame
	await process_frame
	if not _expect(clan_scroll.scroll_vertical > 0 and last_clan.has_focus(), "Keyboard focus scrolls to the last clan at 1280x720"):
		_finish()
		return
	academy.grab_focus()
	var accept := InputEventAction.new()
	accept.action = "ui_accept"
	accept.pressed = true
	root.push_input(accept)
	accept = InputEventAction.new()
	accept.action = "ui_accept"
	accept.pressed = false
	root.push_input(accept)
	await process_frame
	if not _expect(selector.get("outfit") == "academy", "Keyboard activation changes outfit"):
		_finish()
		return
	field.grab_focus()
	await create_timer(0.3).timeout
	await process_frame
	await process_frame
	if not _expect(context_help.visible and Rect2(Vector2.ZERO, _creation.get_viewport_rect().size).encloses(context_help.get_global_rect()), "Clan outfit help is available on keyboard focus"):
		_finish()
		return
	root.push_input(escape)
	await process_frame
	if not _expect(not context_help.visible, "Escape hides selector help"):
		_finish()
		return
	field.mouse_entered.emit()
	await create_timer(0.3).timeout
	await process_frame
	if not _expect(context_help.visible, "Clan outfit help appears on mouse hover"):
		_finish()
		return
	field.mouse_exited.emit()
	field.emit_signal("pressed")
	for clan: Dictionary in catalog["clans"]:
		var id: String = clan["id"]
		var entry: Dictionary = previews[id]
		var path := "res://assets/ui/character_creation/field_previews/" + str(entry["asset"]).get_file()
		if not _expect(FileAccess.get_sha256(path) == entry["webp_sha256"], "Approved atlas hash matches: " + id):
			_finish()
			return
		var clan_button := selector.find_child("Clan_" + id, true, false) as Button
		clan_button.emit_signal("pressed")
		var detail_emblem := selector.find_child("Emblem_" + id, true, false) as TextureRect
		var emblem_path := "res://assets/ui/character_creation/emblems/" + id + ".png"
		var original_path := "res://docs/integration/clan_emblems_v1/assets/emblems/" + id + ".png"
		if not _expect(
			detail_emblem != null and detail_emblem.texture == clan_button.icon
			and detail_emblem.texture.get_size() == Vector2(512, 512)
			and detail_emblem.texture.get_image().get_pixel(0, 0).a == 0.0
			and detail_emblem.modulate == Color.WHITE
			and detail_emblem.texture_filter == CanvasItem.TEXTURE_FILTER_LINEAR
			and FileAccess.get_sha256(emblem_path) == FileAccess.get_sha256(original_path),
			"List and detail use the same unaltered approved emblem for " + id
		):
			_finish()
			return
		for selected_sex in ["boy", "girl"]:
			selector.call("set_sex", selected_sex)
			var texture := figure.texture as AtlasTexture
			var region: Array = entry["regions_px"][selected_sex]
			var expected := Rect2(float(region[0]), float(region[1]), float(region[2]), float(region[3]))
			if not _expect(
				texture != null and texture.atlas != null
				and texture.atlas.resource_path == path
				and texture.atlas.get_size() == Vector2(1536, 1024)
				and texture.region == expected
				and Rect2(Vector2.ZERO, texture.atlas.get_size()).encloses(texture.region),
				"%s %s displays the approved region" % [id, selected_sex]
			):
				_finish()
				return
	academy.emit_signal("pressed")
	if not _expect(figure.texture == girl_texture, "Academy outfit remains the shared generic female reference"):
		_finish()
		return
	var uniform_hashes := {
		"aldaleon_boy": "923c0ce24e517ad24a0425e2ed75d9374ffd136f1e9d07be078b466eae2f3275",
		"aldaleon_girl": "facef75f38973afbe242886febbc7789b5ef85fc5c74542bcb53c5dbadedd8a8",
		"portos_boy": "d932a26b87e091fd4a8ea5e592743c54fb09d57d377db1b509dab72726839f1d",
		"portos_girl": "897049241835ebb3f8f7dee8bb97df03582bfcab02696f8c572aa58ca17ae985"
	}
	for clan_id in ["aldaleon", "portos"]:
		selector.call("inspect", clan_id)
		for selected_sex in ["boy", "girl"]:
			selector.call("set_sex", selected_sex)
			var path := "res://assets/ui/character_creation/academy_uniforms/%s_%s_academy.png" % [clan_id, selected_sex]
			var key: String = clan_id + "_" + selected_sex
			if not _expect(
				figure.texture != null and figure.texture.resource_path == path
				and figure.texture.get_size() == Vector2(768, 1024)
				and FileAccess.get_sha256(path) == uniform_hashes[key]
				and figure.texture.get_image().get_pixel(0, 0).a == 0.0
				and figure.modulate == Color.WHITE and figure.self_modulate == Color.WHITE,
				"%s academic preview uses the supplied transparent image without tint" % key
			):
				_finish()
				return
			field.emit_signal("pressed")
			if not _expect(
				(figure.texture as AtlasTexture).atlas.resource_path == "res://assets/ui/character_creation/field_previews/%s_expedicion_atlas.webp" % clan_id,
				"%s field outfit remains the original clan atlas" % key
			):
				_finish()
				return
			academy.emit_signal("pressed")
			if not _expect(figure.texture.resource_path == path, "%s switches back to its academic preview" % key):
				_finish()
				return
	selector.call("inspect", "irio")
	selector.call("set_sex", "boy")
	if not _expect((figure.texture as AtlasTexture).region == Rect2(0, 0, 768, 1024), "Unchanged clans retain the common boy academy atlas"):
		_finish()
		return
	selector.call("set_sex", "girl")
	if not _expect(figure.texture == girl_texture, "Unchanged clans retain the common girl academy atlas"):
		_finish()
		return
	field.emit_signal("pressed")
	selector.call("set_sex", "girl")
	if not _expect((figure.texture as AtlasTexture).region == Rect2(752, 0, 784, 1024), "Irio uses its asymmetric girl region"):
		_finish()
		return
	next_button.emit_signal("pressed")
	selector.call("inspect", "orestes")
	if not _expect(_creation.get("_confirmed_clan") == "irio" and selector.get("inspected_id") == "orestes", "Inspecting another clan does not replace the confirmed draft"):
		_finish()
		return
	var back := _creation.find_child("BackButton", true, false) as Button
	back.emit_signal("pressed")
	await process_frame
	if not _expect(clan_page.visible and _creation.get("_confirmed_clan") == "irio", "Back returns to the method screen preserving the confirmed clan"):
		_finish()
		return
	back.emit_signal("pressed")
	await process_frame
	await create_timer(0.3).timeout
	var identity_visible := (_creation.find_child("IdentityPage", true, false) as Control).visible
	var preserved_name := name_input.text == "Ada"
	var preserved_girl: bool = _creation.get("_selected_sex") == "girl"
	var preserved_difficulty: bool = _creation.get("_difficulty") == "normal"
	if not _expect(
		identity_visible and preserved_name and preserved_girl and preserved_difficulty
		and name_input.has_focus() and not context_help.visible,
		"Returning from Clan preserves the draft without showing help automatically"
	):
		_finish()
		return
	boy.emit_signal("pressed")
	next_button.emit_signal("pressed")
	direct.emit_signal("pressed")
	await process_frame
	if not _expect(
		_creation.get("_confirmed_clan") == "irio"
		and (figure.texture as AtlasTexture).region == Rect2(0, 0, 768, 1024)
		and str(selector.get("inspected_id")) == "orestes",
		"Returning after changing sex refreshes the inspected clan without changing the confirmed draft"
	):
		_finish()
		return
	back.emit_signal("pressed")
	back.emit_signal("pressed")
	await process_frame
	girl.emit_signal("pressed")
	next_button.emit_signal("pressed")
	direct.emit_signal("pressed")
	selector.call("inspect", "aldaleon")
	academy.emit_signal("pressed")
	next_button.emit_signal("pressed")
	selector.call("inspect", "portos")
	if not _expect(_creation.get("_confirmed_clan") == "aldaleon", "Inspecting Portos does not replace the confirmed Aldaleon draft"):
		_finish()
		return
	back.emit_signal("pressed")
	back.emit_signal("pressed")
	await process_frame
	if not _expect(
		portrait.texture.resource_path.ends_with("aldaleon_girl_academy.png")
		and name_input.text == "Ada" and _creation.get("_difficulty") == "normal",
		"Returning to identity keeps the draft and shows the confirmed clan's academic preview"
	):
		_finish()
		return
	boy.emit_signal("pressed")
	if not _expect(portrait.texture.resource_path.ends_with("aldaleon_boy_academy.png"), "Changing sex updates the confirmed clan's identity preview"):
		_finish()
		return
	next_button.emit_signal("pressed")
	direct.emit_signal("pressed")
	await process_frame
	if not _expect(
		figure.texture.resource_path.ends_with("portos_boy_academy.png")
		and _creation.get("_confirmed_clan") == "aldaleon",
		"Returning to the selector shows the inspected Portos variant without changing confirmed Aldaleon"
	):
		_finish()
		return
	back.emit_signal("pressed")
	back.emit_signal("pressed")
	await process_frame
	girl.emit_signal("pressed")

	var initial_locale := TranslationServer.get_locale()
	TranslationServer.set_locale("es")
	_creation.call("_refresh_text")
	var spanish: bool = (
		_creation.find_child("CreationTitle", true, false).text == "Crea tu personaje"
		and direct.text.find("Elegir directamente") == 0
		and _creation.find_child("PreviewCaption", true, false).text == "Primer curso · Clan elegido"
	)
	TranslationServer.set_locale("en")
	_creation.call("_refresh_text")
	var english: bool = (
		_creation.find_child("CreationTitle", true, false).text == "Create your character"
		and direct.text.find("Choose directly") == 0
		and _creation.find_child("PreviewCaption", true, false).text == "First year · Clan chosen"
	)
	TranslationServer.set_locale(initial_locale)
	_creation.call("_refresh_text")
	if not _expect(
		FileAccess.file_exists(STRINGS_PATH) and spanish and english,
		"Character creation keeps editable ES/EN CSV text and switches translations"
	):
		_finish()
		return

	_creation.set("_ambient_motion", true)
	_creation.call("_apply_ambient_motion")
	_creation.call("_refresh_text")
	var motion_button := _creation.find_child("MotionButton", true, false) as Button
	if not _expect(motion_button.text == tr("CREATE_MOTION_PAUSE"), "Motion control names the active ambient light"):
		_finish()
		return
	var initial_background_transform := background.get_transform()
	var light := _creation.find_child("AmbientLight", true, false) as ColorRect
	var initial_light_alpha := light.color.a
	await create_timer(0.8).timeout
	if not _expect(
		background.get_transform() == initial_background_transform
		and light.color.a > initial_light_alpha,
		"Ambient light animates without moving or resizing the creation background"
	):
		_finish()
		return
	motion_button.pressed.emit()
	var disabled_light_alpha := light.color.a
	await create_timer(0.3).timeout
	if not _expect(
		background.get_transform() == initial_background_transform
		and light.color.a == disabled_light_alpha
		and not _creation.get("_ambient_motion")
		and motion_button.text == tr("CREATE_MOTION_RESUME"),
		"Reduced-motion preference stops ambient light while keeping the background still"
	):
		_finish()
		return
	motion_button.pressed.emit()
	if not _expect(
		_creation.get("_ambient_motion") and motion_button.text == tr("CREATE_MOTION_PAUSE"),
		"Motion control resumes ambient light"
	):
		_finish()
		return

	_creation.call("_on_back_pressed")
	var exit_confirmation := _creation.find_child("ExitCreationConfirmation", true, false) as ConfirmationDialog
	if not _expect(exit_confirmation.visible, "Leaving an active questionnaire requests confirmation"):
		_finish()
		return
	exit_confirmation.confirmed.emit()
	for _frame in 60:
		await process_frame
		if current_scene != null and current_scene.scene_file_path == MAIN_MENU_SCENE_PATH:
			break
	if not _expect(
		current_scene != null
		and current_scene.scene_file_path == MAIN_MENU_SCENE_PATH,
		"The identity Back action returns to UI0"
	):
		_finish()
		return

	var menu := current_scene.find_child("MainMenu", true, false)
	menu.call("_confirm_new_game")
	for _frame in 60:
		await process_frame
		if current_scene != null and current_scene.scene_file_path == CREATION_SCENE_PATH:
			break
	if not _expect(
		current_scene != null
		and current_scene.scene_file_path == CREATION_SCENE_PATH
		and current_scene.find_child("CharacterName", true, false) != null
		and not gui.visible
		and initial_saves == _snapshot_saves(),
		"UI0 new-game confirmation opens a functioning creation screen without showing the game GUI"
	):
		_finish()
		return
	_finish()


func _snapshot_saves() -> Dictionary:
	var saves := {}
	for file_name in DirAccess.get_files_at("user://"):
		if file_name.begins_with("save"):
			saves[file_name] = FileAccess.get_sha256("user://" + file_name)
	return saves


func _expect(condition: bool, message: String) -> bool:
	if condition:
		print("[PASS] " + message)
		return true
	_failures += 1
	push_error("[FAIL] " + message)
	return false


func _finish() -> void:
	if _failures == 0:
		print("CHARACTER_CREATION_V2_REGRESSION=PASS")
		quit(0)
	else:
		print("CHARACTER_CREATION_V2_REGRESSION=FAIL (%d)" % _failures)
		quit(1)
