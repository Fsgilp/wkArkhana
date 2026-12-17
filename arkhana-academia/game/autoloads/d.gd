@tool
extends "res://addons/popochiu/engine/interfaces/i_dialog.gd"

# classes ----
const PDPeludo := preload("res://game/dialogs/peludo/dialog_peludo.gd")
# ---- classes

# nodes ----
var Peludo: PDPeludo : get = get_Peludo
# ---- nodes

# functions ----
func get_Peludo() -> PDPeludo: return get_instance("Peludo")
# ---- functions

