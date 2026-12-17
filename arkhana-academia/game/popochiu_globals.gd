extends Node

var rune_progress: Array = []
var rune_clue_seen := false
var runes_solved := false
var door_unlocked := false
var herbology_complete := false


func on_save() -> Dictionary:
	return {"daily_schedule": DailySchedule.to_save_data()}


func on_load(data: Dictionary) -> void:
	var schedule_data: Variant = data.get("daily_schedule", {})
	if not schedule_data is Dictionary:
		push_error("Saved campaign data contains an invalid daily schedule.")
		return
	DailySchedule.restore_save_data(schedule_data)