extends Control
const PanelPC := preload("res://game/gui/character_creation/initial_corruption_panel.gd")
const FONT := preload("res://CormorantGaramond-Regular.ttf")
var panel := PanelPC.new()

func _ready() -> void:
	for lang in ["es","en"]:
		TranslationServer.add_translation(load("res://b03."+lang+".translation"))
	TranslationServer.set_locale("es")
	add_child(panel)
	panel.setup(FONT,make_button)

func make_button(id: String, key: String) -> Button:
	var btn := Button.new()
	btn.name = id
	btn.text = tr(key)
	btn.add_theme_font_override("font", FONT)
	btn.add_theme_font_size_override("font_size", 25)
	btn.add_theme_color_override("font_color",Color("f6e1ba"))
	btn.custom_minimum_size = Vector2(220,52)
	for state in ["normal","hover","pressed","disabled"]:
		var style := StyleBoxFlat.new()
		style.bg_color = Color("172839") if state in ["normal","disabled"] else Color("624824")
		style.border_color = Color("b89557")
		style.set_border_width_all(1)
		style.set_corner_radius_all(4)
		btn.add_theme_stylebox_override(state,style)
	return btn

func _unhandled_key_input(event: InputEvent) -> void:
	if event.is_pressed() and not event.is_echo() and event.keycode == KEY_L:
		TranslationServer.set_locale("en" if TranslationServer.get_locale()=="es" else "es")
		panel.refresh()
