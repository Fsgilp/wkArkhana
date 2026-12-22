extends Control

signal open_attributes
signal corruption_changed
signal corruption_focus_back
signal corruption_focus_requested(control: Control)
signal corruption_speed_changed(value: float)

const PREVIEW := preload("res://game/gui/character_creation/modular_preview.gd")
const EMBLEMS := preload("res://game/gui/character_creation/clan_emblems.gd")
const CORRUPTION_PANEL := preload("res://game/gui/character_creation/initial_corruption_panel.gd")
const TRAITS_PANEL := preload("res://game/gui/character_creation/traits_panel.gd")
const TRAITS_RULES := preload("res://game/systems/traits/traits.gd")
const ARTBOARD := Vector2(1300, 620)
const STAT_KEYS := ["FUE", "AGI", "CON", "INT", "ITC", "PRE"]

var _appearance: Control
var _font: Font
var _board: HBoxContainer
var _preview: Control
var _emblem: TextureRect
var _labels: Dictionary = {}
var _values: Dictionary = {}
var _hair_row: HBoxContainer
var _attributes_button: Button
var _corruption_button: Button
var _corruption: Control
var _traits_button: Button
var _traits: Control
var _traits_summary: RichTextLabel
var _base_values: Dictionary = {}
var projected_values: Dictionary = {}
var _content: VBoxContainer
var _pages: Dictionary = {}
var _available_pages: Array[String] = ["identity"]
var _current_page := "identity"
var _actions: HBoxContainer
var _navigation: HBoxContainer
var _previous_page: Button
var _next_page: Button
var _page_counter: Label
var _page_titles: Dictionary = {}
var _stat_rows: Dictionary = {}
var _stat_headings: Array[Label] = []
var _corruption_total: Label
var _corruption_result: Label
var _corruption_description: Label
var _traits_details: RichTextLabel


func setup(appearance: Control, button_factory: Callable, help_connector: Callable, corruption_record: RefCounted, traits_record: RefCounted, d6: Callable) -> void:
	_appearance = appearance
	_font = appearance.get("_font") as Font
	name = "CharacterSheet"
	anchor_left = 0.06
	anchor_top = 0.20
	anchor_right = 0.96
	anchor_bottom = 0.90
	_build()
	_build_result_pages(button_factory, help_connector)
	_attributes_button = button_factory.call("SheetAttributes", "ATTR_OPEN")
	_attributes_button.pressed.connect(func() -> void: open_attributes.emit())
	help_connector.call(_attributes_button, "ATTR_HELP_OPEN")
	_actions = HBoxContainer.new()
	_actions.add_theme_constant_override("separation", 10)
	_content.add_child(_actions)
	_actions.add_child(_attributes_button)
	_attributes_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_corruption_button = button_factory.call("SheetCorruption", "PC_OPEN")
	_corruption_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_corruption_button.pressed.connect(open_corruption)
	help_connector.call(_corruption_button, "PC_INFO")
	_actions.add_child(_corruption_button)
	_corruption = CORRUPTION_PANEL.new()
	_corruption.visible = false
	add_child(_corruption)
	_corruption.call("setup", _font, button_factory, corruption_record, help_connector)
	_corruption.connect("focus_back_requested", func() -> void: corruption_focus_back.emit())
	_corruption.connect("focus_requested", func(control: Control) -> void: corruption_focus_requested.emit(control))
	_corruption.connect("speed_changed", func(value: float) -> void: corruption_speed_changed.emit(value))
	_traits_button = button_factory.call("SheetTraits", "TRAIT_OPEN")
	_traits_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_traits_button.pressed.connect(open_traits)
	help_connector.call(_traits_button, "TRAIT_HELP_OPEN")
	_actions.add_child(_traits_button)
	_traits_summary = RichTextLabel.new()
	_traits_summary.name = "SheetTraitsSummary"
	_traits_summary.custom_minimum_size.y = 50
	_traits_summary.scroll_active = true
	_traits_summary.focus_mode = Control.FOCUS_ALL
	_traits_summary.add_theme_font_override("normal_font", _font)
	_traits_summary.add_theme_font_size_override("normal_font_size", 20)
	_traits_summary.add_theme_color_override("default_color", Color("#f4ead4"))
	(_pages["traits"] as VBoxContainer).add_child(_traits_summary)
	_traits = TRAITS_PANEL.new()
	_traits.visible = false
	add_child(_traits)
	_traits.call("setup", _font, button_factory, traits_record, d6, help_connector)
	_traits.connect("changed", _update_projection)
	_traits.connect("focus_back_requested", func() -> void: corruption_focus_back.emit())
	_traits.connect("focus_requested", func(control: Control) -> void: corruption_focus_requested.emit(control))
	_traits.connect("speed_changed", func(value: float) -> void: corruption_speed_changed.emit(value))
	_content.add_child(_navigation)
	set_corruption_available(false)
	resized.connect(_layout)
	_board.minimum_size_changed.connect(_layout)
	_layout()


func _build() -> void:
	_board = HBoxContainer.new()
	_board.name = "SheetArtboard"
	_board.size = ARTBOARD
	_board.add_theme_constant_override("separation", 28)
	add_child(_board)
	var panel := PanelContainer.new()
	panel.name = "SheetDetails"
	panel.custom_minimum_size = Vector2(735, 620)
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color(0.03, 0.06, 0.10, 0.92)
	panel_style.border_color = Color(0.81, 0.66, 0.42, 0.65)
	panel_style.set_border_width_all(1)
	panel_style.set_corner_radius_all(6)
	panel_style.content_margin_left = 32
	panel_style.content_margin_right = 32
	panel_style.content_margin_top = 22
	panel_style.content_margin_bottom = 22
	panel.add_theme_stylebox_override("panel", panel_style)
	_board.add_child(panel)
	_content = VBoxContainer.new()
	_content.add_theme_constant_override("separation", 7)
	panel.add_child(_content)
	var content := VBoxContainer.new()
	content.name = "SheetIdentityPage"
	content.add_theme_constant_override("separation", 7)
	content.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_content.add_child(content)
	_pages["identity"] = content
	_labels["identity"] = _label("SheetIdentityHeading", 27, Color("#e5c88c"))
	content.add_child(_labels["identity"])
	var identity := HBoxContainer.new()
	identity.add_theme_constant_override("separation", 16)
	content.add_child(identity)
	_emblem = TextureRect.new()
	_emblem.name = "SheetEmblem"
	_emblem.custom_minimum_size = Vector2(92, 92)
	_emblem.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_emblem.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_emblem.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	identity.add_child(_emblem)
	var identity_text := VBoxContainer.new()
	identity_text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	identity.add_child(identity_text)
	var name_label := _label("SheetName", 32, Color("#f4ead4"))
	name_label.autowrap_mode = TextServer.AUTOWRAP_ARBITRARY
	name_label.custom_minimum_size.x = 480
	name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	identity_text.add_child(name_label)
	_values["name"] = name_label
	_values["clan"] = _label("SheetClan", 25, Color("#edca89"))
	identity_text.add_child(_values["clan"])
	_add_row(content, "sex", "CREATE_SEX")
	_add_row(content, "difficulty", "CREATE_DIFFICULTY")
	var separator := HSeparator.new()
	content.add_child(separator)
	_labels["appearance"] = _label("SheetAppearanceHeading", 27, Color("#e5c88c"))
	content.add_child(_labels["appearance"])
	_add_row(content, "style", "modular.style")
	_hair_row = _add_row(content, "hair", "modular.hair")
	_add_row(content, "shape", "modular.shape")
	_add_row(content, "eye", "modular.eye")
	_add_row(content, "skin", "modular.skin")

	var frame := Panel.new()
	frame.name = "SheetPortraitFrame"
	frame.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	frame.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var frame_style := StyleBoxFlat.new()
	frame_style.bg_color = Color(0.08, 0.11, 0.15, 0.94)
	frame_style.border_color = Color(0.87, 0.74, 0.47, 0.55)
	frame_style.set_border_width_all(1)
	frame_style.corner_radius_top_left = 130
	frame_style.corner_radius_top_right = 130
	frame_style.corner_radius_bottom_left = 8
	frame_style.corner_radius_bottom_right = 8
	frame.add_theme_stylebox_override("panel", frame_style)
	_board.add_child(frame)
	_preview = PREVIEW.new()
	_preview.name = "SheetPortrait"
	_preview.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_preview.call("setup", _appearance.get("_data"))
	_preview.call("set_view", "face")
	frame.add_child(_preview)


func _build_result_pages(button_factory: Callable, help_connector: Callable) -> void:
	for key in ["attributes", "corruption", "traits"]:
		var page := VBoxContainer.new()
		page.name = "SheetPage_" + key
		page.visible = false
		page.size_flags_vertical = Control.SIZE_EXPAND_FILL
		page.add_theme_constant_override("separation", 10)
		_content.add_child(page)
		_pages[key] = page
		var title := _label("SheetPageTitle_" + key, 29, Color("#e5c88c"))
		page.add_child(title)
		_page_titles[key] = title

	var header := HBoxContainer.new()
	(_pages["attributes"] as VBoxContainer).add_child(header)
	for item in [["ATTR_HEADING_STAT", 320], ["ATTR_HEADING_BASE", 145], ["ATTR_HEADING_FINAL", 155]]:
		var label := _label("SheetStatsHeading_" + item[0], 24, Color("#e5c88c"))
		label.custom_minimum_size.x = item[1]
		label.set_meta("text_key", item[0])
		header.add_child(label)
		_stat_headings.append(label)
		if item[0] != "ATTR_HEADING_STAT":
			label.focus_mode = Control.FOCUS_ALL
			label.mouse_filter = Control.MOUSE_FILTER_STOP
			help_connector.call(label, "ATTR_HELP_" + item[0].trim_prefix("ATTR_HEADING_"))
	for key in STAT_KEYS:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 0)
		(_pages["attributes"] as VBoxContainer).add_child(row)
		var stat_name := _label("SheetStat_" + key, 27, Color("#f4ead4"))
		stat_name.custom_minimum_size.x = 320
		row.add_child(stat_name)
		var base := _label("SheetBase_" + key, 32, Color("#f4ead4"))
		base.custom_minimum_size.x = 145
		row.add_child(base)
		var final_value := _label("SheetFinal_" + key, 32, Color("#f4ead4"))
		final_value.custom_minimum_size.x = 155
		row.add_child(final_value)
		_stat_rows[key] = {"name": stat_name, "base": base, "final": final_value}

	_corruption_total = _label("SheetCorruptionTotal", 40, Color("#e5c88c"))
	(_pages["corruption"] as VBoxContainer).add_child(_corruption_total)
	_corruption_result = _label("SheetCorruptionResult", 27, Color("#f4ead4"))
	_corruption_result.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	(_pages["corruption"] as VBoxContainer).add_child(_corruption_result)
	_corruption_description = _label("SheetCorruptionDescription", 24, Color("#f4ead4"))
	_corruption_description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	(_pages["corruption"] as VBoxContainer).add_child(_corruption_description)

	_traits_details = RichTextLabel.new()
	_traits_details.name = "SheetTraitsDetails"
	_traits_details.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_traits_details.focus_mode = Control.FOCUS_ALL
	_traits_details.add_theme_font_override("normal_font", _font)
	_traits_details.add_theme_font_size_override("normal_font_size", 23)
	_traits_details.add_theme_color_override("default_color", Color("#f4ead4"))
	(_pages["traits"] as VBoxContainer).add_child(_traits_details)

	_navigation = HBoxContainer.new()
	_navigation.name = "SheetPageNavigation"
	_navigation.add_theme_constant_override("separation", 10)
	_previous_page = button_factory.call("SheetPreviousPage", "SHEET_PAGE_PREVIOUS")
	_next_page = button_factory.call("SheetNextPage", "SHEET_PAGE_NEXT")
	_previous_page.pressed.connect(_change_page.bind(-1))
	_next_page.pressed.connect(_change_page.bind(1))
	help_connector.call(_previous_page, "SHEET_PAGE_PREVIOUS_HELP")
	help_connector.call(_next_page, "SHEET_PAGE_NEXT_HELP")
	_navigation.add_child(_previous_page)
	_page_counter = _label("SheetPageCounter", 23, Color("#e5c88c"))
	_page_counter.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_page_counter.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_page_counter.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_navigation.add_child(_page_counter)
	_navigation.add_child(_next_page)


func _label(node_name: String, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.name = node_name
	label.add_theme_font_override("font", _font)
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label


func _add_row(parent: Control, key: String, text_key: String) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.name = "SheetRow_" + key
	row.add_theme_constant_override("separation", 16)
	parent.add_child(row)
	var heading := _label("SheetLabel_" + key, 25, Color("#e5c88c"))
	heading.custom_minimum_size.x = 275
	heading.set_meta("text_key", text_key)
	row.add_child(heading)
	var value := _label("SheetValue_" + key, 25, Color("#f4ead4"))
	value.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(value)
	_labels[key] = heading
	_values[key] = value
	return row


func refresh_sheet(character_name: String, difficulty: String) -> bool:
	if not _appearance.call("is_valid_choice"):
		push_error("Cannot show the sheet with an invalid appearance.")
		return false
	var profile: Dictionary = _appearance.get("profile")
	var clans: Dictionary = _appearance.get("_clans")
	var emblem := EMBLEMS.texture(profile["clan_id"])
	if emblem == null or not _preview.call("set_profile", profile):
		push_error("Cannot load the character sheet portrait or emblem.")
		return false
	_emblem.texture = emblem
	_values["name"].text = character_name
	_values["clan"].text = clans[profile["clan_id"]]
	_values["sex"].text = tr("CREATE_BOY" if profile["sex"] == "male" else "CREATE_GIRL")
	_values["difficulty"].text = tr("CREATE_" + difficulty.to_upper())
	for item in [["style", "hair_style"], ["hair", "hair_color"], ["shape", "eye_shape"], ["eye", "eye_color"], ["skin", "skin_color"]]:
		_values[item[0]].text = tr("modular." + item[0] + "." + profile[item[1]])
	for key in ["sex", "difficulty", "style", "hair", "shape", "eye", "skin"]:
		_labels[key].text = tr(_labels[key].get_meta("text_key"))
	_labels["identity"].text = tr("CREATE_IDENTITY").to_upper()
	_labels["appearance"].text = tr("CREATE_APPEARANCE").to_upper()
	_attributes_button.text = tr("ATTR_OPEN")
	_corruption.call("refresh")
	_traits.call("refresh")
	_traits_button.text = tr("TRAIT_OPEN")
	_update_projection()
	set_corruption_available(not _corruption_button.disabled)
	_hair_row.visible = profile["hair_style"] != "bald"
	return true


func _layout() -> void:
	if _board == null:
		return
	var dimensions := _board.get_combined_minimum_size().max(ARTBOARD)
	_board.size = dimensions
	var factor := minf(size.x / dimensions.x, size.y / dimensions.y)
	_board.scale = Vector2.ONE * factor
	_board.position = (size - dimensions * factor) * 0.5


func set_corruption_available(enabled: bool) -> void:
	_corruption_button.disabled = not enabled
	var data: Dictionary = _corruption.get("record").snapshot()
	_corruption_button.text = tr("PC_OPEN") if data.is_empty() else tr("PC_TOTAL") % data["sum"]
	_corruption_button.tooltip_text = tr("PC_INFO" if enabled else "PC_LOCK")
	_traits_button.disabled = not enabled or data.is_empty()
	_traits_button.tooltip_text = tr("TRAIT_LOCK" if _traits_button.disabled else "TRAIT_HELP_OPEN")
	_refresh_pages()


func set_ceremony_speed(value: float) -> void:
	_corruption.get("tray").speed = value
	_corruption.call("refresh")
	_traits.get("tray").speed = value
	_traits.call("refresh")


func set_traits_accents(enabled: bool) -> void:
	_traits.get("tray").accents_enabled = enabled


func set_traits_context(confirmed_values: Dictionary) -> void:
	_base_values = confirmed_values.duplicate(true)
	_update_projection()


func _update_projection() -> void:
	var history: Dictionary = _traits.get("record").snapshot()
	projected_values = {}
	if not history.is_empty() and not _base_values.is_empty():
		projected_values = TRAITS_RULES.project(_base_values, history)
		if projected_values.is_empty():
			push_error("Cannot project traits onto confirmed attributes.")
	var parts := PackedStringArray()
	if not projected_values.is_empty():
		for key in projected_values.stats:
			var stat: Dictionary = projected_values.stats[key]
			if stat.has("trait_delta"):
				parts.append("%s %d → %d" % [tr("ATTR_" + key), _base_values[key].base, stat.base])
		for key in projected_values.tr:
			parts.append("TR %s %+d" % [tr("TRAIT_TR_" + key), projected_values.tr[key]])
		if projected_values.reserve_bonus != 0:
			parts.append("%s %+d" % [tr("TRAIT_RESERVE"), projected_values.reserve_bonus])
		if projected_values.initiative != 0:
			parts.append("%s %+d" % [tr("TRAIT_INITIATIVE"), projected_values.initiative])
		for key in projected_values.xp:
			parts.append("PX %s ×%s" % [tr("TRAIT_XP_" + key), "½" if projected_values.xp[key] > 0 else "2"])
		if not projected_values.conditional.is_empty():
			var ids := PackedStringArray()
			for item in projected_values.conditional:
				ids.append(tr("TRAIT_%s_NAME" % item.id))
			parts.append(tr("TRAIT_CONDITIONAL") + ": " + ", ".join(ids))
		if not projected_values.manual.is_empty():
			var names := PackedStringArray()
			for id in projected_values.manual:
				names.append(tr("TRAIT_%s_NAME" % id))
			parts.append(tr("TRAIT_MANUAL") + ": " + ", ".join(names))
	var text := "" if projected_values.is_empty() else tr("TRAIT_SUMMARY") + ": " + (tr("TRAIT_NONE") if parts.is_empty() else " · ".join(parts))
	_traits_summary.text = text
	_traits_summary.tooltip_text = text
	_refresh_pages()


func _refresh_pages() -> void:
	var corruption: Dictionary = _corruption.get("record").snapshot()
	var history: Dictionary = _traits.get("record").snapshot()
	var has_attributes := not _base_values.is_empty()
	var has_corruption: bool = not corruption.is_empty() and not _corruption.get("tray").active and (_corruption.get("revealed") or not _corruption.visible)
	var has_traits: bool = not history.is_empty() and not _traits.get("playing")
	var pages: Array[String] = ["identity"]
	if has_attributes:
		pages.append("attributes")
	if has_corruption:
		pages.append("corruption")
	if has_traits:
		pages.append("traits")
	for page in pages:
		if page not in _available_pages:
			_current_page = page
	_available_pages = pages
	if _current_page not in _available_pages:
		_current_page = _available_pages.back()
	_attributes_button.visible = not has_attributes
	_corruption_button.visible = has_attributes and not has_corruption
	_traits_button.visible = has_attributes and has_corruption and not has_traits
	_actions.visible = _attributes_button.visible or _corruption_button.visible or _traits_button.visible

	_page_titles["attributes"].text = tr("ATTR_TITLE").to_upper()
	_page_titles["corruption"].text = tr("PC_TITLE").to_upper()
	_page_titles["traits"].text = tr("TRAIT_TITLE").to_upper()
	for heading in _stat_headings:
		heading.text = tr(heading.get_meta("text_key"))
	var stats: Dictionary = projected_values.get("stats", _base_values)
	for key in STAT_KEYS:
		var row: Dictionary = _stat_rows[key]
		row.name.text = tr("ATTR_" + key)
		if stats.has(key):
			row.base.text = str(stats[key].base)
			row.final.text = str(stats[key].initial_final)
		else:
			row.base.text = ""
			row.final.text = ""
	_corruption_total.text = tr("PC_TOTAL") % corruption["sum"] if has_corruption else ""
	_corruption_result.text = tr("PC_DETAIL") % (corruption["values"] + [corruption["sum"]]) if has_corruption else ""
	_corruption_description.text = tr("PC_INFO")
	_traits_details.clear()
	if has_traits:
		for i in history.rows.size():
			var row: Dictionary = history.rows[i]
			var heading: String = _traits.call("_category", i) + " · " + tr("TRAIT_%s_NAME" % row.id)
			if row.status == "neutralized":
				heading += " · " + tr("TRAIT_NEUTRALIZED")
			elif row.status == "duplicate":
				heading += " · " + tr("TRAIT_DUPLICATE")
			var effect := tr("TRAIT_%s_EFFECT" % row.id)
			if row.status == "neutralized":
				effect = tr("TRAIT_NEUTRALIZED_DETAIL") + "\n" + effect
			elif row.status == "duplicate":
				effect = tr("TRAIT_DUPLICATE_DETAIL") + "\n" + effect
			if row.has("face"):
				effect += "\n" + tr("TRAIT_SECONDARY_RESULT") % [row.face, _traits.call("_secondary_name", row)]
			if i > 0:
				_traits_details.add_text("\n\n")
			_traits_details.push_color(Color("#e5c88c"))
			_traits_details.push_font_size(28)
			_traits_details.add_text(heading)
			_traits_details.pop()
			_traits_details.pop()
			_traits_details.add_text("\n" + effect)
	_show_current_page()


func _show_current_page() -> void:
	for key in _pages:
		(_pages[key] as Control).visible = key == _current_page
	var index := _available_pages.find(_current_page)
	_navigation.visible = _available_pages.size() > 1
	_previous_page.disabled = index <= 0
	_next_page.disabled = index >= _available_pages.size() - 1
	_previous_page.text = tr("SHEET_PAGE_PREVIOUS")
	_next_page.text = tr("SHEET_PAGE_NEXT")
	_page_counter.text = tr("SHEET_PAGE_COUNTER") % [index + 1, _available_pages.size()]


func _change_page(delta: int) -> void:
	var index := _available_pages.find(_current_page) + delta
	if index < 0 or index >= _available_pages.size():
		return
	_current_page = _available_pages[index]
	_show_current_page()
	if delta > 0 and _next_page.disabled:
		corruption_focus_requested.emit(_previous_page)
	elif delta < 0 and _previous_page.disabled:
		corruption_focus_requested.emit(_next_page)


func open_traits() -> void:
	if _traits_button.disabled:
		return
	_board.hide()
	_traits.show()
	_traits.call("open")
	corruption_changed.emit()
	var roll: Button = _traits.get("roll")
	if not roll.disabled:
		corruption_focus_requested.emit(roll)
	else:
		corruption_focus_back.emit()


func traits_open() -> bool:
	return _traits.visible


func close_traits() -> bool:
	if not traits_open():
		return false
	_traits.call("finish")
	_traits.hide()
	_board.show()
	_update_projection()
	corruption_focus_requested.emit(_previous_page if _navigation.visible else _traits_button)
	corruption_changed.emit()
	return true


func open_corruption() -> void:
	if _corruption_button.disabled:
		return
	_board.hide()
	_corruption.show()
	_corruption.call("open")
	corruption_changed.emit()
	var roll: Button = _corruption.get("roll")
	if not roll.disabled:
		corruption_focus_requested.emit(roll)
	else:
		corruption_focus_back.emit()


func corruption_open() -> bool:
	return _corruption.visible


func close_corruption() -> bool:
	if not corruption_open():
		return false
	_corruption.get("tray").skip()
	_corruption.hide()
	_board.show()
	set_corruption_available(true)
	corruption_focus_requested.emit(_traits_button if _traits_button.visible else _previous_page)
	corruption_changed.emit()
	return true
