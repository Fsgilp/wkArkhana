extends Node

signal state_changed
signal visit_started(visit_id: int, destination: String)

const SCHEMA_VERSION := 1
const MAX_DAILY_VISITS := 3
const PERIODS: Array[String] = ["Mañana", "Mediodía", "Tarde", "Noche"]
const LOCATIONS: Array[String] = ["Dormitorio", "Herbolaria"]

var day_index := 1
var period_index := 0
var visits_used := 0
var active_visit: Dictionary = {}
var pending_visit: Dictionary = {}
var visit_history: Array = []
var next_visit_id := 1
var current_room := ""
var initialized := false
var restoring := false
var returning_to_dormitory_for_rest := false
var allow_early_rest := true
var last_error := ""


func _ready() -> void:
	var configured_early_rest: Variant = ProjectSettings.get_setting(
		"arkhana/daily_schedule/allow_early_rest",
		true
	)
	if typeof(configured_early_rest) != TYPE_BOOL:
		push_error("arkhana/daily_schedule/allow_early_rest must be a boolean")
		return
	allow_early_rest = configured_early_rest


func can_visit(destination: String) -> bool:
	return (
		LOCATIONS.has(destination)
		and is_location_unlocked(destination)
		and pending_visit.is_empty()
		and visits_used < MAX_DAILY_VISITS
		and period_index < MAX_DAILY_VISITS
	)


func can_enter_internal_room(destination: String, allow_locked_destination := false) -> bool:
	if not LOCATIONS.has(destination):
		return false
	if not allow_locked_destination and not is_location_unlocked(destination):
		return false
	if not active_visit.is_empty():
		return true
	return visits_used < MAX_DAILY_VISITS and period_index < MAX_DAILY_VISITS


func is_location_unlocked(destination: String) -> bool:
	if destination == "Dormitorio":
		return true
	if destination == "Herbolaria":
		return Globals.door_unlocked
	return false


func can_rest() -> bool:
	return allow_early_rest or visits_used >= MAX_DAILY_VISITS


func get_unavailable_reason(destination: String) -> String:
	if not LOCATIONS.has(destination):
		return tr("Ese destino no existe en el mapa de esta fase.")
	if not is_location_unlocked(destination):
		return tr("La Herbolaria sigue cerrada. Resuelve el mecanismo del dormitorio.")
	if visits_used >= MAX_DAILY_VISITS or period_index >= MAX_DAILY_VISITS:
		return tr("Ya has agotado las tres visitas de hoy. Descansa para continuar.")
	if not pending_visit.is_empty():
		return tr("Espera a que termine el viaje actual.")
	return ""


func get_period_label() -> String:
	return tr(PERIODS[mini(period_index, PERIODS.size() - 1)])


func get_day_label() -> String:
	return tr("Jornada %d · %s") % [day_index, get_period_label()]


func get_visits_label() -> String:
	return tr("Visitas: %d / %d") % [visits_used, MAX_DAILY_VISITS]


func travel_to_room(destination: String) -> bool:
	last_error = get_unavailable_reason(destination)
	if not last_error.is_empty():
		return false
	if not E.in_room or not is_instance_valid(R.current):
		last_error = tr("No se puede iniciar un viaje durante otra transición.")
		return false
	if not _room_is_registered(destination):
		last_error = tr("No se pudo cargar el destino «%s».") % _get_location_label(destination)
		return false

	pending_visit = {"destination": destination}
	state_changed.emit()

	if R.current.script_name == destination:
		return _commit_pending_visit(destination)

	await R.goto_room(destination)
	for _frame in 600:
		if pending_visit.is_empty() and E.in_room:
			return (
				not active_visit.is_empty()
				and active_visit.get("destination", "") == destination
			)
		await get_tree().process_frame

	if not pending_visit.is_empty():
		pending_visit.clear()
		state_changed.emit()
	last_error = tr("El viaje a «%s» no llegó a completarse.") % _get_location_label(destination)
	return false


func enter_internal_room(destination: String) -> bool:
	if not can_enter_internal_room(destination):
		last_error = get_unavailable_reason(destination)
		if last_error.is_empty():
			last_error = tr("No queda una visita disponible para llegar a ese lugar.")
		return false
	if not E.in_room or not is_instance_valid(R.current):
		last_error = tr("No se puede cambiar de sala durante otra transición.")
		return false
	if not _room_is_registered(destination):
		last_error = tr("No se pudo cargar el destino «%s».") % _get_location_label(destination)
		return false
	if active_visit.is_empty():
		return await travel_to_room(destination)
	if R.current.script_name == destination:
		return true

	last_error = ""
	await R.goto_room(destination)
	for _frame in 600:
		if (
			is_instance_valid(R.current)
			and R.current.script_name == destination
			and E.in_room
		):
			return true
		await get_tree().process_frame

	last_error = tr("El cambio de sala a «%s» no llegó a completarse.") % _get_location_label(destination)
	return false


func on_room_entered(room_name: String) -> void:
	current_room = room_name

	if restoring:
		restoring = false
		_record_room_in_active_visit(room_name)
		state_changed.emit()
		return

	if returning_to_dormitory_for_rest:
		returning_to_dormitory_for_rest = false
		_record_room_in_active_visit(room_name)
		state_changed.emit()
		return

	if not initialized:
		initialized = true
		state_changed.emit()
		return

	if not pending_visit.is_empty():
		var destination: String = pending_visit.get("destination", "")
		if destination == room_name:
			_commit_pending_visit(room_name)
		else:
			push_error(
				"Daily visit expected %s but Popochiu entered %s"
				% [destination, room_name]
			)
			pending_visit.clear()
			state_changed.emit()
		return

	if not active_visit.is_empty():
		_record_room_in_active_visit(room_name)
		state_changed.emit()
		return

	if not can_enter_internal_room(room_name):
		push_error("Popochiu entered %s without an available daily visit" % room_name)
		return

	pending_visit = {"destination": room_name}
	_commit_pending_visit(room_name)


func rest_for_next_day() -> bool:
	last_error = ""
	if not pending_visit.is_empty():
		last_error = tr("No se puede descansar durante un viaje.")
		return false
	if not can_rest():
		last_error = tr("Completa las tres visitas antes de cerrar el día.")
		return false
	if not E.in_room or not is_instance_valid(R.current):
		last_error = tr("No se puede descansar durante otra transición.")
		return false
	if R.current.script_name != "Dormitorio":
		if not _room_is_registered("Dormitorio"):
			last_error = tr("No se pudo cargar el Dormitorio para cerrar la jornada.")
			return false
		returning_to_dormitory_for_rest = true
		await R.goto_room("Dormitorio")
		for _frame in 600:
			if (
				not returning_to_dormitory_for_rest
				and is_instance_valid(R.current)
				and R.current.script_name == "Dormitorio"
				and E.in_room
			):
				break
			await get_tree().process_frame
		if returning_to_dormitory_for_rest:
			returning_to_dormitory_for_rest = false
			last_error = tr("No se pudo regresar al Dormitorio para cerrar la jornada.")
			return false

	_finish_active_visit()
	day_index += 1
	period_index = 0
	visits_used = 0
	active_visit.clear()
	pending_visit.clear()
	state_changed.emit()
	return true


func reset_campaign() -> void:
	day_index = 1
	period_index = 0
	visits_used = 0
	active_visit.clear()
	pending_visit.clear()
	visit_history.clear()
	next_visit_id = 1
	current_room = ""
	initialized = false
	restoring = false
	returning_to_dormitory_for_rest = false
	last_error = ""
	state_changed.emit()


func to_save_data() -> Dictionary:
	return {
		"schema_version": SCHEMA_VERSION,
		"day_index": day_index,
		"period_index": period_index,
		"visits_used": visits_used,
		"active_visit": active_visit.duplicate(true),
		"visit_history": visit_history.duplicate(true),
		"next_visit_id": next_visit_id,
		"current_room": current_room,
		"initialized": initialized,
	}


func restore_save_data(data: Dictionary) -> bool:
	if data.is_empty():
		day_index = 1
		period_index = 0
		visits_used = 0
		active_visit.clear()
		pending_visit.clear()
		visit_history.clear()
		next_visit_id = 1
		current_room = ""
		initialized = true
		restoring = true
		push_warning("Legacy save has no daily schedule; starting a fresh P0 day.")
		state_changed.emit()
		return true

	var schema: Variant = data.get("schema_version")
	var saved_day: Variant = data.get("day_index")
	var saved_period: Variant = data.get("period_index")
	var saved_visits: Variant = data.get("visits_used")
	var saved_active_visit: Variant = data.get("active_visit")
	var saved_history: Variant = data.get("visit_history")
	var saved_next_visit_id: Variant = data.get("next_visit_id")
	var saved_current_room: Variant = data.get("current_room")
	var saved_initialized: Variant = data.get("initialized")

	if (
		not _is_saved_integer(schema)
		or schema != SCHEMA_VERSION
		or not _is_saved_integer(saved_day)
		or saved_day < 1
		or not _is_saved_integer(saved_period)
		or saved_period < 0
		or saved_period > MAX_DAILY_VISITS
		or not _is_saved_integer(saved_visits)
		or saved_visits < 0
		or saved_visits > MAX_DAILY_VISITS
		or not saved_active_visit is Dictionary
		or not saved_history is Array
		or not _is_saved_integer(saved_next_visit_id)
		or saved_next_visit_id < 1
		or typeof(saved_current_room) != TYPE_STRING
		or typeof(saved_initialized) != TYPE_BOOL
	):
		push_error("Saved daily schedule has an invalid or unsupported schema.")
		return false

	for entry in saved_history:
		if not entry is Dictionary:
			push_error("Saved daily visit history contains an invalid entry.")
			return false
		if not _is_saved_integer(entry.get("visit_id")) or not _is_saved_integer(
			entry.get("day_index")
		):
			push_error("Saved daily visit history contains an invalid visit index.")
			return false

	var active: Dictionary = saved_active_visit
	if not active.is_empty() and (
		not _is_saved_integer(active.get("visit_id"))
		or not _is_saved_integer(active.get("day_index"))
		or not LOCATIONS.has(active.get("destination", ""))
		or not active.get("rooms_entered", []) is Array
	):
		push_error("Saved active visit is invalid.")
		return false

	if saved_current_room != "" and not LOCATIONS.has(saved_current_room):
		push_error("Saved current room is not part of the P0 map.")
		return false

	day_index = int(saved_day)
	period_index = int(saved_period)
	visits_used = int(saved_visits)
	active_visit = active.duplicate(true)
	if not active_visit.is_empty():
		active_visit["visit_id"] = int(active_visit["visit_id"])
		active_visit["day_index"] = int(active_visit["day_index"])
	pending_visit.clear()
	visit_history = saved_history.duplicate(true)
	for entry in visit_history:
		entry["visit_id"] = int(entry["visit_id"])
		entry["day_index"] = int(entry["day_index"])
	next_visit_id = int(saved_next_visit_id)
	current_room = saved_current_room
	initialized = saved_initialized
	restoring = true
	last_error = ""
	state_changed.emit()
	return true


func _commit_pending_visit(room_name: String) -> bool:
	if pending_visit.get("destination", "") != room_name:
		push_error("Cannot commit a visit for an unexpected room: " + room_name)
		return false
	if visits_used >= MAX_DAILY_VISITS or period_index >= MAX_DAILY_VISITS:
		pending_visit.clear()
		last_error = tr("Ya no queda una visita disponible.")
		state_changed.emit()
		return false

	_finish_active_visit()
	active_visit = {
		"visit_id": next_visit_id,
		"day_index": day_index,
		"destination": room_name,
		"rooms_entered": [],
	}
	next_visit_id += 1
	visits_used += 1
	pending_visit.clear()
	_record_room_in_active_visit(room_name)
	visit_started.emit(active_visit.visit_id, room_name)
	state_changed.emit()
	return true


func _finish_active_visit() -> void:
	if active_visit.is_empty():
		return

	var completed_visit: Dictionary = active_visit.duplicate(true)
	completed_visit["completed"] = true
	visit_history.append(completed_visit)
	active_visit.clear()
	period_index = mini(period_index + 1, MAX_DAILY_VISITS)


func _record_room_in_active_visit(room_name: String) -> void:
	if active_visit.is_empty():
		return

	var rooms_entered: Array = active_visit.get("rooms_entered", [])
	if not rooms_entered.has(room_name):
		rooms_entered.append(room_name)
	active_visit["rooms_entered"] = rooms_entered


func _is_saved_integer(value: Variant) -> bool:
	if typeof(value) != TYPE_INT and typeof(value) != TYPE_FLOAT:
		return false
	var number := float(value)
	return is_finite(number) and floorf(number) == number


func _room_is_registered(room_name: String) -> bool:
	var room_path: Variant = PopochiuResources.get_data_value("rooms", room_name, "")
	return typeof(room_path) == TYPE_STRING and not room_path.is_empty()


func _get_location_label(destination: String) -> String:
	if destination == "Herbolaria":
		return tr("Sala de Herbolaria")
	return tr("Dormitorio")
