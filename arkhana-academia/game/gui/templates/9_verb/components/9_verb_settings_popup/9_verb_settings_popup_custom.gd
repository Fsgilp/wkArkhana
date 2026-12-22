@tool
extends "9_verb_settings_popup.gd"

const POPUP_CURSOR := preload("res://game/gui/popup_cursor.gd")

@onready var language_option: OptionButton = %LanguageOption
@onready var title_label: Label = %Title


func _ready() -> void:
	super()
	if Engine.is_editor_hint():
		return

	var popup_cursor := POPUP_CURSOR.new()
	add_child(popup_cursor)
	popup_cursor.watch(language_option.get_popup())
	language_option.add_item("Español")
	language_option.set_item_metadata(0, "es")
	language_option.add_item("English")
	language_option.set_item_metadata(1, "en")
	language_option.item_selected.connect(_on_language_selected)
	GameLocale.locale_changed.connect(_refresh_language_selection)
	GameLocale.locale_changed.connect(_refresh_text)
	_refresh_language_selection(GameLocale.current_locale)
	_refresh_text(GameLocale.current_locale)


func _on_language_selected(index: int) -> void:
	GameLocale.set_locale(str(language_option.get_item_metadata(index)))


func _refresh_language_selection(locale: String) -> void:
	for index in language_option.item_count:
		if language_option.get_item_metadata(index) == locale:
			language_option.select(index)
			return


func _refresh_text(_locale: String) -> void:
	title_label.text = tr("Settings")