extends Node3D
signal finished(total: int)
signal settled(total: int)
const NORMAL = [Vector3.ZERO,Vector3.DOWN,Vector3.RIGHT,Vector3.BACK,Vector3.FORWARD,Vector3.LEFT,Vector3.UP]
var cubes := []
var sources := []
var destinations := []
var tracks := []
var step := 0
var duration := 0.0
var speed := 1.0
var total := 0
var active := false
var hit := false
var settled_emitted := false
var player := AudioStreamPlayer.new()

static func pose(value: int) -> Basis:
 # Compose the inverse of the local face frame with a horizontal frame.
 var n: Vector3 = NORMAL[value]
 var u := Vector3.RIGHT if value in [1,6] else Vector3.UP.cross(n)
 if value in [3,4]: u = -u
 if value == 5: u = Vector3.UP
 if value == 2: u = Vector3.UP
 return Basis(Vector3.RIGHT,Vector3.FORWARD,Vector3.UP)*Basis(u,n.cross(u),n).transposed()

func _ready():
 add_child(player)
 player.bus = &"SFX"
 var sound := AudioStreamWAV.new()
 sound.mix_rate=22050
 sound.format=AudioStreamWAV.FORMAT_16_BITS
 var data:=PackedByteArray()
 data.resize(4400)
 for j in 2200:
  var t:=j/22050.0
  data.encode_s16(j*2,int(12000*exp(-62*t)*(sin(t*4300)+0.4*sin(t*7601)+0.25*sin(t*19319))))
 sound.data=data
 player.stream=sound
 player.volume_db=-9
 var patch := _rounded_patch()
 for i in 2:
  var cube := Node3D.new()
  add_child(cube)
  cubes.append(cube)
  cube.position = _anchor(i,0)
  for face in range(1,7):
   var side := MeshInstance3D.new()
   side.mesh = patch
   var mat := StandardMaterial3D.new()
   mat.albedo_texture = load(get_script().resource_path.get_base_dir()+"/f%d.svg"%face)
   mat.albedo_color = Color("#ffeacb")
   mat.metallic = 0.13
   mat.roughness = 0.39
   mat.metallic_specular = 0.24
   mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
   side.material_override = mat
   cube.add_child(side)
   side.position = NORMAL[face]*H
   side.basis = pose(face).transposed()*Basis(Vector3.RIGHT,Vector3.FORWARD,Vector3.UP)
  cube.basis = _rest(i,[1,6,3][i],0)
  var shadow := _shadow()
  add_child(shadow)
  shadows.append(shadow)
  var lamp := OmniLight3D.new()
  lamp.omni_range = 1.65
  lamp.light_energy = 0
  add_child(lamp)
  lights.append(lamp)
  _accents(i,0,0.0)

const H := 0.75
const R := 0.135
var shadows := []
var lights := []
var start_points := []
var sequence := 0
var accents_enabled := true

# Each of the six patches meets its neighbours on the same rounded edge.
# Local +Z points out, the node origin is at the centre of the printed face.
static func _rounded_patch() -> ArrayMesh:
 var st := SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 var samples := [-1.0,-0.97,-0.94,-0.91,-0.88,-0.85,-0.82,0.82,0.85,0.88,0.91,0.94,0.97,1.0]
 var width := samples.size()
 for y in width:
  for x in width:
   var p := Vector3(samples[x],samples[y],1.0)*H
   var core := p.clamp(Vector3.ONE*(R-H), Vector3.ONE*(H-R))
   var normal := (p-core).normalized()
   var uv := Vector2(p.x,-p.y)
   for axis in 2:
    var a := absf(uv[axis])
    uv[axis] = 0.5 + signf(uv[axis]) * (0.472*minf(1,a/(H-R)) + 0.028*maxf(0,(a-H+R)/R))
   st.set_uv(uv)
   st.set_normal(normal)
   st.add_vertex(core+normal*R-Vector3(0,0,H))
   if y and x:
    var k := y*width+x
    for v in [k-width-1,k-1,k,k-width-1,k,k-width]:
     st.add_index(v)
 return st.commit()

static func _shadow() -> MeshInstance3D:
 var shade := MeshInstance3D.new()
 var plane := PlaneMesh.new()
 plane.size = Vector2(3.35,3.0)
 shade.mesh = plane
 var gradient := Gradient.new()
 gradient.offsets = PackedFloat32Array([0.0,0.42,0.72,1.0])
 gradient.colors = PackedColorArray([Color(0,0,0,0.95),Color(0,0,0,0.84),Color(0,0,0,0.33),Color(0,0,0,0)])
 var soft := GradientTexture2D.new()
 soft.gradient = gradient
 soft.fill = GradientTexture2D.FILL_RADIAL
 soft.fill_from = Vector2(0.5,0.5)
 soft.fill_to = Vector2(1.0,0.5)
 soft.width = 128
 soft.height = 128
 var ink := StandardMaterial3D.new()
 ink.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
 ink.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
 ink.albedo_texture = soft
 shade.material_override = ink
 return shade

func _accents(i:int, face:int, pulse:float):
 var pos:Vector3 = cubes[i].position
 var height := maxf(0.0,pos.y-H)
 var shade:MeshInstance3D = shadows[i]
 shade.position = Vector3(pos.x-0.09-height*0.13,0.002,pos.z+0.07)
 shade.scale = Vector3.ONE*(1.0+height*0.18)
 shade.transparency = minf(0.65,height*0.5)
 var lamp:OmniLight3D = lights[i]
 lamp.position = pos+Vector3.UP*1.35
 lamp.light_color = Color("#b760ff") if face==1 else Color("#ffb840")
 lamp.light_energy = pulse*0.24 if accents_enabled and face in [1,6] else 0.0

# No draws from the gameplay RNG. Yaw never changes the top value.
func _rest(i:int, face:int, attempt:int) -> Basis:
 var yaw:float = [-21.0,14.0,-12.0][i]+8.0*sin(1.71*sequence+3.1*attempt+0.8*i)
 return Basis(Vector3.UP,deg_to_rad(yaw))*pose(face)

func _anchor(i:int, attempt:int) -> Vector3:
 var phase := sequence*2.13+i*0.92+attempt*1.8
 return Vector3((i-0.5*(maxi(tracks.size(),1)-1))*3.35+0.10*sin(phase), H, 0.12*cos(phase)+[0.04,0.50,0.16][i])

var sound_enabled := true:
 set(value):
  sound_enabled = value
  if not value:
   player.stop()
func present(digits: Array) -> bool:
 if active or digits.size() not in [1,2]:
  return false
 for digit in digits:
  if typeof(digit)!=TYPE_INT or digit<1 or digit>6:
   return false
 sequence+=1
 total=digits[0] if digits.size()==1 else digits[0]*10+digits[1]
 tracks=[]
 for digit in digits:
  tracks.append([digit])
 for i in 2:
  cubes[i].visible=i<digits.size()
  shadows[i].visible=i<digits.size()
  lights[i].light_energy=0
  cubes[i].position=_anchor(i,0)
 step=0
 active=true
 _start()
 return true

func _start():
 duration=0
 hit=false
 settled_emitted=false
 sources.clear()
 start_points.clear()
 destinations.clear()
 for i in tracks.size():
  start_points.append(cubes[i].position)
  sources.append(cubes[i].basis.get_rotation_quaternion())
  destinations.append(_rest(i,tracks[i][mini(step,tracks[i].size()-1)],step).get_rotation_quaternion())
  lights[i].light_energy=0

func _process(delta):
 if not active:
  return
 duration+=delta*speed
 var more:=false
 for i in tracks.size():
  if step>=tracks[i].size():
   continue
  more=more or step+1<tracks[i].size()
  var cube:Node3D=cubes[i]
  var t:=clampf((duration-0.035*i)/0.97,0.0,1.0)
  if not hit and t>=0.62:
   if sound_enabled and DisplayServer.get_name() != "headless": player.play()
   hit=true
  var axis:=Vector3(0.88,0.36+0.14*i,i-0.84).normalized()
  var spin:=Basis(axis,TAU*2.0*(1.0-pow(1.0-t,2.4)))
  cube.basis=spin*Basis(sources[i].slerp(destinations[i],smoothstep(0,0.80,t)))
  var jump:=0.0
  if t<0.62:
   jump=0.76*4.0*(t/0.62)*(1-t/0.62)
  elif t<0.87:
   jump=0.21*4.0*((t-0.62)/0.25)*(1-(t-0.62)/0.25)
  else:
   jump=0.05*4.0*((t-0.87)/0.13)*(1-(t-0.87)/0.13)
  var extent:float=(H-R)*(absf(cube.basis.x.y)+absf(cube.basis.y.y)+absf(cube.basis.z.y))+R
  var origin:Vector3=start_points[i]
  cube.position=origin.lerp(_anchor(i,step),smoothstep(0,1,t))
  cube.position.y=extent+maxf(0,jump)
  cube.position.z+=sin(t*PI)*0.14
  var face:int=tracks[i][step]
  if t>=1:
   cube.position=_anchor(i,step)
   cube.basis=_rest(i,face,step)
  _accents(i,face,sin(PI*clampf((duration-1.04)/0.68,0,1)))
 if duration>=1.05 and not more and not settled_emitted:
  settled_emitted=true
  settled.emit(total)
 if duration>1.8:
  if more:
   step+=1
   _start()
  else:
   skip()

func skip():
 if not active:
  return
 for i in tracks.size():
  var last:int=tracks[i].size()-1
  cubes[i].basis=_rest(i,tracks[i].back(),last)
  cubes[i].position=_anchor(i,last)
  _accents(i,0,0.0)
 active=false
 player.stop()
 finished.emit(total)
