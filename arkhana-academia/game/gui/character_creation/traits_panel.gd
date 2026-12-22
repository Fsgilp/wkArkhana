extends Control

signal changed
signal focus_requested(control: Control)
signal focus_back_requested
signal speed_changed(value: float)

const STAGE := preload("res://game/gui/ceremonial_dice/stage_hd.gd")
const DICE := preload("res://game/gui/ceremonial_dice/trait_dice.gd")
const SIZE := Vector2(1300, 620)

var record: RefCounted
var die_provider: Callable
var tray := DICE.new()
var board := Panel.new()
var title := Label.new()
var heading := Label.new()
var slots := Label.new()
var legend := Label.new()
var detail := Label.new()
var rows: Array[Button] = []
var roll: Button
var speed: Button
var skip: Button
var data: Dictionary = {}
var queue: Array = []
var current := -1
var selected := -1
var revealed_count := 0
var secondary := false
var playing := false
var failed := false
var motion_enabled := true


func setup(font: Font, factory: Callable, draft: RefCounted, d6: Callable, help: Callable) -> void:
	name = "TraitsPanel"
	record = draft
	die_provider = d6
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	board.name = "TraitsArtboard"
	board.size = SIZE
	var style := StyleBoxFlat.new()
	style.bg_color = Color("08121df5")
	style.border_color = Color("cda664")
	style.set_border_width_all(1)
	style.set_corner_radius_all(6)
	board.add_theme_stylebox_override("panel", style)
	add_child(board)
	_add_label(title, "TraitsTitle", font, 34, Vector2(20, 10), Vector2(1260, 42), Color("#ecc888"))
	_add_label(heading, "TraitsHeading", font, 26, Vector2(20, 56), Vector2(710, 36), Color("#ecc888"))
	var container := SubViewportContainer.new()
	container.name = "TraitsDiceContainer"
	container.position = Vector2(20, 94)
	container.size = Vector2(710, 245)
	container.stretch = true
	container.mouse_filter = Control.MOUSE_FILTER_IGNORE
	board.add_child(container)
	var viewport := SubViewport.new()
	viewport.name = "TraitsDiceViewport"
	viewport.own_world_3d = true
	viewport.msaa_3d = Viewport.MSAA_4X
	container.add_child(viewport)
	var world := Node3D.new()
	viewport.add_child(world)
	STAGE.build(world)
	world.add_child(tray)
	tray.name = "TraitsD6"
	tray.hide()
	tray.settled.connect(_reveal_roll)
	tray.finished.connect(_next)
	_add_label(slots, "TraitsSlots", font, 23, Vector2(20, 341), Vector2(710, 32), Color("#f5ead4"))
	for i in 4:
		var button: Button = factory.call("TraitRow%d" % i, "TRAIT_HELP_ROW")
		button.position = Vector2(752, 67 + i * 75)
		button.size = Vector2(525, 66)
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.add_theme_font_size_override("font_size", 22)
		button.add_theme_stylebox_override("disabled", button.get_theme_stylebox("normal"))
		button.pressed.connect(inspect_row.bind(i))
		help.call(button, "TRAIT_HELP_ROW")
		board.add_child(button)
		rows.append(button)
	var scroll := ScrollContainer.new()
	scroll.name = "TraitsDetailScroll"
	scroll.position = Vector2(25, 385)
	scroll.size = Vector2(1250, 125)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.focus_mode = Control.FOCUS_ALL
	board.add_child(scroll)
	detail.name = "TraitsDetail"
	detail.custom_minimum_size.x = 1210
	detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	detail.add_theme_font_override("font", font)
	detail.add_theme_font_size_override("font_size", 23)
	detail.add_theme_color_override("font_color", Color("#f5ead4"))
	scroll.add_child(detail)
	var bar := HBoxContainer.new()
	bar.position = Vector2(25, 550)
	bar.size = Vector2(680, 52)
	bar.add_theme_constant_override("separation", 12)
	board.add_child(bar)
	roll = factory.call("TraitsRoll", "TRAIT_ROLL")
	speed = factory.call("TraitsSpeed", "TRAIT_SPEED")
	skip = factory.call("TraitsSkip", "TRAIT_SKIP")
	for button in [roll, speed, skip]:
		bar.add_child(button)
	roll.pressed.connect(start)
	speed.pressed.connect(toggle_speed)
	skip.pressed.connect(finish)
	help.call(roll, "TRAIT_HELP_ROLL")
	help.call(speed, "TRAIT_HELP_SPEED")
	help.call(skip, "TRAIT_HELP_SKIP")
	_add_label(legend, "TraitsLegend", font, 21, Vector2(725, 558), Vector2(540, 36), Color("#ecc888"))
	resized.connect(_layout)
	_layout()
	refresh()


func _add_label(label: Label, node_name: String, font: Font, font_size: int, pos: Vector2, dimensions: Vector2, color: Color) -> void:
	label.name = node_name
	label.position = pos
	label.size = dimensions
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_override("font", font)
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	board.add_child(label)


func _layout() -> void:
	var factor := minf(size.x / SIZE.x, size.y / SIZE.y)
	board.scale = Vector2.ONE * factor
	board.position = (size - SIZE * factor) * 0.5


func open(animate: bool = true) -> void:
	motion_enabled = animate
	data = record.snapshot()
	if not data.is_empty():
		playing = false
		queue.clear()
		revealed_count = data.rows.size()
		inspect_row(0)
	refresh()


func start() -> void:
	if playing or not record.snapshot().is_empty():
		return
	var history: Dictionary = record.generate(die_provider)
	if not history.has("rows"):
		push_error("Could not generate initial traits: " + str(history))
		failed = true
		refresh()
		return
	data = history
	revealed_count = 0
	queue.clear()
	for i in 4:
		queue.append([i, data.rows[i].pair])
	for i in 4:
		if data.rows[i].has("face"):
			queue.append([i, [data.rows[i].face]])
	playing = true
	changed.emit()
	if motion_enabled:
		_next(0)
		focus_requested.emit(skip)
	else:
		finish()


func _next(_value: int) -> void:
	if not playing:
		return
	if queue.is_empty():
		_complete()
		return
	var item: Array = queue.pop_front()
	current = item[0]
	secondary = item[1].size() == 1
	tray.show()
	if not tray.present(item[1]):
		push_error("Could not present recorded trait dice.")
		failed = true
		finish()
		return
	refresh()


func _reveal_roll(_value: int) -> void:
	if playing and not secondary and current >= 0:
		revealed_count = maxi(revealed_count, current + 1)
		refresh()


func finish() -> void:
	if not playing:
		return
	playing = false
	queue.clear()
	if tray.active:
		tray.skip()
	_complete()


func _complete() -> void:
	playing = false
	queue.clear()
	revealed_count = data.rows.size()
	inspect_row(0)
	refresh()
	changed.emit()
	focus_back_requested.emit()


func toggle_speed() -> void:
	tray.speed = 2.0 if tray.speed == 1.0 else 1.0
	speed_changed.emit(tray.speed)
	refresh()


func inspect_row(index: int) -> void:
	if data.is_empty() or playing or index < 0 or index >= data.rows.size():
		return
	selected = index
	var row: Dictionary = data.rows[index]
	tray.show()
	if tray.active:
		tray.skip()
	if not tray.present(row.pair):
		push_error("Could not display the recorded trait faces.")
		failed = true
	else:
		tray.skip()
	refresh()


func _category(index: int) -> String:
	return tr("TRAIT_ADV" if index < 2 else "TRAIT_DIS") % (index % 2 + 1)


func _secondary_name(row: Dictionary) -> String:
	var code: String = row.id.substr(1)
	var group := floori(float(row.face - 1) / (3.0 if code == "36" else 2.0)) + 1
	return tr("TRAIT_EXTRA_%s_%d" % [code, group])


func _visible_status(index: int) -> String:
	var row: Dictionary = data.rows[index]
	if not playing:
		return row.status
	var id: String = row.id
	var opposite := ("D" if id.begins_with("V") else "V") + id.substr(1)
	var duplicate := false
	for i in revealed_count:
		if data.rows[i].id == opposite:
			return "neutralized"
		if i < index and data.rows[i].id == id:
			duplicate = true
	return "duplicate" if duplicate else "active"


func refresh() -> void:
	title.text = tr("TRAIT_TITLE")
	roll.text = tr("TRAIT_ROLL")
	speed.text = tr("TRAIT_SPEED") % int(tray.speed)
	skip.text = tr("TRAIT_SKIP")
	legend.text = tr("TRAIT_LEGEND")
	roll.disabled = not data.is_empty()
	speed.disabled = not data.is_empty() and not playing
	skip.disabled = not playing
	heading.text = tr("TRAIT_SUBTITLE")
	slots.text = tr("TRAIT_DIGITS")
	detail.text = tr("TRAIT_ERROR" if failed else ("TRAIT_ROLLING" if playing else "TRAIT_READY"))
	if playing and current >= 0:
		heading.text = (tr("TRAIT_SECONDARY") + " · " if secondary else "") + _category(current)
		slots.text = tr("TRAIT_SECONDARY") if secondary else tr("TRAIT_DIGITS")
	elif not data.is_empty() and selected >= 0:
		var row: Dictionary = data.rows[selected]
		heading.text = _category(selected) + " · " + row.id.substr(1)
		var explanation := tr("TRAIT_%s_EFFECT" % row.id)
		if row.status == "neutralized":
			explanation = tr("TRAIT_NEUTRALIZED_DETAIL") + "\n" + explanation
		elif row.status == "duplicate":
			explanation = tr("TRAIT_DUPLICATE_DETAIL") + "\n" + explanation
		detail.text = tr("TRAIT_%s_NAME" % row.id) + " · " + explanation
		if row.has("face"):
			detail.text += "\n" + tr("TRAIT_SECONDARY_RESULT") % [row.face, _secondary_name(row)]
	if failed:
		detail.text = tr("TRAIT_ERROR")
	for i in rows.size():
		var button := rows[i]
		button.disabled = data.is_empty() or playing
		button.text = _category(i)
		if playing and i < revealed_count:
			button.add_theme_color_override("font_disabled_color", Color("#eee5d1"))
		else:
			button.remove_theme_color_override("font_disabled_color")
		if not data.is_empty() and i < revealed_count:
			var row: Dictionary = data.rows[i]
			var status := ""
			var visible_status := _visible_status(i)
			if visible_status == "neutralized":
				status = " · " + tr("TRAIT_NEUTRALIZED")
			elif visible_status == "duplicate":
				status = " · " + tr("TRAIT_DUPLICATE")
			button.text += " · " + row.id.substr(1) + status + "\n" + tr("TRAIT_%s_NAME" % row.id)
