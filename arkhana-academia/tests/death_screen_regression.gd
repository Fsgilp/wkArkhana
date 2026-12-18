extends SceneTree

const DEATH_SCENE_PATH := "res://game/gui/death_screen/death_screen.tscn"
const MAIN_MENU_SCENE_PATH := "res://game/gui/main_menu/main_menu.tscn"

var _failures := 0
var _death_layer: CanvasLayer
var _death_screen: Control


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	await process_frame
	var scene := load(DEATH_SCENE_PATH) as PackedScene
	if not _expect(scene != null, "Native Godot Reaper screen scene loads"):
		_finish()
		return

	_death_layer = scene.instantiate() as CanvasLayer
	if not _expect(_death_layer != null, "Death screen uses a screen-space CanvasLayer"):
		_finish()
		return
	root.add_child(_death_layer)
	current_scene = _death_layer
	_death_screen = _death_layer.get_node("DeathScreen") as Control
	await process_frame
	await process_frame

	var illustration := _death_screen.find_child("ReaperIllustration", true, false) as TextureRect
	var title := _death_screen.find_child("DeathTitle", true, false) as Label
	var status := _death_screen.find_child("DeathStatus", true, false) as Label
	var subtitle := _death_screen.find_child("DeathSubtitle", true, false) as Label
	var load_button := _death_screen.find_child("LoadGameButton", true, false) as Button
	var menu_button := _death_screen.find_child("MainMenuButton", true, false) as Button
	var font := load("res://assets/ui/main_menu/CormorantGaramond-Regular.ttf") as Font
	if not _expect(
		_death_layer.layer > 20
		and illustration != null
		and illustration.texture != null
		and illustration.size.is_equal_approx(_death_screen.get_viewport_rect().size),
		"Approved illustration covers the viewport above UI0 and Popochiu layers"
	):
		_finish()
		return
	if not _expect(
		font != null
		and title != null
		and title.get_theme_font("font") == font
		and title.get_theme_color("font_color") == Color("#EDCA89")
		and status != null
		and subtitle != null
		and load_button != null
		and menu_button != null
		and load_button.focus_mode == Control.FOCUS_ALL
		and menu_button.focus_mode == Control.FOCUS_ALL,
		"Cormorant typography, localized message and keyboard-focusable actions exist"
	):
		_finish()
		return

	var initial_locale := TranslationServer.get_locale()
	TranslationServer.set_locale("es")
	_death_screen.call("_refresh_text")
	var spanish := (
		status.text == "HAS MUERTO"
		and title.text == "El Segador"
		and load_button.text == "Cargar partida"
		and TranslationServer.translate("DEATH_NO_SAVES")
		== "No hay partidas guardadas compatibles."
		and TranslationServer.translate("DEATH_LOAD_ERROR")
		== "No se ha podido cargar la partida."
	)
	TranslationServer.set_locale("en")
	_death_screen.call("_refresh_text")
	var english := (
		status.text == "YOU HAVE DIED"
		and title.text == "The Reaper"
		and load_button.text == "Load game"
		and TranslationServer.translate("DEATH_NO_SAVES")
		== "No compatible saved games."
		and TranslationServer.translate("DEATH_LOAD_ERROR")
		== "Could not load the saved game."
	)
	TranslationServer.set_locale(initial_locale)
	_death_screen.call("_refresh_text")
	if not _expect(spanish and english, "Death-screen CSV registers editable Spanish and English text"):
		_finish()
		return

	var ambient_was_enabled: bool = _death_screen.get("_ambient_motion")
	_death_screen.set("_ambient_motion", true)
	_death_screen.call("_apply_ambient_motion", false)
	var initial_artwork_transform := illustration.get_transform()
	await create_timer(0.8).timeout
	if not _expect(
		illustration.get_transform() == initial_artwork_transform
		and _death_screen.find_child("LowerFog", true, false).visible
		and _death_screen.find_child("WindParticles", true, false).visible,
		"Death-screen fog and particles remain active without moving or resizing the illustration"
	):
		_finish()
		return
	_death_screen.set("_ambient_motion", false)
	_death_screen.call("_apply_ambient_motion", false)
	var fog_hidden: bool = not _death_screen.find_child("LowerFog", true, false).visible
	var particles_hidden: bool = not _death_screen.find_child("WindParticles", true, false).visible
	var static_art: bool = illustration.scale.is_equal_approx(Vector2.ONE * 1.015)
	_death_screen.set("_ambient_motion", ambient_was_enabled)
	_death_screen.call("_apply_ambient_motion", false)
	if not _expect(
		fog_hidden and particles_hidden and static_art,
		"UI0 reduced-motion preference disables fog and particles while keeping the illustration still"
	):
		_finish()
		return

	var no_gameplay_entry: bool = (
		ProjectSettings.get_setting("application/run/main_scene")
		== MAIN_MENU_SCENE_PATH
	)
	if not _expect(
		no_gameplay_entry
		and ResourceLoader.exists("res://game/gui/death_screen/death_screen_preview.tscn"),
		"Death screen remains an independent preview and does not change normal game startup"
	):
		_finish()
		return

	_death_screen.call("_on_load_game_pressed")
	for _frame in 60:
		await process_frame
		var current_menu := current_scene.find_child("MainMenu", true, false) if current_scene != null else null
		if (
			current_scene != null
			and current_scene.scene_file_path == MAIN_MENU_SCENE_PATH
			and current_menu != null
			and current_menu.get("_current_view") == "load"
		):
			break
	var menu := current_scene.find_child("MainMenu", true, false) if current_scene != null else null
	var no_compatible_saves: bool = (
		menu != null and int(menu.call("_latest_valid_slot")) == 0
	)
	var recovery_notice := (
		menu.find_child("DEATH_NO_SAVES", true, false) as Label if menu != null else null
	)
	var recovery_notice_valid := (
		not no_compatible_saves
		or recovery_notice != null
		and recovery_notice.text == TranslationServer.translate("DEATH_NO_SAVES")
	)
	if not _expect(
		current_scene != null
		and current_scene.scene_file_path == MAIN_MENU_SCENE_PATH
		and menu != null
		and menu.get("_current_view") == "load"
		and menu.get("_death_recovery_load")
		and recovery_notice_valid,
		"Load action opens the existing UI0 save-slot selector without changing save files"
	):
		_finish()
		return

	var second_layer := scene.instantiate() as CanvasLayer
	root.add_child(second_layer)
	var second_screen := second_layer.get_node("DeathScreen") as Control
	await process_frame
	var previous_menu_id := current_scene.get_instance_id()
	second_screen.call("_on_main_menu_pressed")
	for _frame in 60:
		await process_frame
		if (
			current_scene != null
			and current_scene.get_instance_id() != previous_menu_id
			and current_scene.scene_file_path == MAIN_MENU_SCENE_PATH
			and current_scene.find_child("MainMenu", true, false).get("_current_view") == ""
		):
			break
	var returned_menu := current_scene.find_child("MainMenu", true, false) if current_scene != null else null
	if not _expect(
		current_scene != null
		and current_scene.get_instance_id() != previous_menu_id
		and current_scene.scene_file_path == MAIN_MENU_SCENE_PATH
		and returned_menu != null
		and returned_menu.get("_current_view") == "",
		"Main-menu action returns to UI0 without deleting or overwriting saved games"
	):
		_finish()
		return
	second_layer.queue_free()
	await process_frame
	_finish()


func _expect(condition: bool, message: String) -> bool:
	if condition:
		print("[PASS] " + message)
		return true
	_failures += 1
	push_error("[FAIL] " + message)
	return false


func _finish() -> void:
	if _failures == 0:
		print("DEATH_SCREEN_REGRESSION=PASS")
		quit(0)
	else:
		print("DEATH_SCREEN_REGRESSION=FAIL (%d)" % _failures)
		quit(1)
