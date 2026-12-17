@tool
extends "res://addons/popochiu/engine/interfaces/i_inventory.gd"

# classes ----
const PIILlaveHerbolaria := preload("res://game/inventory_items/llave_herbolaria/inventory_item_llave_herbolaria.gd")
# ---- classes

# nodes ----
var LlaveHerbolaria: PIILlaveHerbolaria : get = get_LlaveHerbolaria
# ---- nodes

# functions ----
func get_LlaveHerbolaria() -> PIILlaveHerbolaria: return get_item_instance("LlaveHerbolaria")
# ---- functions

