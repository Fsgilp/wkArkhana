extends Control

const STRINGS_PATH := "res://assets/ui/character_creation/data/character_creation_strings.csv"
const BACKGROUND_PATH := "res://assets/ui/character_creation/salon_academia.jpg"
const ATLAS_PATH := "res://assets/ui/character_creation/alumnos_base_atlas.webp"
const FONT_PATH := "res://assets/ui/main_menu/CormorantGaramond-Regular.ttf"
const SETTINGS_PATH := "user://main_menu_settings.cfg"
const SELECTOR_SCRIPT := preload("res://game/gui/character_creation/clan_selector.gd")
const CLAN_STRINGS_PATH := "res://assets/ui/character_creation/data/clan_selection_strings.csv"
const QUIZ_SCRIPT := preload("res://game/gui/character_creation/clan_questionnaire.gd")
const QUIZ_STRINGS_PATH := "res://assets/ui/character_creation/data/clan_questionnaire_strings.csv"
const APPEARANCE_STRINGS_PATH := "res://assets/ui/character_creation/data/appearance_strings.csv"
const APPEARANCE_SCRIPT := preload("res://game/gui/character_creation/character_appearance_modular_v2.gd")
const SHEET_SCRIPT := preload("res://game/gui/character_creation/character_sheet.gd")
const ATTRIBUTES_SCRIPT := preload("res://game/gui/character_creation/character_attributes.gd")
const MODULAR_STRINGS_PATH := "res://assets/ui/character_creation/data/appearance_modular_strings.csv"
const CORRUPTION_RULES := preload("res://game/systems/initial_corruption.gd")

var _font: Font
var _background: TextureRect
var _creation_veil: TextureRect
var _atlas: Texture2D
var _boy_texture: AtlasTexture
var _girl_texture: AtlasTexture
var _portrait: TextureRect
var _identity_page: Control
var _clan_page: Control
var _name_input: LineEdit
var _boy_button: Button
var _girl_button: Button
var _difficulty_buttons: Dictionary = {}
var _difficulty := "normal"
var _selected_sex := "boy"
var _stage := "identity"
var _direct_button: Button
var _quiz_button: Button
var _clan_method := ""
var _selector: Control
var _selector_ready := false
var _questionnaire: Control
var _appearance: Control
var _sheet: Control
var _attributes: Control
var _corruption_record := CORRUPTION_RULES.new()
var _appearance_ready := false
var _appearance_origin := "selector"
var _questionnaire_state: Dictionary = {}
var _selector_origin := "clan"
var _exit_confirmation: ConfirmationDialog
var _quiz_started := false
var _confirmed_clan := ""
var _help_panel: PanelContainer
var _help_label: RichTextLabel
var _help_owner: Control
var _help_timer: Timer
var _suppress_focus_help := false
var _fullscreen_button: Button
var _back_button: Button
var _next_button: Button
var _progress_labels: Array[Label] = []
var _scene_built := false
var _popup_cursor: CanvasLayer
var _popup_cursor_was_visible := false
var _popup_mouse_mode := Input.MOUSE_MODE_VISIBLE
var _popup_cursor_active := false


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	G.hide_interface()
	G.shown.connect(_on_popochiu_gui_shown)
	call_deferred("_on_popochiu_gui_shown")
	GameLocale.register_csv_translations(STRINGS_PATH, "Character creation")
	GameLocale.register_csv_translations(CLAN_STRINGS_PATH, "Clan selection")
	var quiz_translations_ready: bool = GameLocale.register_csv_translations(QUIZ_STRINGS_PATH, "Clan questionnaire")
	var appearance_translations_ready: bool = GameLocale.register_csv_translations(APPEARANCE_STRINGS_PATH, "Character appearance")
	appearance_translations_ready = GameLocale.register_csv_translations(MODULAR_STRINGS_PATH, "Modular appearance") and appearance_translations_ready
	GameLocale.locale_changed.connect(_on_locale_changed)
	_load_font()
	_build_scene()
	_appearance_ready = _appearance_ready and appearance_translations_ready
	var appearance_clans: Array = _appearance.call("available_clans") if _appearance_ready else []
	_selector.set("appearance_clans", appearance_clans)
	_questionnaire.call("set_appearance_clans", appearance_clans)
	if not quiz_translations_ready:
		_quiz_button.disabled = true
	_scene_built = true
	_refresh_text()
	_show_identity()
	call_deferred("_start_after_layout")


func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED and is_inside_tree() and _scene_built:
		_layout_scene()


func _exit_tree() -> void:
	_restore_popup_cursor()


func _unhandled_key_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		_hide_help()
		if _stage == "quiz":
			_on_back_pressed()
		get_viewport().set_input_as_handled()


func _start_after_layout() -> void:
	await get_tree().process_frame
	if not is_inside_tree():
		return
	_layout_scene()
	_focus_without_help(_name_input)


func _load_font() -> void:
	_font = load(FONT_PATH) as Font
	if _font == null:
		push_error("Could not load character creation font: " + FONT_PATH)


func _on_popochiu_gui_shown() -> void:
	if is_instance_valid(G.gui):
		G.gui.hide()


func _build_scene() -> void:
	_background = TextureRect.new()
	_background.name = "AcademySalonBackground"
	_background.texture = load(BACKGROUND_PATH) as Texture2D
	if _background.texture == null:
		push_error("Could not load character creation background: " + BACKGROUND_PATH)
	_background.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_background.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_background.scale = Vector2.ONE * 1.012
	add_child(_background)

	var veil := ColorRect.new()
	veil.name = "WarmScreenVeil"
	veil.color = Color(0.035, 0.055, 0.082, 0.18)
	veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	veil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(veil)

	_creation_veil = TextureRect.new()
	_creation_veil.name = "CreationScreenVeil"
	_creation_veil.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_creation_veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_creation_veil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var gradient := Gradient.new()
	gradient.offsets = PackedFloat32Array([0.0, 0.45, 1.0])
	gradient.colors = PackedColorArray([Color(0.03, 0.06, 0.10, 0.78), Color(0.04, 0.08, 0.13, 0.68), Color(0.04, 0.08, 0.13, 0.26)])
	var gradient_texture := GradientTexture2D.new()
	gradient_texture.width = 512
	gradient_texture.height = 1
	gradient_texture.gradient = gradient
	gradient_texture.fill_from = Vector2(0, 0)
	gradient_texture.fill_to = Vector2(1, 0)
	_creation_veil.texture = gradient_texture
	_creation_veil.visible = false
	add_child(_creation_veil)

	_atlas = load(ATLAS_PATH) as Texture2D
	if _atlas == null:
		push_error("Could not load character creation atlas: " + ATLAS_PATH)
	if _atlas != null:
		_boy_texture = AtlasTexture.new()
		_boy_texture.atlas = _atlas
		_boy_texture.region = Rect2(0, 0, 768, 1024)
		_girl_texture = AtlasTexture.new()
		_girl_texture.atlas = _atlas
		_girl_texture.region = Rect2(768, 0, 768, 1024)

	_build_header()
	_build_identity_page()
	_build_clan_page()
	_selector = SELECTOR_SCRIPT.new()
	_selector.visible = false
	add_child(_selector)
	_selector_ready = _selector.call("setup", _font, {"boy": _boy_texture, "girl": _girl_texture}, _connect_help)
	if not _selector_ready:
		push_error("Direct clan selector could not be initialized.")
		_direct_button.disabled = true
	_questionnaire = QUIZ_SCRIPT.new()
	_questionnaire.visible = false
	add_child(_questionnaire)
	_questionnaire.call("setup", _font, _selector.get("catalog"), _questionnaire_state)
	_questionnaire.connect("state_changed", _on_questionnaire_changed)
	_questionnaire.connect("open_catalog", _on_questionnaire_catalog)
	_questionnaire.connect("choose_clan", _on_questionnaire_choose)
	_appearance = APPEARANCE_SCRIPT.new()
	_appearance.visible = false
	add_child(_appearance)
	_appearance_ready = _appearance.call("setup", _font, _connect_help, _selector.get("catalog"))
	_appearance.connect("state_changed", _on_appearance_changed)
	_sheet = SHEET_SCRIPT.new()
	_sheet.visible = false
	add_child(_sheet)
	if _appearance_ready:
		_sheet.call("setup", _appearance, _make_footer_button, _connect_help, _corruption_record)
		_sheet.connect("open_attributes", _show_attributes)
		_sheet.connect("corruption_changed", _on_corruption_changed)
		_sheet.connect("corruption_focus_back", func() -> void: _focus_without_help(_back_button))
		_sheet.connect("corruption_focus_requested", _focus_without_help)
		_sheet.connect("corruption_speed_changed", _on_corruption_speed_changed)
	_attributes = ATTRIBUTES_SCRIPT.new()
	_attributes.visible = false
	add_child(_attributes)
	if _appearance_ready and not _attributes.call("setup", _font, _selector.get("catalog"), _make_footer_button, _connect_help):
		push_error("Character attributes could not be initialized.")
		(_sheet.find_child("SheetAttributes", true, false) as Button).disabled = true
	_attributes.connect("confirmed", _show_sheet)
	_attributes.connect("help_requested", _schedule_help)
	_attributes.connect("focus_requested", _focus_without_help)
	_attributes.connect("popup_opened", _on_attribute_popup_opened)
	_attributes.connect("popup_closed", _restore_popup_cursor)
	_build_footer()
	_build_help()
	_connect_help(_back_button, "CREATE_SHEET_HELP_BACK")
	_exit_confirmation = ConfirmationDialog.new()
	_exit_confirmation.name = "ExitCreationConfirmation"
	_exit_confirmation.add_theme_font_override("font", _font)
	_exit_confirmation.confirmed.connect(MenuLauncher.return_to_menu)
	add_child(_exit_confirmation)


func _on_attribute_popup_opened() -> void:
	_hide_help()
	if _popup_cursor_active:
		return
	_popup_cursor = PopochiuUtils.cursor
	_popup_cursor_was_visible = _popup_cursor.visible
	_popup_mouse_mode = Input.get_mouse_mode()
	_popup_cursor_active = true
	_popup_cursor.visible = false
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)


func _restore_popup_cursor() -> void:
	if not _popup_cursor_active:
		return
	Input.set_mouse_mode(_popup_mouse_mode)
	if is_instance_valid(_popup_cursor):
		_popup_cursor.visible = _popup_cursor_was_visible
	_popup_cursor_active = false
	_popup_cursor = null


func _make_label(name: String, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.name = name
	label.add_theme_font_override("font", _font)
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label


func _build_header() -> void:
	var header := VBoxContainer.new()
	header.name = "CreationHeader"
	header.anchor_right = 0.62
	header.offset_left = 72
	header.offset_top = 28
	header.add_theme_constant_override("separation", 6)
	add_child(header)

	var course := _make_label("CreationCourse", 25, Color("#edcf99"))
	course.text = tr("CREATE_COURSE")
	header.add_child(course)

	var title := _make_label("CreationTitle", 56, Color("#f1dfb9"))
	title.name = "CreationTitle"
	title.text = tr("CREATE_TITLE")
	header.add_child(title)

	var progress := HBoxContainer.new()
	progress.name = "CreationProgress"
	progress.add_theme_constant_override("separation", 26)
	header.add_child(progress)
	for key in ["CREATE_IDENTITY", "CREATE_CLAN", "CREATE_APPEARANCE", "CREATE_SHEET"]:
		var label := _make_label(key, 24, Color("#e9dfca"))
		label.text = tr(key)
		progress.add_child(label)
		_progress_labels.append(label)
	_update_progress()


func _build_identity_page() -> void:
	_identity_page = Control.new()
	_identity_page.name = "IdentityPage"
	_identity_page.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_identity_page)

	var panel := PanelContainer.new()
	panel.name = "IdentityPanel"
	panel.anchor_left = 0.06
	panel.anchor_top = 0.21
	panel.anchor_right = 0.54
	panel.anchor_bottom = 0.82
	_identity_page.add_child(panel)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.03, 0.06, 0.10, 0.88)
	style.border_color = Color(0.81, 0.66, 0.42, 0.5)
	style.set_border_width_all(1)
	style.corner_radius_top_left = 6
	style.corner_radius_top_right = 6
	style.corner_radius_bottom_left = 6
	style.corner_radius_bottom_right = 6
	style.content_margin_left = 36
	style.content_margin_right = 36
	style.content_margin_top = 24
	style.content_margin_bottom = 24
	panel.add_theme_stylebox_override("panel", style)

	var stack := VBoxContainer.new()
	stack.name = "IdentityStack"
	stack.add_theme_constant_override("separation", 10)
	stack.alignment = BoxContainer.ALIGNMENT_CENTER
	stack.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	panel.add_child(stack)

	var top_space := Control.new()
	top_space.size_flags_vertical = Control.SIZE_EXPAND_FILL
	top_space.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stack.add_child(top_space)

	var name_label := _make_label("NameLabel", 30, Color("#e5c88c"))
	name_label.text = tr("CREATE_NAME")
	stack.add_child(name_label)
	_name_input = LineEdit.new()
	_name_input.name = "CharacterName"
	_name_input.placeholder_text = tr("CREATE_NAME_PLACEHOLDER")
	_name_input.max_length = 32
	_name_input.custom_minimum_size = Vector2(0, 60)
	_name_input.focus_mode = Control.FOCUS_ALL
	_name_input.add_theme_font_override("font", _font)
	_name_input.add_theme_font_size_override("font_size", 32)
	_name_input.add_theme_color_override("font_color", Color("#f7edd8"))
	_name_input.add_theme_color_override("font_placeholder_color", Color("#c1b6a4"))
	var input_style := StyleBoxFlat.new()
	input_style.bg_color = Color(0.02, 0.05, 0.08, 0.85)
	input_style.border_color = Color(0.81, 0.66, 0.42, 0.55)
	input_style.set_border_width_all(1)
	input_style.set_corner_radius_all(4)
	input_style.content_margin_left = 16
	input_style.content_margin_right = 16
	input_style.content_margin_top = 6
	input_style.content_margin_bottom = 6
	_name_input.add_theme_stylebox_override("normal", input_style)
	_name_input.text_changed.connect(_on_name_changed)
	stack.add_child(_name_input)
	_connect_help(_name_input, "CREATE_HELP_NAME")

	var sex_label := _make_label("SexLabel", 30, Color("#e5c88c"))
	sex_label.text = tr("CREATE_SEX")
	stack.add_child(sex_label)
	var sex_row := HBoxContainer.new()
	sex_row.add_theme_constant_override("separation", 10)
	stack.add_child(sex_row)
	_boy_button = _make_segment_button("BoyButton", "CREATE_BOY")
	_girl_button = _make_segment_button("GirlButton", "CREATE_GIRL")
	_boy_button.pressed.connect(_select_boy)
	_girl_button.pressed.connect(_select_girl)
	_connect_help(_boy_button, "CREATE_HELP_BOY")
	_connect_help(_girl_button, "CREATE_HELP_GIRL")
	sex_row.add_child(_boy_button)
	sex_row.add_child(_girl_button)

	var difficulty_label := _make_label("DifficultyLabel", 30, Color("#e5c88c"))
	difficulty_label.text = tr("CREATE_DIFFICULTY")
	stack.add_child(difficulty_label)
	var difficulty_row := HBoxContainer.new()
	difficulty_row.add_theme_constant_override("separation", 10)
	stack.add_child(difficulty_row)
	for item in [
		["easy", "CREATE_EASY", "CREATE_HELP_EASY"],
		["normal", "CREATE_NORMAL", "CREATE_HELP_NORMAL"],
		["hard", "CREATE_HARD", "CREATE_HELP_HARD"]
	]:
		var button := _make_segment_button(item[0].capitalize() + "Difficulty", item[1])
		button.pressed.connect(_select_difficulty.bind(item[0]))
		_connect_help(button, item[2])
		difficulty_row.add_child(button)
		_difficulty_buttons[item[0]] = button

	var bottom_space := Control.new()
	bottom_space.size_flags_vertical = Control.SIZE_EXPAND_FILL
	bottom_space.size_flags_stretch_ratio = 2.0
	bottom_space.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stack.add_child(bottom_space)

	var portrait_panel := PanelContainer.new()
	portrait_panel.name = "PortraitPanel"
	portrait_panel.anchor_left = 0.56
	portrait_panel.anchor_top = 0.18
	portrait_panel.anchor_right = 0.97
	portrait_panel.anchor_bottom = 0.80
	_identity_page.add_child(portrait_panel)
	var portrait_style := StyleBoxFlat.new()
	portrait_style.bg_color = Color.TRANSPARENT
	portrait_style.corner_radius_top_left = 6
	portrait_style.corner_radius_top_right = 6
	portrait_style.corner_radius_bottom_left = 6
	portrait_style.corner_radius_bottom_right = 6
	portrait_panel.add_theme_stylebox_override("panel", portrait_style)

	_portrait = TextureRect.new()
	_portrait.name = "CharacterPortrait"
	_portrait.texture = _boy_texture
	_portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_portrait.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	portrait_panel.add_child(_portrait)

	var portrait_caption := VBoxContainer.new()
	portrait_caption.name = "PortraitCaption"
	portrait_caption.anchor_left = 0.56
	portrait_caption.anchor_top = 0.80
	portrait_caption.anchor_right = 0.97
	portrait_caption.offset_top = 0
	portrait_caption.offset_left = 20
	portrait_caption.offset_right = -20
	portrait_caption.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_identity_page.add_child(portrait_caption)
	var caption_name := _make_label("PreviewName", 30, Color("#e5c88c"))
	caption_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	caption_name.clip_text = true
	var caption_backing := StyleBoxFlat.new()
	caption_backing.bg_color = Color(0.03, 0.06, 0.10, 0.88)
	caption_backing.set_corner_radius_all(3)
	caption_name.add_theme_stylebox_override("normal", caption_backing)
	caption_name.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.9))
	caption_name.add_theme_constant_override("shadow_offset_x", 1)
	caption_name.add_theme_constant_override("shadow_offset_y", 2)
	portrait_caption.add_child(caption_name)
	var caption := _make_label("PreviewCaption", 24, Color("#f4e8d2"))
	caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	caption.add_theme_stylebox_override("normal", caption_backing)
	caption.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.9))
	caption.add_theme_constant_override("shadow_offset_x", 1)
	caption.add_theme_constant_override("shadow_offset_y", 2)
	caption.text = tr("CREATE_UNASSIGNED").to_upper()
	portrait_caption.add_child(caption)


func _make_segment_button(node_name: String, text_key: String) -> Button:
	var button := Button.new()
	button.name = node_name
	button.text = tr(text_key)
	button.toggle_mode = true
	button.focus_mode = Control.FOCUS_ALL
	button.custom_minimum_size = Vector2(145, 60)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.add_theme_font_override("font", _font)
	button.add_theme_font_size_override("font_size", 30)
	_apply_segment_styles(button)
	return button


func _apply_segment_styles(button: Button) -> void:
	button.add_theme_color_override("font_color", Color("#eadfc8"))
	button.add_theme_color_override("font_hover_color", Color("#fff1c8"))
	button.add_theme_color_override("font_focus_color", Color("#fff1c8"))
	button.add_theme_color_override("font_pressed_color", Color("#fff1c8"))
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(0.03, 0.07, 0.11, 0.92)
	normal.border_color = Color(0.81, 0.66, 0.42, 0.42)
	normal.set_border_width_all(1)
	normal.set_corner_radius_all(4)
	normal.content_margin_left = 12
	normal.content_margin_right = 12
	button.add_theme_stylebox_override("normal", normal)
	var selected := StyleBoxFlat.new()
	selected.bg_color = Color(0.12, 0.22, 0.30, 0.92)
	selected.border_color = Color("#edca89")
	selected.set_border_width_all(2)
	selected.set_corner_radius_all(4)
	selected.content_margin_left = 12
	selected.content_margin_right = 12
	button.add_theme_stylebox_override("pressed", selected)
	button.add_theme_stylebox_override("hover", selected)
	button.add_theme_stylebox_override("focus", selected)


func _build_clan_page() -> void:
	_clan_page = Control.new()
	_clan_page.name = "ClanPage"
	_clan_page.visible = false
	_clan_page.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_clan_page)

	var panel := PanelContainer.new()
	panel.name = "ClanPanel"
	panel.anchor_left = 0.07
	panel.anchor_top = 0.22
	panel.anchor_right = 0.93
	panel.anchor_bottom = 0.82
	_clan_page.add_child(panel)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.03, 0.06, 0.10, 0.88)
	style.border_color = Color(0.81, 0.66, 0.42, 0.5)
	style.set_border_width_all(1)
	style.set_corner_radius_all(6)
	style.content_margin_left = 40
	style.content_margin_right = 40
	style.content_margin_top = 32
	style.content_margin_bottom = 32
	panel.add_theme_stylebox_override("panel", style)

	var stack := VBoxContainer.new()
	stack.name = "ClanStack"
	stack.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	stack.add_theme_constant_override("separation", 18)
	panel.add_child(stack)

	var title := _make_label("ClanMethodTitle", 38, Color("#e5c88c"))
	title.text = tr("CREATE_CLAN_METHOD")
	stack.add_child(title)

	var cards := HBoxContainer.new()
	cards.name = "ClanMethodCards"
	cards.add_theme_constant_override("separation", 20)
	cards.size_flags_vertical = Control.SIZE_EXPAND_FILL
	stack.add_child(cards)
	_direct_button = _make_method_card("DirectMethod", "CREATE_DIRECT", "CREATE_DIRECT_DETAIL", "CREATE_HELP_DIRECT")
	_quiz_button = _make_method_card("QuizMethod", "CREATE_QUIZ", "CREATE_QUIZ_DETAIL", "CREATE_HELP_QUIZ")
	_direct_button.pressed.connect(_select_clan_method.bind("direct"))
	_quiz_button.pressed.connect(_select_clan_method.bind("quiz"))
	cards.add_child(_direct_button)
	cards.add_child(_quiz_button)

	var help_space := Control.new()
	help_space.name = "ClanHelpSpace"
	help_space.custom_minimum_size.y = 80
	help_space.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stack.add_child(help_space)

	var hint := _make_label("DraftClanHint", 25, Color("#eadcc4"))
	hint.text = tr("CREATE_DRAFT_CLAN_HINT")
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	stack.add_child(hint)


func _make_method_card(node_name: String, title_key: String, detail_key: String, help_key: String) -> Button:
	var button := Button.new()
	button.name = node_name
	button.focus_mode = Control.FOCUS_ALL
	button.toggle_mode = true
	button.custom_minimum_size = Vector2(360, 120)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.text = tr(title_key) + "\n" + tr(detail_key)
	button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	button.add_theme_font_override("font", _font)
	button.add_theme_font_size_override("font_size", 29)
	_apply_segment_styles(button)
	var focus_style := StyleBoxFlat.new()
	focus_style.draw_center = false
	focus_style.border_color = Color("#edca89")
	focus_style.set_border_width_all(2)
	focus_style.set_corner_radius_all(4)
	button.add_theme_stylebox_override("focus", focus_style)
	_connect_help(button, help_key)
	return button


func _build_footer() -> void:
	var footer := HBoxContainer.new()
	footer.name = "CreationFooter"
	footer.anchor_top = 1.0
	footer.anchor_right = 1.0
	footer.anchor_bottom = 1.0
	footer.offset_left = 72
	footer.offset_right = -72
	footer.offset_top = -64
	footer.offset_bottom = -18
	footer.add_theme_constant_override("separation", 12)
	add_child(footer)

	_back_button = _make_footer_button("BackButton", "CREATE_BACK")
	_back_button.pressed.connect(_on_back_pressed)
	footer.add_child(_back_button)

	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	footer.add_child(spacer)

	_fullscreen_button = _make_footer_button("FullscreenButton", "CREATE_FULLSCREEN")
	_fullscreen_button.pressed.connect(_on_fullscreen_pressed)
	footer.add_child(_fullscreen_button)
	_next_button = _make_footer_button("NextButton", "CREATE_NEXT")
	_next_button.pressed.connect(_on_next_pressed)
	footer.add_child(_next_button)


func _make_footer_button(node_name: String, text_key: String) -> Button:
	var button := Button.new()
	button.name = node_name
	button.text = tr(text_key)
	button.focus_mode = Control.FOCUS_ALL
	button.custom_minimum_size.y = 52
	button.add_theme_font_override("font", _font)
	button.add_theme_font_size_override("font_size", 25)
	button.add_theme_color_override("font_color", Color("#eee5d1"))
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.03, 0.07, 0.11, 0.92)
	style.border_color = Color(0.81, 0.66, 0.42, 0.5)
	style.set_border_width_all(1)
	style.set_corner_radius_all(4)
	style.content_margin_left = 14
	style.content_margin_right = 14
	style.content_margin_top = 7
	style.content_margin_bottom = 7
	button.add_theme_stylebox_override("normal", style)
	button.add_theme_stylebox_override("hover", _make_footer_hover_style())
	button.add_theme_stylebox_override("focus", _make_footer_hover_style())
	button.add_theme_stylebox_override("pressed", _make_footer_hover_style())
	return button


func _make_footer_hover_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.14, 0.24, 0.31, 0.92)
	style.border_color = Color("#edca89")
	style.set_border_width_all(1)
	style.set_corner_radius_all(4)
	style.content_margin_left = 14
	style.content_margin_right = 14
	style.content_margin_top = 7
	style.content_margin_bottom = 7
	return style


func _build_help() -> void:
	_help_panel = PanelContainer.new()
	_help_panel.name = "ContextHelp"
	_help_panel.visible = false
	_help_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_help_panel.z_index = 100
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.025, 0.055, 0.090, 0.96)
	style.border_color = Color("#d0b174")
	style.set_border_width_all(1)
	style.set_corner_radius_all(5)
	style.content_margin_left = 14
	style.content_margin_right = 14
	style.content_margin_top = 10
	style.content_margin_bottom = 10
	_help_panel.add_theme_stylebox_override("panel", style)
	_help_label = RichTextLabel.new()
	_help_label.name = "ContextHelpText"
	_help_label.fit_content = true
	_help_label.custom_minimum_size = Vector2(0, 0)
	_help_label.bbcode_enabled = false
	_help_label.scroll_active = false
	_help_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_help_label.add_theme_font_override("normal_font", _font)
	_help_label.add_theme_font_size_override("normal_font_size", 26)
	_help_label.add_theme_color_override("default_color", Color("#f4ead4"))
	_help_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_help_panel.add_child(_help_label)
	add_child(_help_panel)

	_help_timer = Timer.new()
	_help_timer.one_shot = true
	_help_timer.wait_time = 0.2
	_help_timer.timeout.connect(_show_help_for_owner)
	add_child(_help_timer)


func _connect_help(control: Control, key: String) -> void:
	control.set_meta("help_key", key)
	control.mouse_entered.connect(_schedule_help.bind(control))
	control.mouse_exited.connect(_hide_help_if_owner.bind(control))
	control.focus_entered.connect(_on_help_focus_entered.bind(control))
	control.focus_exited.connect(_hide_help_if_owner.bind(control))
	control.gui_input.connect(_on_control_input.bind(control))


func _on_control_input(event: InputEvent, control: Control) -> void:
	if event is InputEventScreenTouch and event.pressed:
		_schedule_help(control)


func _on_help_focus_entered(control: Control) -> void:
	if not _suppress_focus_help:
		_schedule_help(control)


func _focus_without_help(control: Control) -> void:
	if not is_instance_valid(control) or not control.is_inside_tree():
		return
	_suppress_focus_help = true
	control.grab_focus()
	_suppress_focus_help = false


func _schedule_help(control: Control) -> void:
	if control == _back_button and _stage not in ["sheet", "attributes"]:
		return
	if not is_instance_valid(control) or not control.is_visible_in_tree():
		return
	_help_owner = control
	_help_timer.stop()
	_help_timer.start()


func _show_help_for_owner() -> void:
	if not is_instance_valid(_help_owner) or not _help_owner.is_visible_in_tree():
		return
	var key: String = _help_owner.get_meta("help_key")
	if _help_owner == _back_button and (_stage == "attributes" or (_stage == "sheet" and _sheet.call("corruption_open"))):
		key = "ATTR_HELP_BACK"
	_help_label.text = str(_help_owner.get_meta("help_text")) if _help_owner.has_meta("help_text") else tr(key)
	if _stage == "clan":
		var help_space := find_child("ClanHelpSpace", true, false) as Control
		_help_panel.global_position = help_space.get_global_rect().position
	_help_panel.visible = true
	_layout_help()


func _layout_help() -> void:
	if not is_instance_valid(_help_owner) or not _help_panel.visible:
		return
	var viewport := get_viewport_rect().size
	var width := clampf(viewport.x * 0.28, 330.0, 540.0)
	var clan_help_space := find_child("ClanHelpSpace", true, false) as Control
	if _stage == "clan":
		width = clan_help_space.size.x
	_help_label.custom_minimum_size = Vector2(width - 28, 0)
	_help_panel.size = Vector2(width, 0)
	await get_tree().process_frame
	if not is_instance_valid(_help_owner) or not _help_panel.visible:
		return
	_help_panel.reset_size()
	await get_tree().process_frame
	if not is_instance_valid(_help_owner) or not _help_panel.visible:
		return
	var rect := _help_owner.get_global_rect()
	var panel_size := _help_panel.size
	if _stage == "clan":
		_help_panel.global_position = clan_help_space.get_global_rect().position
		return
	if _stage == "identity":
		var identity_panel := find_child("IdentityPanel", true, false) as Control
		var panel_rect := identity_panel.get_global_rect()
		var difficulty_button := _difficulty_buttons["hard"] as Button
		var help_y := difficulty_button.get_global_rect().end.y + 10.0
		if help_y + panel_size.y <= panel_rect.end.y - 12.0:
			_help_panel.position = Vector2(
				clampf(rect.position.x, panel_rect.position.x + 12.0, panel_rect.end.x - panel_size.x - 12.0),
				help_y
			)
			return
	var x := clampf(rect.position.x, 12.0, viewport.x - panel_size.x - 12.0)
	var y := rect.position.y - panel_size.y - 10.0
	if y < 12.0:
		y = rect.end.y + 10.0
	y = clampf(y, 12.0, viewport.y - panel_size.y - 12.0)
	_help_panel.position = Vector2(x, y)


func _hide_help_if_owner(control: Control) -> void:
	if _help_owner == control:
		_hide_help()


func _hide_help() -> void:
	_help_timer.stop()
	_help_owner = null
	_help_panel.visible = false


func _layout_scene() -> void:
	var view_size := get_viewport_rect().size
	_background.pivot_offset = view_size * 0.5
	_update_responsive_layout(view_size)


func _update_responsive_layout(view_size: Vector2) -> void:
	var short_view := view_size.y < 650.0
	var compact_header := view_size.y < 850.0
	var panel_scale := clampf(view_size.x / 1920.0, 0.70, 1.0)
	var title_size := roundi(clampf(view_size.x * 0.029, 42.0, 56.0))
	var header := find_child("CreationHeader", true, false) as VBoxContainer
	if header != null:
		header.offset_top = 16.0 if compact_header else 28.0
		header.add_theme_constant_override("separation", 2 if compact_header else 6)
	var course := find_child("CreationCourse", true, false) as Label
	if course != null:
		course.add_theme_font_size_override("font_size", 22 if compact_header else 25)
	var title: Label = find_child("CreationTitle", true, false) as Label
	if title != null:
		title.add_theme_font_size_override("font_size", title_size)
	for label in _progress_labels:
		label.add_theme_font_size_override("font_size", 21 if compact_header else 24)
	if is_instance_valid(_name_input):
		_name_input.custom_minimum_size.y = 52.0 if short_view else 60.0
	for button in [_boy_button, _girl_button]:
		if button != null:
			button.custom_minimum_size = Vector2(maxf(145.0, 180.0 * panel_scale), 52.0 if short_view else 60.0)
	for button in _difficulty_buttons.values():
		button.custom_minimum_size = Vector2(maxf(145.0, 180.0 * panel_scale), 52.0 if short_view else 60.0)
	for button in [_direct_button, _quiz_button]:
		if button != null:
			button.custom_minimum_size = Vector2(clampf(view_size.x * 0.24, 260.0, 430.0), 100.0 if short_view else 120.0)
	_footer_layout(view_size)
	_layout_help()


func _footer_layout(view_size: Vector2) -> void:
	var footer := find_child("CreationFooter", true, false) as HBoxContainer
	if footer == null:
		return
	footer.offset_left = clampf(view_size.x * 0.04, 24.0, 72.0)
	footer.offset_right = -clampf(view_size.x * 0.04, 24.0, 72.0)
	footer.offset_top = -clampf(view_size.y * 0.075, 68.0, 82.0)
	footer.offset_bottom = -clampf(view_size.y * 0.017, 12.0, 18.0)


func _on_name_changed(_text: String) -> void:
	_refresh_preview_name()
	_update_next_state()


func _select_boy() -> void:
	_selected_sex = "boy"
	_appearance.call("invalidate_identity", _confirmed_clan, _selected_sex)
	_refresh_identity_portrait()
	_refresh_preview_name()
	_update_next_state()
	_update_sex_buttons()


func _select_girl() -> void:
	_selected_sex = "girl"
	_appearance.call("invalidate_identity", _confirmed_clan, _selected_sex)
	_refresh_identity_portrait()
	_refresh_preview_name()
	_update_next_state()
	_update_sex_buttons()


func _refresh_identity_portrait() -> void:
	if _selector_ready:
		_portrait.texture = _selector.call("academy_texture", _confirmed_clan, _selected_sex) as Texture2D
	else:
		_portrait.texture = _boy_texture if _selected_sex == "boy" else _girl_texture


func _update_sex_buttons() -> void:
	_boy_button.button_pressed = _selected_sex == "boy"
	_girl_button.button_pressed = _selected_sex == "girl"


func _select_difficulty(value: String) -> void:
	_difficulty = value
	_update_difficulty()


func _update_difficulty() -> void:
	for key in _difficulty_buttons:
		(_difficulty_buttons[key] as Button).button_pressed = key == _difficulty
	_update_next_state()


func _refresh_preview_name() -> void:
	var name := _name_input.text.strip_edges()
	var label := find_child("PreviewName", true, false) as Label
	if label == null:
		return
	if name.is_empty():
		label.text = tr("CREATE_NEW_GIRL") if _selected_sex == "girl" else tr("CREATE_NEW_BOY")
	else:
		label.text = name


func _update_next_state() -> void:
	if _stage == "identity":
		_next_button.disabled = _name_input.text.strip_edges().is_empty()
	elif _stage == "clan":
		_next_button.disabled = true
	elif _stage == "selector":
		_next_button.disabled = not _selector_ready
	elif _stage == "quiz":
		_next_button.disabled = not _questionnaire.call("can_advance")
	elif _stage == "appearance":
		_next_button.disabled = not _appearance.call("is_valid_choice")


func _show_identity() -> void:
	_hide_help()
	_stage = "identity"
	_identity_page.visible = true
	_clan_page.visible = false
	_selector.visible = false
	_questionnaire.visible = false
	_appearance.visible = false
	_sheet.visible = false
	_refresh_identity_portrait()
	_refresh_text()
	_update_progress()
	_refresh_preview_name()
	_update_sex_buttons()
	_update_difficulty()
	_update_next_state()


func _show_clan() -> void:
	_hide_help()
	_stage = "clan"
	_identity_page.visible = false
	_clan_page.visible = true
	_selector.visible = false
	_questionnaire.visible = false
	_appearance.visible = false
	_sheet.visible = false
	(find_child("DraftClanHint", true, false) as Label).visible = _quiz_button.disabled
	_refresh_text()
	_update_progress()
	_update_clan_method()
	_update_next_state()


func _update_progress() -> void:
	_creation_veil.visible = _stage in ["identity", "clan", "selector", "appearance", "sheet", "attributes"]
	if _progress_labels.is_empty():
		return
	var active_index := 0 if _stage == "identity" else (3 if _stage in ["sheet", "attributes"] else (2 if _stage == "appearance" else 1))
	for index in _progress_labels.size():
		var label := _progress_labels[index]
		label.modulate = Color("#edca89") if index == active_index else Color(0.84, 0.84, 0.82, 0.9)


func _select_clan_method(value: String) -> void:
	_clan_method = value
	_update_clan_method()
	_update_next_state()
	if value == "direct" and _selector_ready:
		_selector_origin = "clan"
		_show_selector()
	elif value == "quiz":
		_show_questionnaire()


func _show_questionnaire() -> void:
	_hide_help()
	_quiz_started = true
	_stage = "quiz"
	_identity_page.visible = false
	_clan_page.visible = false
	_selector.visible = false
	_questionnaire.visible = true
	_appearance.visible = false
	_sheet.visible = false
	_questionnaire.call("set_confirmed_clan", _confirmed_clan)
	_questionnaire.call("refresh")
	_refresh_text()
	_update_progress()
	_update_next_state()
	_questionnaire.call("focus_current")


func _on_questionnaire_changed() -> void:
	if _stage == "quiz" and is_instance_valid(_next_button):
		_refresh_text()
		_update_next_state()


func _on_questionnaire_catalog(clan_id: String) -> void:
	if not _selector_ready:
		push_error("Cannot open the clan selector.")
		return
	_selector_origin = "quiz"
	if not clan_id.is_empty():
		_selector.call("inspect", clan_id)
	_show_selector()


func _on_questionnaire_choose(clan_id: String) -> void:
	var result: Dictionary = _questionnaire.get("result")
	if not _selector_ready or not result.get("recommendations", []).has(clan_id):
		push_error("Cannot confirm questionnaire clan: " + clan_id)
		return
	_selector.call("inspect", clan_id)
	_confirmed_clan = _selector.call("confirm")
	if _appearance_ready and _appearance.call("supports_clan", _confirmed_clan):
		_show_appearance("quiz")
		return
	_appearance.call("invalidate_identity", _confirmed_clan, _selected_sex)
	_questionnaire.call("set_confirmed_clan", _confirmed_clan)
	_questionnaire.call("show_confirmation")


func _show_selector() -> void:
	_hide_help()
	_stage = "selector"
	_identity_page.visible = false
	_clan_page.visible = false
	_questionnaire.visible = false
	_appearance.visible = false
	_sheet.visible = false
	_selector.visible = true
	_selector.call("set_sex", _selected_sex)
	_selector.call("refresh")
	_refresh_text()
	_update_progress()
	_update_next_state()
	var current_button := _selector.find_child("Clan_" + str(_selector.get("inspected_id")), true, false) as Control
	if current_button != null:
		call_deferred("_focus_without_help", current_button)


func _show_appearance(origin: String) -> void:
	if not _appearance.call("open", _confirmed_clan, _selected_sex):
		push_error("Cannot open appearance for the current identity.")
		return
	if not _attributes.call("open", _confirmed_clan):
		push_error("Cannot update attributes for the confirmed clan.")
		return
	_hide_help()
	_appearance_origin = origin
	_stage = "appearance"
	_identity_page.visible = false
	_clan_page.visible = false
	_selector.visible = false
	_questionnaire.visible = false
	_appearance.visible = true
	_sheet.visible = false
	_refresh_text()
	_update_progress()
	_update_next_state()
	var preset := _appearance.find_child("Preset_" + str(_appearance.get("preset_id")), true, false) as Control
	if preset != null:
		call_deferred("_focus_without_help", preset)


func _on_appearance_changed() -> void:
	if _stage == "appearance" and is_instance_valid(_next_button):
		_update_next_state()


func _on_corruption_changed() -> void:
	_hide_help()
	_refresh_text()


func _on_corruption_speed_changed(value: float) -> void:
	var tray := _attributes.get("_tray") as Node3D
	if is_instance_valid(tray):
		tray.set("speed", value)


func _update_clan_method() -> void:
	if is_instance_valid(_direct_button):
		_direct_button.button_pressed = _clan_method == "direct"
	if is_instance_valid(_quiz_button):
		_quiz_button.button_pressed = _clan_method == "quiz"


func _on_back_pressed() -> void:
	_hide_help()
	if _stage == "attributes":
		_attributes.call("end_presentation")
		_show_sheet()
		return
	if _stage == "sheet":
		if _sheet.call("close_corruption"):
			return
		_show_appearance(_appearance_origin)
		return
	if _stage == "appearance":
		if _appearance_origin == "quiz":
			_show_questionnaire()
		else:
			_show_selector()
		return
	if _stage == "selector":
		if _selector_origin == "quiz":
			_show_questionnaire()
		else:
			_show_clan()
			call_deferred("_focus_without_help", _direct_button)
		return
	if _stage == "quiz":
		if not _questionnaire.call("back"):
			_show_clan()
			call_deferred("_focus_without_help", _quiz_button)
		return
	if _stage == "clan":
		_show_identity()
		call_deferred("_focus_without_help", _name_input)
		return
	if _quiz_started:
		_exit_confirmation.popup_centered()
	else:
		MenuLauncher.return_to_menu()


func _on_next_pressed() -> void:
	_hide_help()
	if _stage == "identity":
		_show_clan()
		call_deferred("_focus_without_help", _direct_button)
	elif _stage == "selector":
		_confirmed_clan = _selector.call("confirm")
		if _appearance_ready and _appearance.call("supports_clan", _confirmed_clan):
			_show_appearance("selector")
		else:
			_appearance.call("invalidate_identity", _confirmed_clan, _selected_sex)
	elif _stage == "quiz":
		_questionnaire.call("advance")
	elif _stage == "appearance" and _appearance.call("is_valid_choice"):
		_show_sheet()


func _show_sheet() -> void:
	if not _sheet.call("refresh_sheet", _name_input.text.strip_edges(), _difficulty):
		push_error("Cannot enter character sheet.")
		return
	_hide_help()
	_stage = "sheet"
	_appearance.visible = false
	_attributes.visible = false
	var tray := _attributes.get("_tray") as Node3D
	if is_instance_valid(tray):
		_sheet.call("set_ceremony_speed", tray.get("speed"))
	_sheet.call("set_corruption_available", int(_attributes.get("confirmed_group")) >= 0 and not (_attributes.get("confirmed_values") as Dictionary).is_empty())
	_sheet.visible = true
	_refresh_text()
	_update_progress()
	call_deferred("_focus_without_help", _back_button)


func _show_attributes() -> void:
	if not _attributes.call("open", _confirmed_clan):
		push_error("Cannot open character attributes.")
		return
	_hide_help()
	_stage = "attributes"
	_sheet.visible = false
	_attributes.visible = true
	_refresh_text()
	_update_progress()
	var target: Control = _attributes.call("initial_focus")
	if target != null:
		call_deferred("_focus_without_help", target)


func _on_fullscreen_pressed() -> void:
	var fullscreen := DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN
	DisplayServer.window_set_mode(
		DisplayServer.WINDOW_MODE_WINDOWED if fullscreen else DisplayServer.WINDOW_MODE_FULLSCREEN
	)
	_save_preferences()
	_refresh_text()


func _save_preferences() -> void:
	var config := ConfigFile.new()
	var error := config.load(SETTINGS_PATH)
	if error != OK and error != ERR_FILE_NOT_FOUND:
		push_error("Could not load character creation preferences: " + error_string(error))
		return
	config.set_value(
		"menu",
		"fullscreen",
		DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN
	)
	error = config.save(SETTINGS_PATH)
	if error != OK:
		push_error("Could not save character creation preferences: " + error_string(error))


func _refresh_text() -> void:
	if not is_instance_valid(_back_button):
		return
	var course := find_child("CreationCourse", true, false) as Label
	var title := find_child("CreationTitle", true, false) as Label
	if course != null:
		course.text = tr("CREATE_COURSE")
	if title != null:
		title.text = tr("CLAN_TITLE") if _stage == "selector" else (tr("CLAN_QUIZ_TITLE") if _stage == "quiz" else tr("CREATE_TITLE"))
	_name_input.placeholder_text = tr("CREATE_NAME_PLACEHOLDER")
	_back_button.text = tr("CREATE_BACK")
	_next_button.text = tr("CLAN_CONFIRM") if _stage == "selector" else tr("CREATE_NEXT")
	_next_button.visible = _stage not in ["sheet", "attributes"] and (_stage != "quiz" or _questionnaire.get("mode") == "question")
	if _stage == "quiz":
		_back_button.text = tr("CLAN_QUIZ_BACK")
		var is_last: bool = int(_questionnaire.get("index")) == 13
		_next_button.text = tr("CLAN_QUIZ_RESULTS") if is_last else tr("CLAN_QUIZ_NEXT")
	elif _stage == "appearance":
		_back_button.text = tr("appearance.back")
		_next_button.text = tr("appearance.next")
	elif _stage == "sheet":
		_back_button.text = tr("ATTR_BACK" if _sheet.call("corruption_open") else "CREATE_SHEET_BACK")
	elif _stage == "attributes":
		_back_button.text = tr("ATTR_BACK")
	var name_label := find_child("NameLabel", true, false) as Label
	var sex_label := find_child("SexLabel", true, false) as Label
	var difficulty_label := find_child("DifficultyLabel", true, false) as Label
	if name_label != null:
		name_label.text = tr("CREATE_NAME")
	if sex_label != null:
		sex_label.text = tr("CREATE_SEX")
	if difficulty_label != null:
		difficulty_label.text = tr("CREATE_DIFFICULTY")
	_boy_button.text = tr("CREATE_BOY")
	_girl_button.text = tr("CREATE_GIRL")
	for key in _difficulty_buttons:
		var difficulty_key := "CREATE_NORMAL"
		if key == "easy":
			difficulty_key = "CREATE_EASY"
		elif key == "hard":
			difficulty_key = "CREATE_HARD"
		(_difficulty_buttons[key] as Button).text = tr(difficulty_key)
	if is_instance_valid(_direct_button):
		_direct_button.text = tr("CREATE_DIRECT") + "\n" + tr("CREATE_DIRECT_DETAIL")
	if is_instance_valid(_quiz_button):
		_quiz_button.text = tr("CREATE_QUIZ") + "\n" + tr("CREATE_QUIZ_DETAIL")
	var fullscreen := DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN
	_fullscreen_button.text = tr("CREATE_FULLSCREEN_EXIT") if fullscreen else tr("CREATE_FULLSCREEN")
	for index in _progress_labels.size():
		var keys := ["CREATE_IDENTITY", "CREATE_CLAN", "CREATE_APPEARANCE", "CREATE_SHEET"]
		_progress_labels[index].text = tr(keys[index])
	var caption := find_child("PreviewCaption", true, false) as Label
	if caption != null:
		caption.text = (tr("CREATE_UNASSIGNED") if _confirmed_clan.is_empty() else tr("CREATE_CLAN_CHOSEN")).to_upper()
	if is_instance_valid(find_child("ClanMethodTitle", true, false)):
		(find_child("ClanMethodTitle", true, false) as Label).text = tr("CREATE_CLAN_METHOD")
	if is_instance_valid(find_child("DraftClanHint", true, false)):
		(find_child("DraftClanHint", true, false) as Label).text = tr("CREATE_DRAFT_CLAN_HINT")
	if _selector_ready:
		_selector.call("refresh")
	if is_instance_valid(_exit_confirmation):
		_exit_confirmation.dialog_text = tr("CLAN_QUIZ_EXIT_CONFIRM")
		_exit_confirmation.ok_button_text = tr("CLAN_QUIZ_ACCEPT")
		_exit_confirmation.cancel_button_text = tr("CLAN_QUIZ_CANCEL")
	_refresh_preview_name()


func _on_locale_changed(_locale: String) -> void:
	_refresh_text()
	if is_instance_valid(_questionnaire):
		_questionnaire.call("refresh")
		if _stage == "quiz":
			_questionnaire.call("focus_current")
	if is_instance_valid(_appearance) and _appearance_ready:
		_appearance.call("refresh")
	if _stage == "sheet" and not _sheet.call("refresh_sheet", _name_input.text.strip_edges(), _difficulty):
		push_error("Cannot refresh character sheet translations.")
	if _stage == "attributes":
		_attributes.call("refresh")
	if is_instance_valid(_help_owner) and _help_panel.visible:
		_show_help_for_owner()
