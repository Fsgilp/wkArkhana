extends RefCounted
const C := preload("catalog.gd")
const XP := {"31":"social","32":"craft","41":"music","44":"art","53":"dodge","64":"hide","65":"ride","66":"language"}
var _history := {}

static func valid(d: Variant) -> bool:
	return typeof(d)==TYPE_INT and d>=1 and d<=6

static func code(pair: Array) -> int:
	if pair.size()!=2 or not valid(pair[0]) or not valid(pair[1]):
		return -1
	return pair[0]*10+pair[1]

static func resolve(pairs: Array, extra: Dictionary={}) -> Dictionary:
	if pairs.size()!=4:
		return {"error":"count"}
	var rows := []
	var ids := []
	for i in 4:
		if not pairs[i] is Array or code(pairs[i])<0:
			return {"error":"dice"}
		var k := str(code(pairs[i]))
		var id := ("V" if i<2 else "D")+k
		ids.append(id)
		var item: Dictionary = (C.ADV if i<2 else C.DIS)[k]
		rows.append({"id":id,"pair":pairs[i].duplicate(),"name":item.name,"effect":item.effect,"status":"active","secondary":""})
	var needed := []
	var seen := []
	for row in rows:
		var id: String = row.id
		var k := id.substr(1)
		if ("D" if id[0]=="V" else "V")+k in ids:
			row.status = "neutralized"
		elif id in seen:
			row.status = "duplicate"
		elif "V"+k in C.EXTRA:
			if not extra.has(id):
				needed.append(id)
			elif not valid(extra[id]):
				return {"error":"secondary"}
			else:
				row.face = extra[id]
				row.secondary = C.EXTRA["V"+k][row.face-1]
		seen.append(id)
	return {"rows":rows,"needed":needed}

static func resolve_json(pairs: Array, extra: Dictionary = {}) -> Dictionary:
	var converted := []
	for pair in pairs:
		if not pair is Array or pair.size() != 2:
			return {"error": "dice"}
		var faces := []
		for value in pair:
			if (typeof(value) != TYPE_INT and typeof(value) != TYPE_FLOAT) or not is_finite(float(value)) or float(value) != floorf(float(value)) or value < 1 or value > 6:
				return {"error": "dice"}
			faces.append(int(value))
		converted.append(faces)
	var secondaries := {}
	for id in extra:
		var value: Variant = extra[id]
		if (typeof(value) != TYPE_INT and typeof(value) != TYPE_FLOAT) or not is_finite(float(value)) or float(value) != floorf(float(value)) or value < 1 or value > 6:
			return {"error": "secondary"}
		secondaries[id] = int(value)
	return resolve(converted, secondaries)

func snapshot() -> Dictionary:
	return _history.duplicate(true)

func generate(d6: Callable) -> Dictionary:
	if not _history.is_empty():
		return snapshot()
	if not d6.is_valid():
		return {"error":"source"}
	var pairs := []
	for i in 4:
		var pair := [d6.call(),d6.call()]
		if code(pair)<0:
			return {"error":"dice"}
		pairs.append(pair)
	var data := resolve(pairs)
	var extra := {}
	for id in data.needed:
		extra[id]=d6.call()
	data=resolve(pairs,extra)
	if data.has("error"):
		return data
	_history=data
	return snapshot()

static func add_delta(target: Dictionary, key: String, delta: int) -> void:
	target[key]=target.get(key,0)+delta

static func project(original: Dictionary, history: Dictionary) -> Dictionary:
	if not history.has("rows") or not history.needed.is_empty():
		return {}
	var stats := original.duplicate(true)
	var changes := {}
	var result := {"stats":stats,"tr":{},"reserve_bonus":0,"initiative":0,"xp":{},"active_ids":[],"conditional":[],"manual":[]}
	for row in history.rows:
		if row.status!="active":
			continue
		var id: String=row.id
		var k := id.substr(1)
		var signum := 1 if id[0]=="V" else -1
		result.active_ids.append(id)
		var mods: Dictionary = C.BASE.get("V"+k,{})
		for key in mods:
			add_delta(changes,key,signum*mods[key])
		if XP.has(k):
			result.xp[XP[k]]=signum
		elif k in ["35","36","42","43"]:
			var key: String={"35":"dolor","36":"dolor","42":"estabilidad","43":"arkhana"}[k]
			add_delta(result.tr,key,signum*10)
			if k=="36":
				add_delta(result.tr,"venenos" if row.face<=3 else "enfermedades",signum*10)
		elif k=="63":
			result.reserve_bonus=signum*20
		elif k=="33":
			result.initiative=signum*2
		elif k in ["11","14","61"]:
			result.conditional.append({"id":id,"target":row.secondary if k!="14" else "friendly_social","levels":-signum*(2 if k=="61" else 1)})
		elif mods.is_empty():
			result.manual.append(id)
	for key in changes:
		if not stats.has(key) or not stats[key] is Dictionary or typeof(stats[key].get("base"))!=TYPE_INT:
			return {}
		stats[key].trait_delta=changes[key]
		var base: int = stats[key].base
		if typeof(stats[key].get("roll")) == TYPE_INT and typeof(stats[key].get("clan_delta")) == TYPE_INT:
			base = stats[key].roll + stats[key].clan_delta
		stats[key].base=maxi(1,base+changes[key])
		stats[key].initial_final=2*stats[key].base
	return result

static func cost(normal: int, category: String, projected: Dictionary) -> int:
	match projected.get("xp",{}).get(category,0):
		1: return maxi(1,floori(normal*0.5))
		-1: return normal*2
	return normal
