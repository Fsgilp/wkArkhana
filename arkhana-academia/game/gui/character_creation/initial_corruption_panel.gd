extends Control

signal focus_back_requested
signal focus_requested(control: Control)
signal speed_changed(value: float)

const Stage := preload("res://game/gui/ceremonial_dice/stage_hd.gd")
const Dice := preload("res://game/gui/ceremonial_dice/d20/d20.gd")
const SETTINGS_PATH := "user://main_menu_settings.cfg"
const SIZE := Vector2(1300,620)
var record: RefCounted
var tray := Dice.new()
var rng := RandomNumberGenerator.new()
var die_provider: Callable
var motion_enabled := true
var board := Panel.new()
var title := Label.new()
var description := Label.new()
var result := Label.new()
var legend := Label.new()
var roll: Button
var speed: Button
var skip: Button
var revealed := false
var failed := false

func setup(font: Font, factory: Callable, draft: RefCounted, help: Callable) -> void:
	record = draft
	rng.randomize()
	die_provider = _face
	name = "InitialCorruption"
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(board)
	board.size = SIZE
	var style := StyleBoxFlat.new()
	style.bg_color = Color("08121df5")
	style.border_color = Color("cda664")
	style.set_border_width_all(1)
	style.set_corner_radius_all(6)
	board.add_theme_stylebox_override("panel",style)
	for label: Label in [title,description,result,legend]:
		board.add_child(label)
		label.add_theme_font_override("font",font)
		label.add_theme_font_size_override("font_size",34 if label in [title,result] else 24)
		label.add_theme_color_override("font_color",Color("ecc888") if label in [title,result] else Color("f5ead4"))
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.size.x = 1240
		label.position.x = 30
	title.name = "CorruptionTitle"
	description.name = "CorruptionDescription"
	result.name = "CorruptionResult"
	legend.name = "CorruptionLegend"
	title.position.y = 12
	description.position.y = 60
	result.position.y = 454
	legend.position.y = 500
	var container := SubViewportContainer.new()
	container.name = "CorruptionDiceContainer"
	container.position = Vector2(30,100)
	container.size = Vector2(1240,350)
	container.stretch = true
	container.mouse_filter = Control.MOUSE_FILTER_IGNORE
	board.add_child(container)
	var viewport := SubViewport.new()
	viewport.name = "CorruptionDiceViewport"
	viewport.own_world_3d = true
	viewport.msaa_3d = Viewport.MSAA_4X
	container.add_child(viewport)
	var world := Node3D.new()
	viewport.add_child(world)
	Stage.build(world)
	Dice.frame_camera(world)
	world.add_child(tray)
	tray.name = "CorruptionD20"
	tray.hide()
	tray.settled.connect(_reveal)
	tray.finished.connect(_reveal)
	var bar := HBoxContainer.new()
	bar.position = Vector2(30,550)
	bar.size.x = 1240
	bar.alignment = BoxContainer.ALIGNMENT_CENTER
	bar.add_theme_constant_override("separation",16)
	board.add_child(bar)
	roll = factory.call("RollPC","PC_ROLL")
	speed = factory.call("SpeedPC","PC_SPEED")
	skip = factory.call("SkipPC","PC_SKIP")
	for button: Button in [roll,speed,skip]:
		bar.add_child(button)
	roll.pressed.connect(start)
	speed.pressed.connect(toggle_speed)
	skip.pressed.connect(tray.skip)
	help.call(roll, "PC_INFO")
	help.call(speed, "PC_HELP_SPEED")
	help.call(skip, "PC_HELP_SKIP")
	resized.connect(_layout)
	_layout()
	refresh()

func _layout() -> void:
	var factor := minf(size.x/SIZE.x,size.y/SIZE.y)
	board.scale = Vector2.ONE * factor
	board.position = (size - SIZE * factor)/2

func _face() -> int:
	return rng.randi_range(1,20)

func start() -> void:
	if tray.active or not record.snapshot().is_empty():
		return
	var data: Dictionary = record.generate(die_provider)
	failed = data.is_empty()
	if failed:
		push_error("Could not generate initial corruption; no result was retained.")
	elif not tray.play_roll(data):
		push_error("Could not present the recorded initial corruption.")
		revealed = true
		focus_back_requested.emit()
	else:
		tray.show()
		if motion_enabled:
			skip.disabled = false
			focus_requested.emit(skip)
		else:
			tray.skip()
	refresh()

func toggle_speed() -> void:
	tray.speed = 2.0 if tray.speed == 1.0 else 1.0
	speed_changed.emit(tray.speed)
	refresh()

func _reveal(_total: int) -> void:
	var first_reveal := not revealed
	revealed = true
	refresh()
	if first_reveal:
		focus_back_requested.emit()

func _read_motion_setting(path: String) -> bool:
	var config := ConfigFile.new()
	var error := config.load(path)
	if error != OK and error != ERR_FILE_NOT_FOUND:
		push_error("Could not load character creation preferences: " + error_string(error))
	var value: Variant = config.get_value("menu", "ambient_motion", true)
	if typeof(value) != TYPE_BOOL:
		push_warning("Invalid ambient-motion setting; using the default.")
		value = true
	return value

func open() -> void:
	motion_enabled = _read_motion_setting(SETTINGS_PATH)
	var data: Dictionary = record.snapshot()
	if not data.is_empty():
		revealed = true
		if not tray.active and not tray.visible:
			if tray.play_roll(data):
				tray.show()
				tray.skip()
			else:
				push_error("Could not present the recorded initial corruption.")
	refresh()

func refresh() -> void:
	var data: Dictionary = record.snapshot()
	title.text = tr("PC_TITLE")
	description.text = tr("PC_INFO")
	legend.text = tr("PC_LEGEND")
	roll.text = tr("PC_ROLL")
	roll.tooltip_text = tr("PC_INFO")
	speed.text = tr("PC_SPEED") % int(tray.speed)
	skip.text = tr("PC_SKIP")
	roll.disabled = not data.is_empty()
	skip.disabled = not tray.active
	speed.disabled = not data.is_empty() and not tray.active
	if revealed and not data.is_empty():
		result.text = tr("PC_DETAIL") % (data["values"] + [data["sum"]])
	elif tray.active:
		result.text = tr("PC_ROLLING")
	else:
		result.text = tr("PC_ERROR" if failed else "PC_READY")
