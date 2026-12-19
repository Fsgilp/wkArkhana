extends RefCounted

const ELIGIBLE := [
	"phalantas", "helena", "kali", "irio", "orfeo", "alauri", "vessa",
	"aldaleon", "brisea", "portos", "dominari", "vendhimia", "firan", "orestes"
]

var questions: Array = []
var _options: Dictionary = {}


func setup(data: Dictionary, catalog: Dictionary) -> bool:
	questions = []
	_options.clear()
	var catalog_ids: Array = []
	if not catalog.get("clans") is Array:
		return _invalid("Missing clan catalogue.")
	for clan in catalog["clans"]:
		if not clan is Dictionary or not clan.get("id") is String or catalog_ids.has(clan["id"]):
			return _invalid("Invalid clan catalogue ID.")
		catalog_ids.append(clan["id"])
	var expected := ELIGIBLE.duplicate()
	expected.sort()
	catalog_ids.sort()
	if catalog_ids != expected or not data.get("eligible_clan_ids") is Array:
		return _invalid("Catalogue does not match the authorized clans.")
	var declared: Array = data["eligible_clan_ids"].duplicate()
	for id in declared:
		if not id is String:
			return _invalid("Invalid declared clan ID.")
	declared.sort()
	if declared != expected or not data.get("questions") is Array or data["questions"].size() != 14:
		return _invalid("Invalid eligible IDs or question count.")
	var primary: Dictionary = {}
	var secondary: Dictionary = {}
	for id in ELIGIBLE:
		primary[id] = 0
		secondary[id] = 0
	var ids: Dictionary = {}
	var option_ids: Dictionary = {}
	for question_index in data["questions"].size():
		var question: Variant = data["questions"][question_index]
		if not question is Dictionary or not question.get("id") is String or question["id"].is_empty() or ids.has(question["id"]):
			return _invalid("Invalid or duplicate question ID.")
		var qid: String = question["id"]
		if qid != "q%02d" % (question_index + 1):
			return _invalid("Question ID does not match the localized bank: " + qid)
		ids[qid] = true
		if not question.get("options") is Array or question["options"].size() != 4:
			return _invalid("Question must have four options: " + qid)
		var question_options: Dictionary = {}
		var seen_clans: Dictionary = {}
		for option in question["options"]:
			if not option is Dictionary or not option.get("id") is String or option["id"].is_empty() or option_ids.has(option["id"]):
				return _invalid("Invalid or duplicate option ID.")
			var oid: String = option["id"]
			if not [qid + "_1", qid + "_2", qid + "_3", qid + "_4"].has(oid):
				return _invalid("Option ID does not match the localized bank: " + oid)
			option_ids[oid] = true
			if not option.get("weights") is Dictionary or option["weights"].size() != 2:
				return _invalid("Invalid weights: " + oid)
			var weights: Dictionary = option["weights"]
			var has_one := false
			var has_two := false
			for clan_id in weights:
				if not ELIGIBLE.has(clan_id) or seen_clans.has(clan_id):
					return _invalid("Invalid or repeated clan exposure: " + str(clan_id))
				seen_clans[clan_id] = true
				var weight: Variant = weights[clan_id]
				if typeof(weight) != TYPE_INT and typeof(weight) != TYPE_FLOAT:
					return _invalid("Invalid weight: " + oid)
				if weight == 1 and not has_one:
					has_one = true
					secondary[clan_id] += 1
				elif weight == 2 and not has_two:
					has_two = true
					primary[clan_id] += 1
				else:
					return _invalid("Weights must be +2 and +1: " + oid)
			if not has_one or not has_two:
				return _invalid("Missing weights: " + oid)
			question_options[oid] = weights
		_options[qid] = question_options
	for id in ELIGIBLE:
		if primary[id] != 4 or secondary[id] != 4:
			return _invalid("Unbalanced clan exposures: " + id)
	questions = data["questions"]
	return true


func analyze(answers: Dictionary) -> Dictionary:
	if questions.size() != 14 or answers.size() != 14:
		_invalid("An affinity result requires fourteen valid answers.")
		return {}
	var scores: Dictionary = {}
	for id in ELIGIBLE:
		scores[id] = 0
	for question in questions:
		var qid: String = question["id"]
		if not answers.has(qid) or not _options[qid].has(answers[qid]):
			_invalid("Missing or invalid answer for: " + qid)
			return {}
		var weights: Dictionary = _options[qid][answers[qid]]
		for id in weights:
			scores[id] += int(weights[id])
	var ranked: Array = ELIGIBLE.duplicate()
	ranked.sort_custom(func(a: String, b: String) -> bool:
		return scores[a] > scores[b] if scores[a] != scores[b] else a < b
	)
	var cutoff: int = scores[ranked[2]]
	var highest: int = scores[ranked[0]]
	var recommendations: Array = []
	var leaders: Array = []
	for id in ranked:
		if scores[id] >= cutoff:
			recommendations.append(id)
		if scores[id] == highest:
			leaders.append(id)
	return {"scores": scores, "recommendations": recommendations, "leaders": leaders}


func _invalid(message: String) -> bool:
	push_error("Clan questionnaire: " + message)
	return false
