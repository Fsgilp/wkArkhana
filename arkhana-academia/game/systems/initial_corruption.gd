extends RefCounted

var _record: Dictionary = {}

static func evaluate(values: Array) -> Dictionary:
	if values.size() != 3:
		return {}
	var total := 0
	for face in values:
		if typeof(face) != TYPE_INT or face < 1 or face > 20:
			return {}
		total += face
	return {"values": values.duplicate(), "sum": total}

func snapshot() -> Dictionary:
	return _record.duplicate(true)

func generate(source: Callable) -> Dictionary:
	if _record.is_empty() and source.is_valid():
		var faces: Array = []
		for i in 3:
			faces.append(source.call())
		_record = evaluate(faces)
	return snapshot()
