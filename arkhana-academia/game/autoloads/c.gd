@tool
extends "res://addons/popochiu/engine/interfaces/i_character.gd"

# classes ----
const PCAren := preload("res://game/characters/aren/character_aren.gd")
const PCPeludo := preload("res://game/characters/peludo/character_peludo.gd")
# ---- classes

# nodes ----
var Aren: PCAren : get = get_Aren
var Peludo: PCPeludo : get = get_Peludo
# ---- nodes

# functions ----
func get_Aren() -> PCAren: return get_runtime_character("Aren")
func get_Peludo() -> PCPeludo: return get_runtime_character("Peludo")
# ---- functions

