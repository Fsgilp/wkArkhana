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
 return Basis(Vector3.RIGHT,Vector3.FORWARD,Vector3.UP)*Basis(u,n.cross(u),n).transposed()

func _ready():
 add_child(player)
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
 for i in 3:
  var cube:=Node3D.new()
  add_child(cube)
  cubes.append(cube)
  cube.position=Vector3((i-1)*2.12,0.7,0)
  for face in range(1,7):
   var side:=MeshInstance3D.new()
   var panel:=QuadMesh.new()
   panel.size=Vector2(1.4,1.4)
   side.mesh=panel
   var mat:=StandardMaterial3D.new()
   mat.albedo_texture=load(get_script().resource_path.get_base_dir()+"/f%d.svg"%face)
   mat.metallic=0.16
   mat.roughness=0.44
   side.material_override=mat
   cube.add_child(side)
   side.position=NORMAL[face]*0.7
   side.basis=pose(face).transposed()*Basis(Vector3.RIGHT,Vector3.FORWARD,Vector3.UP)
  cube.basis=pose([1,6,3][i])

static func valid_roll(roll: Dictionary) -> bool:
 if not roll.get("dice") is Array or roll.dice.size()!=3:
  return false
 var sum:=0
 for line in roll.dice:
  if not line is Array or line.is_empty():
   return false
  for k in line.size():
   if typeof(line[k])!=TYPE_INT or line[k]<1 or line[k]>6 or (k<line.size()-1 and line[k]!=1):
    return false
  if line.size()>1 and line.back()==1:
   return false
  sum+=line.back()
 return typeof(roll.get("sum"))==TYPE_INT and roll.get("sum")==sum

func play_roll(roll: Dictionary) -> bool:
 if active or not valid_roll(roll):
  return false
 total=roll.sum
 tracks=roll.dice.duplicate(true)
 step=0
 active=true
 _start()
 return true

func _start():
 duration=0
 hit=false
 settled_emitted=false
 sources.clear()
 destinations.clear()
 for i in 3:
  sources.append(cubes[i].basis.get_rotation_quaternion())
  destinations.append(pose(tracks[i][mini(step,tracks[i].size()-1)]).get_rotation_quaternion())

func _process(delta):
 if not active:
  return
 duration+=delta*speed
 var t:=minf(duration/1.05,1)
 if not hit and t>=0.62:
  if DisplayServer.get_name() != "headless": player.play()
  hit=true
 var more:=false
 for i in 3:
  if step>=tracks[i].size():
   continue
  more=more or step+1<tracks[i].size()
  var cube:Node3D=cubes[i]
  var spin:=Basis(Vector3(1,0.4,i-0.8).normalized(),TAU*2*(1-pow(1-t,2)))
  cube.basis=spin*Basis(sources[i].slerp(destinations[i],smoothstep(0,0.65,t)))
  var h:=1.35+0.12*i
  var contact:=0.62
  if t>=contact:
   h=0.29
   if t>=0.87:
    contact=0.87
    h=0.065
  else:
   contact=0
  var p:float=(t-contact)/[0.62,0.25,0.13][0 if contact==0 else (1 if contact<0.8 else 2)]
  var extent:=0.7*(absf(cube.basis.x.y)+absf(cube.basis.y.y)+absf(cube.basis.z.y))
  cube.position.y=extent+maxf(0,4*h*p*(1-p))
  cube.position.z=sin(t*PI)*0.34*(i-1)
 if t>=1.0 and not more and not settled_emitted:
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
 for i in 3:
  cubes[i].basis=pose(tracks[i].back())
  cubes[i].position=Vector3((i-1)*2.12,0.7,0)
 active=false
 player.stop()
 finished.emit(total)
