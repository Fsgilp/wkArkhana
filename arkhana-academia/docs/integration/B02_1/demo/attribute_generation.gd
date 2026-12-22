extends RefCounted

const STATS = ["FUE","AGI","CON","INT","ITC","PRE"]
const MODS = {
 "aldaleon":{"FUE":10,"ITC":-5}, "brisea":{"AGI":10,"PRE":-5},
 "portos":{"CON":10,"AGI":-5}, "dominari":{"INT":10,"FUE":-5},
 "vendhimia":{}, "firan":{}, "orestes":{}, "kali":{},
 "phalantas":{"ITC":-5}, "helena":{"PRE":-5}, "irio":{"FUE":-5},
 "orfeo":{"INT":-5}, "alauri":{"AGI":-5}, "vessa":{"CON":-5}
}

# Record all attempts per die. d6 must return a uniform integer from 1 to 6.
static func generate(d6: Callable, three: bool, repeat_ones: bool) -> Array:
 if not d6.is_valid():
  return []
 var groups := []
 for g in range(3 if three else 1):
  var row := []
  for i in 6:
   var dice := []
   var total := 0
   for j in 3:
    var history := []
    while true:
     var face = d6.call()
     if typeof(face) != TYPE_INT or face < 1 or face > 6:
      return []
     history.append(face)
     if not repeat_ones or face != 1:
      total += face
      break
     if history.size() >= 128: # Broken input, never replace with a fabricated roll.
      return []
    dice.append(history)
   row.append({"dice":dice, "sum":total})
  groups.append(row)
 return groups

# groups come from generate. order indexes one row, preserving duplicate scores.
static func calculate(groups: Array, selected: int, order: Array, clan: String) -> Dictionary:
 var key := clan.strip_edges().to_lower()
 if not MODS.has(key) or groups.size() not in [1,3] or selected < 0 or selected >= groups.size():
  return {}
 var row = groups[selected]
 if not row is Array or row.size() != 6 or order.size() != 6:
  return {}
 var used := []
 var result := {}
 for i in 6:
  var slot = order[i]
  if typeof(slot) != TYPE_INT or slot < 0 or slot > 5 or slot in used:
   return {}
  if groups.size() == 1 and slot != i:
   return {}
  used.append(slot)
  if not row[slot] is Dictionary:
   return {}
  var raw = row[slot].get("sum")
  if typeof(raw) != TYPE_INT or raw < 3 or raw > 18:
   return {}
  var stat: String = STATS[i]
  var delta: int = MODS[key].get(stat,0)
  var base := maxi(1,raw + delta)
  result[stat] = {"roll":raw,"clan_delta":delta,"base":base,"initial_final":base*2}
 return result
