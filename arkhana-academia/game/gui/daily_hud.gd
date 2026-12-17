extends Control

@onready var day_label: Label = %DayLabel
@onready var visits_label: Label = %VisitsLabel
@onready var map_button: Button = %MapButton
@onready var map_panel: PanelContainer = %MapPanel
@onready var dormitory_button: Button = %DormitoryButton
@onready var herbology_button: Button = %HerbologyButton
@onready var rest_button: Button = %RestButton
@onready var close_map_button: Button = %CloseMapButton


func _ready() -> void:
	map_button.pressed.connect(_toggle_map)
	dormitory_button.pressed.connect(_travel_to.bind("Dormitorio"))
	herbology_button.pressed.connect(_travel_to.bind("Herbolaria"))
	rest_button.pressed.connect(_rest)
	close_map_button.pressed.connect(map_panel.hide)
	DailySchedule.state_changed.connect(_refresh)
	GameLocale.locale_changed.connect(_localize)
	_localize(GameLocale.current_locale)


func _unhandled_key_input(event: InputEvent) -> void:
	if (
		event is InputEventKey
		and event.pressed
		and not event.echo
		and event.keycode == KEY_M
		and not G.is_blocked
	):
		_toggle_map()
		get_viewport().set_input_as_handled()


func _toggle_map() -> void:
	map_panel.visible = not map_panel.visible


func _travel_to(destination: String) -> void:
	var succeeded: bool = await DailySchedule.travel_to_room(destination)
	map_panel.hide()
	_refresh()
	if not succeeded:
		G.show_system_text(DailySchedule.last_error)


func _rest() -> void:
	var succeeded: bool = await DailySchedule.rest_for_next_day()
	map_panel.hide()
	_refresh()
	if not succeeded:
		G.show_system_text(DailySchedule.last_error)


func _localize(_locale: String) -> void:
	map_button.text = tr("Map")
	dormitory_button.text = tr("Dormitorio")
	herbology_button.text = tr("Sala de Herbolaria")
	rest_button.text = tr("Rest")
	close_map_button.text = tr("Close map")
	_refresh()


func _refresh() -> void:
	day_label.text = DailySchedule.get_day_label()
	visits_label.text = DailySchedule.get_visits_label()
	dormitory_button.disabled = not DailySchedule.can_visit("Dormitorio")
	herbology_button.disabled = not DailySchedule.can_visit("Herbolaria")
	rest_button.disabled = not DailySchedule.can_rest()
