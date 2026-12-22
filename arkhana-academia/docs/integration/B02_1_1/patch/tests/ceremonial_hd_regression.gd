extends SceneTree

const Dice := preload("res://game/gui/ceremonial_dice/ceremonial.gd")
const Stage := preload("res://game/gui/ceremonial_dice/stage_hd.gd")
const Screen := preload("res://game/gui/character_creation/character_attributes.gd")

func _initialize():
	run.call_deferred()

func run():
	var view := SubViewport.new()
	view.size = Vector2i(1252,420)
	view.own_world_3d = true
	root.add_child(view)
	var world := Node3D.new()
	view.add_child(world)
	Stage.build(world)
	var camera := world.get_child(1) as Camera3D
	var tray := Dice.new()
	world.add_child(tray)
	tray.set_process(false)
	var failures:=0
	var max_y:=0.0
	var max_x:=0.0
	var min_gap:=10.0
	var cases:=0
	for a in range(1,7):
		for b in range(1,7):
			for c in range(1,7):
				var faces:=[a,b,c]
				var roll:={"dice":[[a],[b],[c]],"sum":a+b+c}
				var original:=roll.duplicate(true)
				if not tray.play_roll(roll): failures+=1
				for f in 65:
					tray._process(1.0/60)
					for i in 3:
						var cube:Node3D=tray.cubes[i]
						if i:
							min_gap=minf(min_gap,cube.position.distance_to(tray.cubes[i-1].position))
						for corner in 8:
							var p:=Vector3(1 if corner&1 else -1,1 if corner&2 else -1,1 if corner&4 else -1)
							var v:=camera.to_local(cube.to_global(p*Dice.H))
							var half:float=-v.z*tan(deg_to_rad(camera.fov*0.5))
							max_y=maxf(max_y,absf(v.y)/half)
							max_x=maxf(max_x,absf(v.x)/(half*2.7))
				var end:=[]
				for i in 3:
					var cube:Node3D=tray.cubes[i]
					end.append(cube.transform)
					if cube.get_child(faces[i]-1).global_basis.z.y<0.999: failures+=1
					if faces[i] in [2,3,4,5] and cube.get_child(0).global_basis.z.z>0.56: failures+=1
				tray.skip()
				for i in 3:
					if not end[i].is_equal_approx(tray.cubes[i].transform): failures+=1
				if roll!=original or tray.total!=a+b+c: failures+=1
				cases+=1
	if max_y>=0.94 or max_x>=1.0 or min_gap<2.0*(sqrt(3)*(Dice.H-Dice.R)+Dice.R): failures+=1
	print("HD cases=",cases," bounds=",max_x,",",max_y," gap=",min_gap," failures=",failures)
	view.free()
	quit(1 if failures else 0)
