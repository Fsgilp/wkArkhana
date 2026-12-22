extends SceneTree
const Rules = preload("res://game/systems/attribute_generation.gd")
var count := 0
var failures := 0
var calls := 0
func check(ok: bool, label: String):
 count += 1
 if not ok:
  failures += 1
  push_error(label)

func sample():
 calls += 1
 return [3,1,1,6,1,4][calls-1] if calls <= 6 else 2

func _init():
 var order := [0,1,2,3,4,5]
 var triple := Rules.generate(sample,true,true)
 check(calls == 57 and triple.size()==3 and triple[0][0].sum==13,"repeated ones")
 check(triple[0][0].dice==[[3],[1,1,6],[1,4]],"trace")
 var low := Rules.generate(func(): return 1,false,false)
 var high := Rules.generate(func(): return 6,false,true)
 check(low[0][0].sum==3 and high[0][0].sum==18,"bounds")
 check(Rules.generate(func(): return 1,false,true).is_empty(),"faulty generator")
 check(Rules.generate(func(): return 7,false,false).is_empty(),"invalid die")
 check(Rules.MODS.size()==14,"catalogue")
 var expected := {
  "aldaleon":{"FUE":10,"ITC":-5}, "brisea":{"AGI":10,"PRE":-5},
  "portos":{"CON":10,"AGI":-5}, "dominari":{"INT":10,"FUE":-5},
  "vendhimia":{}, "firan":{}, "orestes":{}, "kali":{},
  "phalantas":{"ITC":-5}, "helena":{"PRE":-5}, "irio":{"FUE":-5},
  "orfeo":{"INT":-5}, "alauri":{"AGI":-5}, "vessa":{"CON":-5}
 }
 check(Rules.MODS == expected,"all fourteen clan modifiers")
 for clan in Rules.MODS:
  for source in [low,high]:
   var values := Rules.calculate(source,0,order,clan)
   check(values.size()==6,clan)
   for stat in values:
    var v = values[stat]
    check(v.base>=1 and v.initial_final==2*v.base,clan+stat)
 check(Rules.calculate(low,0,order,"Vessa").CON.base==1,"floor")
 check(Rules.calculate(high,0,order,"Aldaleon").FUE.initial_final==56,"no ceiling")
 var groups := Rules.generate(func(): return 1,true,false)
 for i in 6:
  groups[1][i].sum=[13,13,15,11,9,10][i]
 var perm := [0,1,2,4,3,5]
 var dez := Rules.calculate(groups,1,perm,"Phalantas")
 check(dez.ITC.base==6 and dez.INT.base==9 and dez.ITC.initial_final==12,"Dezlagar")
 check(dez==Rules.calculate(groups,1,perm,"Phalantas"),"idempotent")
 check(Rules.calculate(groups,1,[0,0,2,3,4,5],"Kali").is_empty(),"duplicate")
 check(Rules.calculate(low,0,perm,"Kali").is_empty(),"single order")
 check(Rules.calculate(groups,3,order,"Kali").is_empty(),"invalid group")
 for clan in ["Hire","Auguste","Chronos","Sentimiento","unknown"]:
  check(Rules.calculate(groups,0,order,clan).is_empty(),clan)
 print("B02 checks=",count," failures=",failures)
 quit(1 if failures else 0)
