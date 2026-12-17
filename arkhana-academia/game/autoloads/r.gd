@tool
extends "res://addons/popochiu/engine/interfaces/i_room.gd"

# classes ----
const PRDormitorio := preload("res://game/rooms/dormitorio/room_dormitorio.gd")
const PRHerbolaria := preload("res://game/rooms/herbolaria/room_herbolaria.gd")
# ---- classes

# nodes ----
var Dormitorio: PRDormitorio : get = get_Dormitorio
var Herbolaria: PRHerbolaria : get = get_Herbolaria
# ---- nodes

# functions ----
func get_Dormitorio() -> PRDormitorio: return get_runtime_room("Dormitorio")
func get_Herbolaria() -> PRHerbolaria: return get_runtime_room("Herbolaria")
# ---- functions

