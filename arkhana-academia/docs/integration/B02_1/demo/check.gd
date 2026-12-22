extends SceneTree
const Tray=preload("dice/ceremonial.gd")
var signals_seen:=0
var result:=0
func _initialize():
 run.call_deferred()
func run():
 var tray=Tray.new()
 root.add_child(tray)
 tray.finished.connect(func(v):signals_seen+=1;result=v)
 var fail:=0
 for n in range(1,7):
  if not tray.play_roll({"dice":[[n],[n],[n]],"sum":n*3}):fail+=1
  tray.skip()
  tray.skip()
  if signals_seen!=n or result!=n*3:fail+=1
  for cube in tray.cubes:
   var top=cube.get_child(n-1)
   if top.global_basis.z.dot(Vector3.UP)<0.999:fail+=1
   if cube.get_child(6-n).global_basis.z.dot(Vector3.DOWN)<0.999:fail+=1
   if top.material_override.albedo_texture==null:fail+=1
 if tray.play_roll({"dice":[[1],[2],[3]],"sum":42}):fail+=1
 tray.play_roll({"dice":[[1,1,5],[6],[3]],"sum":14})
 var keep=tray.cubes[1].transform
 for i in 300:
  tray._process(0.016)
  if tray.step>0 and not tray.cubes[1].transform.is_equal_approx(keep):fail+=1
 if signals_seen!=7 or result!=14 or tray.active:fail+=1
 print("D6 failures=",fail," signals=",signals_seen)
 tray.free()
 await process_frame
 await process_frame
 quit(1 if fail else 0)
