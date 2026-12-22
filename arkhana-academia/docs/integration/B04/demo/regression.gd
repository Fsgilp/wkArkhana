extends SceneTree
const T := preload("traits.gd")
const UI := preload("preview.gd")
var errors := 0
var stream := [1,1,1,1,3,6,3,6,5,2]
var count := 0
func face() -> int:
	count+=1
	return stream.pop_front()
func check(ok: bool, label: String) -> void:
	if not ok:
		errors+=1
		push_error(label)
func _initialize() -> void:
	run.call_deferred()
func run() -> void:
	var stats := {}
	for k in ["FUE","AGI","ITC","INT","CON","PRE"]:
		stats[k]={"base":9,"initial_final":18}
	var keys := []
	for a in range(1,7):
		for b in range(1,7):
			var k := T.code([a,b])
			check(k==a*10+b and str(k) in T.C.ADV and str(k) in T.C.DIS,"code")
			keys.append([a,b])
	check(T.C.ADV.size()==36 and T.C.DIS.size()==36,"catalog")
	for a in keys:
		for b in keys:
			var h := T.resolve([a,a,b,b])
			var extras := {}
			for id in h.needed:
				extras[id]=1
			h=T.resolve([a,a,b,b],extras)
			var p := T.project(stats,h)
			check(p.active_ids.size()==(0 if a==b else 2),"duplicates")
			if a==b:
				check(h.needed.is_empty() and extras.is_empty() and p.stats==stats,"cross")
	for bad in [[],[5],[2,3,4],[1,0],[7,1],[true,1],[1.0,2]]:
		check(T.code(bad)==-1,"invalid")
	var q := T.resolve([[5,2],[6,3],[2,1],[5,2]])
	var outcome := T.project(stats,q)
	check(outcome.stats.FUE.base==1 and outcome.reserve_bonus==20 and stats.FUE.base==9,"Quílez")
	var z := T.project(stats,T.resolve([[2,5],[4,1],[4,2],[5,5]]))
	check(z.stats.INT.initial_final==38 and z.tr.estabilidad==-10 and "D55" in z.manual and T.cost(5,"music",z)==2,"Dezlagar")
	var minus := T.project(stats,T.resolve([[3,3],[3,3],[6,3],[4,1]]))
	check(minus.reserve_bonus==-20 and minus.initiative==2 and T.cost(3,"music",minus)==6,"D63")
	var m := T.new()
	var generated := m.generate(face)
	check(count==10 and generated.rows[0].secondary=="Olfato" and generated.rows[3].status=="duplicate","once")
	generated.rows.clear()
	check(m.generate(face).rows.size()==4 and count==10,"snapshot")
	var cross := T.resolve([[1,1],[1,1],[1,1],[2,5]])
	check(cross.needed.is_empty() and T.project(stats,cross).active_ids==["D25"],"triple")
	for d in range(1,7):
		for pair in [[1,1],[3,6],[6,1]]:
			for side in ["V","D"]:
				var pairs := [[3,3],[4,6],[2,1],[5,6]]
				var i := 0 if side=="V" else 2
				pairs[i]=pair
				var extra := {}
				extra[side+str(T.code(pair))]=d
				var h := T.resolve(pairs,extra)
				check(h.rows[i].face==d and h.rows[i].secondary!="","extra")
				if pair==[3,6]:
					var tr_mod: Dictionary = T.project(stats,h).tr
					check(tr_mod.dolor==(10 if side=="V" else -10) and tr_mod["venenos" if d<=3 else "enfermedades"]==tr_mod.dolor,"resistance")
	var panel := UI.new()
	root.add_child(panel)
	await process_frame
	panel.show_history(m.snapshot())
	for i in 6:
		check(panel.tray.active,"animation")
		panel.tray._process(2.0)
	check(not panel.tray.active and panel.data==m.snapshot(),"finish")
	panel.inspect_row(3)
	check(panel.tray.total==36 and panel.detail.text.contains("primera"),"inspect")
	panel.queue_free()
	await process_frame
	panel=UI.new()
	root.add_child(panel)
	panel.begin()
	var first: Dictionary=panel.data.duplicate(true)
	panel.finish()
	panel.begin()
	check(not panel.tray.active and panel.data==first and panel.data.rows.size()==4,"skip")
	panel.queue_free()
	await process_frame
	print("B04 72 entries / 1296 crossings / 36 secondary cases / errors=",errors)
	quit(1 if errors else 0)
