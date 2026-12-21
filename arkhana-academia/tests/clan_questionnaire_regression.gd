extends SceneTree

const ENGINE := preload("res://game/gui/character_creation/clan_questionnaire_engine.gd")
const QUIZ := preload("res://game/gui/character_creation/clan_questionnaire.gd")
const SCENE_PATH := "res://game/gui/character_creation/character_creation.tscn"
const DATA := "res://assets/ui/character_creation/data/clan_questionnaire.json"
const CATALOG := "res://assets/ui/character_creation/data/clans_catalog.json"

var failures := 0


func _initialize() -> void:
	create_timer(60).timeout.connect(func() -> void: push_error("Questionnaire test timed out."); quit(1))
	call_deferred("_run")


func _check(condition: bool, message: String) -> void:
	if not condition:
		failures += 1
		push_error("[FAIL] " + message)


func _read(path: String) -> Dictionary:
	var file := FileAccess.open(path, FileAccess.READ)
	return JSON.parse_string(file.get_as_text())


func _run() -> void:
	var data := _read(DATA)
	var catalog := _read(CATALOG)
	var engine := ENGINE.new()
	_check(engine.setup(data, catalog), "Supplied bank validates against the real catalogue")
	var rng := RandomNumberGenerator.new()
	rng.seed = 314159
	var leaders: Dictionary = {}
	var first_tie := false
	var cutoff_tie := false
	var first_tie_answers: Dictionary = {}
	var cutoff_tie_answers: Dictionary = {}
	var three_answers: Dictionary = {}
	for attempt in 3000:
		var answers: Dictionary = {}
		for question in data["questions"]:
			answers[question["id"]] = question["options"][rng.randi_range(0, 3)]["id"]
		var result: Dictionary = engine.analyze(answers)
		var total := 0
		for score in result["scores"].values():
			total += score
			_check(score >= 0 and score <= 12, "Score remains within the authorized range")
		_check(total == 42, "Complete attempts distribute exactly 42 points")
		_check(result == engine.analyze(answers), "Calculation is deterministic")
		var recommendations: Array = result["recommendations"]
		var cutoff: int = result["scores"][recommendations[2]]
		for id in result["scores"]:
			_check(recommendations.has(id) == (result["scores"][id] >= cutoff), "Every cutoff tie is included")
		if result["leaders"].size() == 1:
			leaders[result["leaders"][0]] = true
		else:
			first_tie = true
			if first_tie_answers.is_empty():
				first_tie_answers = answers.duplicate()
		if recommendations.size() > 3:
			cutoff_tie = true
			if cutoff_tie_answers.is_empty():
				cutoff_tie_answers = answers.duplicate()
		elif three_answers.is_empty():
			three_answers = answers.duplicate()
	_check(leaders.size() == 14 and first_tie and cutoff_tie, "All 14 clans can lead and both tie types occur")
	for id in ENGINE.ELIGIBLE:
		var maximum_answers: Dictionary = {}
		for question in data["questions"]:
			var chosen: Dictionary = question["options"][0]
			for option in question["options"]:
				if option["weights"].has(id):
					chosen = option
			maximum_answers[question["id"]] = chosen["id"]
		_check(engine.analyze(maximum_answers)["scores"][id] == 12, "Each clan can attain twelve points")
	_check(engine.analyze({}).is_empty(), "Incomplete answers are rejected")
	var bad_answers: Dictionary = {}
	for question in data["questions"]:
		bad_answers[question["id"]] = question["options"][0]["id"]
	bad_answers["q01"] = "q02_1"
	_check(engine.analyze(bad_answers).is_empty(), "An answer from another question is rejected")
	var invalid_data := data.duplicate(true)
	invalid_data["questions"][0]["options"][0]["weights"] = {"hire": 2, "helena": 1}
	_check(not ENGINE.new().setup(invalid_data, catalog), "Excluded clan weights are rejected")

	var scene := load(SCENE_PATH) as PackedScene
	var layer := scene.instantiate()
	root.add_child(layer)
	current_scene = layer
	await process_frame
	await process_frame
	var creation := layer.get_node("CharacterCreation")
	var name_input := creation.find_child("CharacterName", true, false) as LineEdit
	name_input.text = "Ada"
	creation.call("_select_girl")
	creation.call("_select_difficulty", "hard")
	creation.call("_on_next_pressed")
	creation.call("_select_clan_method", "quiz")
	await process_frame
	var quiz := creation.find_child("ClanQuestionnaire", true, false)
	var next := creation.find_child("NextButton", true, false) as Button
	_check(quiz.visible and next.disabled and quiz.get("valid"), "Quiz opens with no selected answer")
	_check(quiz.find_child("Emblem_*", true, false) == null, "Question answers do not reveal clan emblems")
	var original_order: Dictionary = quiz.get("order").duplicate(true)
	for question in data["questions"]:
		var actual: Array = original_order[question["id"]].duplicate()
		var expected: Array = []
		for option in question["options"]:
			expected.append(option["id"])
		actual.sort()
		expected.sort()
		_check(actual == expected, "Each shuffled question contains its four options once")
	for viewport_size in [Vector2i(1280, 720), Vector2i(1920, 1080)]:
		root.size = viewport_size
		root.content_scale_size = viewport_size
		for locale in ["es", "en"]:
			root.get_node("GameLocale").set_locale(locale)
			for question_index in data["questions"].size():
				quiz.set("index", question_index)
				quiz.call("refresh")
				await process_frame
				await process_frame
				var bounds := Rect2(Vector2.ZERO, creation.get_viewport_rect().size)
				var footer := creation.find_child("CreationFooter", true, false) as Control
				_check(bounds.encloses(quiz.get_global_rect()) and not quiz.get_global_rect().intersects(footer.get_global_rect()), "Questionnaire and footer fit at both resolutions")
				for option in data["questions"][question_index]["options"]:
					var answer := quiz.find_child("Answer_" + str(option["id"]), true, false) as Button
					_check(answer != null and answer.text != "CLAN_QUIZ_" + str(option["id"]).to_upper() and answer.size.y + 0.1 >= answer.get_combined_minimum_size().y, "Localized answer wraps within its control")
	quiz.set("index", 0)
	quiz.call("refresh")
	quiz.call("focus_current")
	_check(root.gui_get_focus_owner() != null and str(root.gui_get_focus_owner().name).begins_with("Answer_"), "Keyboard focus enters the current answers")
	var qid: String = data["questions"][0]["id"]
	var oid: String = original_order[qid][0]
	quiz.call("_answer", qid, oid)
	_check(not next.disabled, "Selecting an answer enables next")
	creation.call("_on_next_pressed")
	creation.call("_on_back_pressed")
	_check(quiz.get("answers")[qid] == oid and quiz.get("index") == 0, "Previous retains the answer")
	var replacement: String = original_order[qid][1]
	quiz.call("_answer", qid, replacement)
	root.get_node("GameLocale").set_locale("en")
	await process_frame
	_check(quiz.get("order") == original_order and quiz.get("answers")[qid] == replacement, "Changing language retains shuffle and replacement")
	var recreated := QUIZ.new()
	layer.add_child(recreated)
	_check(recreated.setup(creation.get("_font"), catalog, creation.get("_questionnaire_state")), "Questionnaire control can be recreated")
	_check(recreated.order == original_order and recreated.answers[qid] == replacement, "Recreating the control preserves shuffle and answers")
	recreated.queue_free()
	creation.call("_on_questionnaire_catalog", "")
	_check(creation.get("_stage") == "selector", "Direct catalogue is available during the quiz")
	creation.call("_on_back_pressed")
	_check(quiz.get("answers")[qid] == replacement and quiz.get("order") == original_order, "Returning from direct selection retains the attempt")
	for question in data["questions"]:
		var question_id: String = question["id"]
		quiz.call("_answer", question_id, original_order[question_id][0])
		creation.call("_on_next_pressed")
	_check(quiz.get("mode") == "results", "Completing the last answer shows results")
	var result: Dictionary = quiz.get("result")
	var recommended: String = result["recommendations"][0]
	var card := quiz.find_child("Result_" + recommended, true, false) as Button
	card.pressed.emit()
	var selector := creation.find_child("DirectClanSelector", true, false)
	_check(creation.get("_stage") == "appearance" and creation.get("_confirmed_clan") == recommended and selector.get("confirmed_id") == recommended, "Choosing a recommendation opens appearance without opening the catalogue")
	_check(quiz.get("answers").size() == 14 and name_input.text == "Ada" and creation.get("_selected_sex") == "girl" and creation.get("_difficulty") == "hard", "Choosing a recommendation preserves answers and identity")
	creation.call("_on_back_pressed")
	_check(creation.get("_stage") == "quiz" and quiz.get("mode") == "results", "Returning from appearance preserves questionnaire results")
	for viewport_size in [Vector2i(1280, 720), Vector2i(1920, 1080)]:
		root.size = viewport_size
		root.content_scale_size = viewport_size
		for locale in ["es", "en"]:
			root.get_node("GameLocale").set_locale(locale)
			await process_frame
			await process_frame
			var notice := quiz.find_child("QuizSelectionNotice", true, false) as Label
			var pending := quiz.find_child("QuizAppearancePending", true, false) as Label
			_check(notice != null and pending != null and pending.text == TranslationServer.translate("appearance.resume"), "Confirmed selection and available appearance are visible and localized")
			var scroll := quiz.find_child("QuestionnaireScroll", true, false) as ScrollContainer
			_check(quiz.get_global_rect().encloses(notice.get_global_rect()) and quiz.get_global_rect().encloses(pending.get_global_rect()) and not pending.get_global_rect().intersects(scroll.get_global_rect()), "Selection status remains visible above the scrolling results")
			for id in result["recommendations"]:
				var result_card := quiz.find_child("ResultCard_" + str(id), true, false) as PanelContainer
				var heading := quiz.find_child("ResultHeading_" + str(id), true, false) as Label
				var emblem := result_card.find_child("Emblem_" + str(id), true, false) as TextureRect
				var clan_button := selector.find_child("Clan_" + str(id), true, false) as Button
				_check(result_card.size.x + 0.1 >= result_card.get_combined_minimum_size().x and heading.size.y + 0.1 >= heading.get_combined_minimum_size().y, "Result card and heading fit without truncation")
				_check(emblem != null and emblem.texture == clan_button.icon and emblem.modulate == Color.WHITE and emblem.texture_filter == CanvasItem.TEXTURE_FILTER_LINEAR, "Results reuse the same unaltered emblem as the selector")
				_check(result_card.get_global_rect().encloses(emblem.get_global_rect()) and not emblem.get_global_rect().intersects(heading.get_global_rect()), "Result emblem fits next to the heading")
				var clan: Dictionary = quiz.call("_clan", str(id))
				_check(heading.text == str(clan["name"]) + " — " + TranslationServer.translate("CLAN_" + str(id).to_upper() + "_ALIAS"), "Each heading shows the localized clan name and alias")
	var last_recommended: String = result["recommendations"][-1]
	var mouse_click := InputEventMouseButton.new()
	mouse_click.button_index = MOUSE_BUTTON_LEFT
	mouse_click.pressed = true
	(quiz.find_child("ResultCard_" + last_recommended, true, false) as PanelContainer).gui_input.emit(mouse_click)
	_check(creation.get("_confirmed_clan") == last_recommended and creation.get("_stage") == "appearance", "A different recommendation opens appearance and replaces the confirmed clan")
	creation.call("_on_back_pressed")
	var other := ""
	for id in ENGINE.ELIGIBLE:
		if not result["recommendations"].has(id):
			other = id
			break
	_check(not other.is_empty(), "A non-recommended clan is available")
	(quiz.find_child("QuizAllClans", true, false) as Button).pressed.emit()
	selector.call("inspect", other)
	_check(creation.get("_confirmed_clan") == last_recommended, "Inspecting another clan does not change the confirmed choice")
	creation.call("_on_next_pressed")
	_check(creation.get("_stage") == "appearance" and creation.get("_confirmed_clan") == other and name_input.text == "Ada" and creation.get("_selected_sex") == "girl" and creation.get("_difficulty") == "hard", "Any clan opens appearance without changing the identity draft")
	creation.call("_on_back_pressed")
	creation.call("_on_back_pressed")
	_check(quiz.get("mode") == "results" and quiz.get("answers").size() == 14, "Returning from the selector preserves results")
	_check(quiz.find_child("QuizSelectionNotice", true, false) != null, "A clan confirmed in the full catalogue remains visible in results")
	var restart := quiz.find_child("RestartQuestionnaireConfirmation", true, false) as ConfirmationDialog
	restart.canceled.emit()
	_check(quiz.get("answers").size() == 14, "Canceling restart retains answers")
	restart.confirmed.emit()
	_check(quiz.get("answers").is_empty() and quiz.get("index") == 0 and creation.get("_confirmed_clan") == other, "Confirmed restart only clears questionnaire answers")
	for fixture in [three_answers, first_tie_answers, cutoff_tie_answers]:
		var tie_result: Dictionary = engine.analyze(fixture)
		quiz.set("result", tie_result)
		quiz.set("mode", "results")
		quiz.call("refresh")
		for id in tie_result["recommendations"]:
			var tie_card := quiz.find_child("Result_" + str(id), true, false) as Button
			_check(tie_card != null, "All tied recommendations have visible cards")
			var emblem := quiz.find_child("ResultCard_" + str(id), true, false).find_child("Emblem_" + str(id), true, false) as TextureRect
			_check(emblem != null and emblem.texture != null and emblem.texture.resource_path == "res://assets/ui/character_creation/emblems/" + str(id) + ".png", "Each recommended clan has its own emblem, including ties")
			var heading := quiz.find_child("ResultHeading_" + str(id), true, false) as Label
			var reason := quiz.find_child("ResultReason_" + str(id), true, false) as Label
			_check(heading != null and reason != null and heading.get_theme_font_size("font_size") > reason.get_theme_font_size("font_size"), "Clan name and alias are visually emphasized")
			if tie_result["leaders"].has(id):
				var affinity := quiz.find_child("ResultAffinity_" + str(id), true, false) as Label
				_check(affinity.text == TranslationServer.translate("CLAN_QUIZ_TOP"), "Every highest tie receives the same label")
	layer.queue_free()
	await process_frame
	if failures == 0:
		print("CLAN_QUESTIONNAIRE_REGRESSION=PASS")
	else:
		print("CLAN_QUESTIONNAIRE_REGRESSION=FAIL (%d)" % failures)
	quit(0 if failures == 0 else 1)
