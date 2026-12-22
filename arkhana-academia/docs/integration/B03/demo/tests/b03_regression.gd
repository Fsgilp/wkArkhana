extends SceneTree
const R := preload("res://game/systems/initial_corruption.gd")
const UI := preload("res://game/gui/character_creation/initial_corruption_panel.gd")
var calls := 0
var errors := 0

func check(ok: bool, code: String) -> void:
	if not ok:
		errors += 1
		push_error(code)

func face() -> int:
	calls += 1
	return [17,7,5][(calls-1)%3]

func make_button(id: String, _key: String) -> Button:
	var btn := Button.new()
	btn.name = id
	return btn

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	for a in range(1,21):
		for b in range(1,21):
			for c in range(1,21):
				check(R.evaluate([a,b,c]).get("sum") == a+b+c,"SUM")
	for bad in [[],[1,2],[1,1,1,1],[0,2,3],[21,1,2],[1.0,2,3],[true,2,3],["1",2,3]]:
		check(R.evaluate(bad).is_empty(),"INVALID")
	check(R.evaluate([16,5,12]).sum == 33,"PORTOS")
	var model := R.new()
	check(model.generate(func(): return 0).is_empty(),"EMPTY")
	var data := model.generate(face)
	data["values"][0] = 2
	check(model.generate(face) == {"values":[17,7,5],"sum":29} and calls == 3,"ONCE")
	for lang in ["es","en"]:
		TranslationServer.add_translation(load("res://b03."+lang+".translation"))
	TranslationServer.set_locale("es")
	var panel := UI.new()
	root.add_child(panel)
	panel.setup(ThemeDB.fallback_font,make_button)
	await process_frame
	check(panel.title.text == "Puntos de Corrupción","ES")
	panel.start()
	var first := panel.record.snapshot()
	check(panel.tray.active and panel.roll.disabled and panel.tray.total == first.sum,"PLAY")
	panel.start()
	panel.toggle_speed()
	panel.tray.skip()
	panel.hide()
	TranslationServer.set_locale("en")
	panel.show()
	panel.refresh()
	panel.start()
	check(panel.record.snapshot()==first and not panel.tray.active and panel.result.text.ends_with(str(first.sum)+" CP"),"REOPEN")
	panel.queue_free()
	await process_frame
	panel = UI.new()
	root.add_child(panel)
	panel.setup(ThemeDB.fallback_font,make_button)
	panel.start()
	panel.tray._process(1.4)
	check(panel.revealed and panel.tray.active,"SETTLED")
	panel.tray._process(1.3)
	check(not panel.tray.active and panel.roll.disabled,"FINISH")
	panel.queue_free()
	await process_frame
	print("B03 8000 combinations, failures=",errors)
	quit(1 if errors else 0)
