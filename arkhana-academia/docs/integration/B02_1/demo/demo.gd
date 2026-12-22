extends Node3D
const Rules=preload("attribute_generation.gd")
const Tray=preload("dice/ceremonial.gd")
var tray=Tray.new()
var readout:=Label.new()
var rng:=RandomNumberGenerator.new()
func _ready():
 rng.randomize()
 var cam:=Camera3D.new()
 add_child(cam)
 cam.position=Vector3(0,10,5.3)
 cam.look_at(Vector3(0,0.8,0))
 cam.projection=Camera3D.PROJECTION_ORTHOGONAL
 cam.size=6.9
 var light:=DirectionalLight3D.new()
 light.rotation_degrees=Vector3(-65,-25,0)
 light.shadow_enabled=true
 light.light_energy=1.38
 add_child(light)
 var fill:=DirectionalLight3D.new()
 fill.rotation_degrees=Vector3(-25,125,0)
 fill.light_energy=0.55
 add_child(fill)
 var desk:=MeshInstance3D.new()
 desk.mesh=PlaneMesh.new()
 desk.scale=Vector3.ONE*24
 var mat:=StandardMaterial3D.new()
 mat.albedo_color=Color("14233d")
 desk.material_override=mat
 add_child(desk)
 add_child(tray)
 var ui:=CanvasLayer.new()
 add_child(ui)
 var box:=VBoxContainer.new()
 ui.add_child(box)
 box.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
 box.grow_horizontal=Control.GROW_DIRECTION_BOTH
 box.grow_vertical=Control.GROW_DIRECTION_BEGIN
 box.position.y-=28
 box.add_child(readout)
 readout.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
 readout.add_theme_color_override("font_color",Color("ffdb91"))
 readout.add_theme_font_size_override("font_size",24)
 readout.text="Ojo = 1      •      Arkhana = 6"
 var bar:=HBoxContainer.new()
 box.add_child(bar)
 for name_ in ["Lanzar 3D6","Repetir unos","Ejemplo","Omitir","Velocidad ×2"]:
  var b:=Button.new()
  bar.add_child(b)
  b.text=name_
  b.pressed.connect(_button.bind(name_))
 tray.finished.connect(func(v): readout.text="Resultado   ·   %d"%v)
func _button(s):
 if s=="Omitir":
  tray.skip()
  return
 if s.begins_with("Velocidad"):
  tray.speed=3-tray.speed
  return
 if tray.active:
  return
 var example={"dice":[[1,5],[6],[3]],"sum":14}
 if s!="Ejemplo":
  example=Rules.generate(func():return rng.randi_range(1,6),false,s=="Repetir unos")[0][0]
 readout.text="Repetición de unos" if s!="Lanzar 3D6" else "3D6"
 tray.play_roll(example)
