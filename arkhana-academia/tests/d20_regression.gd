extends SceneTree
const Dice=preload("res://game/gui/ceremonial_dice/d20/d20.gd")
const Stage=preload("res://game/gui/ceremonial_dice/stage_hd.gd")
var failures:=0
var finished_count:=0
var settled_count:=0
var last:=0
var max_y:=0.0
var max_x:=0.0
var min_sep:=100.0

func _initialize():
	run.call_deferred()

func check(ok:bool,what:String):
	if not ok:
		if failures<8:push_error(what)
		failures+=1

func top(die:Node3D,v:int):
	check(die.get_child(v-1).global_basis.z.y>0.99999,"top %d"%v)
	check(die.get_child(20-v).global_basis.z.y< -0.99999,"bottom %d"%v)

func run():
	var world:=Node3D.new()
	root.add_child(world)
	Stage.build(world)
	Dice.frame_camera(world)
	var camera:=world.get_child(1) as Camera3D
	var tray:=Dice.new()
	world.add_child(tray)
	tray._players[0].stream=tray._sounds[1]
	tray._players[0].play()
	check(tray._players[0].playing,"audio starts")
	tray.audio_enabled=false
	check(not tray._players[0].playing,"disabling audio stops an active sound")
	tray.finished.connect(func(v):finished_count+=1;last=v)
	tray.settled.connect(func(_v):settled_count+=1)
	check(tray.faces.size()==20 and tray.vertices.size()==12,"topology")
	for i in 20:
		var frame:Basis=tray.faces[i]
		var side:=tray.cubes[0].get_child(i) as MeshInstance3D
		var path:String=side.material_override.albedo_texture.resource_path
		check(path.ends_with("d%02d.svg"%(i+1)),"texture id")
		var points:=0
		for v in tray.vertices:
			if absf(frame.z.dot(v)-Dice.HEIGHT)<0.0001:points+=1
		check(points==3 and absf(frame.determinant()-1)<0.0001,"triangle")
		for j in i:check(frame.z.dot(tray.faces[j].z)<0.999,"duplicated face")
	for bad in [{},{"values":[],"sum":0},{"values":[-1],"sum":-1},{"values":[1,2,3,4],"sum":10},{"values":[21],"sum":21},{"values":[1.0],"sum":1},{"values":[1],"sum":2},{"values":[0],"sum":0},{"values":[2],"sum":2.0}]:
		check(not tray.play_roll(bad),"invalid input")
	var cases:=0
	for a in range(1,21):
		for b in range(1,21):
			for c in range(1,21):
				var r:={"values":[a,b,c],"sum":a+b+c}
				check(tray.play_roll(r),"accepted")
				check(not tray.play_roll(r),"busy")
				tray.skip()
				tray.skip()
				cases+=1
				check(last==a+b+c and finished_count==cases and settled_count==0,"skip once")
				top(tray.cubes[0],a)
				top(tray.cubes[1],b)
				top(tray.cubes[2],c)
	var animated:=0
	for n in [1,2,3]:
		for a in range(1,21):
			var vals:=[a,21-a,1+(a+6)%20].slice(0,n)
			var expected:int=vals.reduce(func(x,y):return x+y,0)
			tray.speed=1 if a%2 else 2
			check(tray.play_roll({"values":vals,"sum":expected}),"begin")
			var copy:=vals.duplicate()
			vals[0]=99
			for tick in 152:
				tray._process(1.0/60)
				for i in 3:
					check(tray.cubes[i].visible==(i<n),"die visibility")
					if i>=n:continue
					var cube:=tray.cubes[i]
					if i>0:min_sep=minf(min_sep,cube.position.distance_to(tray.cubes[i-1].position))
					for p in tray.vertices:
						var v:=camera.to_local(cube.to_global(p))
						var half:float=-v.z*tan(deg_to_rad(camera.fov*0.5))
						max_y=maxf(max_y,absf(v.y)/half)
						max_x=maxf(max_x,absf(v.x)/(half*2.7))
				if not tray.active:break
			animated+=1
			for i in n:top(tray.cubes[i],copy[i])
			check(not tray.active and last==expected and finished_count==cases+animated and settled_count==animated,"result")
	check(min_sep>2*Dice.RADIUS and max_y<Stage.FRAME and max_x<1,"framing")
	check(tray.play_roll({"values":[1,20,13],"sum":34}),"start interrupt")
	tray._process(0.20)
	tray.skip()
	check(last==34 and not tray.active and finished_count==cases+animated+1,"interrupt")
	tray.accents_enabled=false
	check(tray.play_roll({"values":[1,20],"sum":21}),"start without accents")
	tray._process(1.6)
	check(tray.lights[0].light_energy==0 and tray.lights[1].light_energy==0,"disabled accents stay off")
	tray.skip()
	print("D20 triples=",cases," animated=",animated," bounds=",max_x,",",max_y," gap=",min_sep," failures=",failures)
	world.free()
	quit(1 if failures else 0)
