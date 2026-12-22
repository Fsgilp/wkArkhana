extends Node3D
## Presentation only. The caller owns the rolls, the sum and the rules.
signal settled(total: int)
signal finished(total: int)

const RADIUS := 1.24
const EDGE := 1.051462224 * RADIUS
const HEIGHT := 0.794654472 * RADIUS
const TOP := Basis(Vector3.RIGHT, Vector3.FORWARD, Vector3.UP)
const VALUES := [20, 2, 14, 8, 6, 4, 18, 12, 10, 16]
const SETTLE := 1.28
const END := 2.45
var speed := 1.0
var accents_enabled := true
var _players: Array[AudioStreamPlayer] = []
var audio_enabled := true:
	set(value):
		audio_enabled = value
		if not value:
			for player in _players:
				player.stop()
var active := false
var total := 0
var faces: Array[Basis] = []
var vertices: Array[Vector3] = []
var cubes: Array[Node3D] = []
var shadows: Array[MeshInstance3D] = []
var lights: Array[OmniLight3D] = []
var _values: Array[int] = []
var _starts: Array[Quaternion] = []
var _stops: Array[Basis] = []
var _time := 0.0
var _turn := 0
var _settled := false
var _hits := 0
var _sounds: Array[AudioStreamWAV] = []

# Construct 20 equilateral triangles from the 12 vertices of an icosahedron.
# Preserve a repeatable numbering. Opposite faces add up to 21.
func _frames() -> void:
	var phi := (1.0+sqrt(5.0))*0.5
	for a in [-1,1]:
		for b in [-1,1]:
			for v in [Vector3(0,a,b*phi),Vector3(a,b*phi,0),Vector3(b*phi,0,a)]:
				vertices.append(v.normalized()*RADIUS)
	faces.resize(20)
	var count := 0
	for i in 12:
		for j in range(i+1,12):
			for k in range(j+1,12):
				var a := vertices[i]
				var b := vertices[j]
				var c := vertices[k]
				if maxf(a.distance_to(b),maxf(b.distance_to(c),c.distance_to(a)))>EDGE+0.001:
					continue
				var n := (a+b+c).normalized()
				if n.dot(Vector3(1,0.03,0.001))<0:
					continue
				var up := (a-(a+b+c)/3.0).normalized()
				var right := up.cross(n).normalized()
				var value:int = VALUES[count]
				faces[value-1] = Basis(right,up,n)
				faces[20-value] = Basis(right,-up,-n)
				count+=1
	assert(count==10)

# Three inset rings round the gold chamfer. The outer boundary is shared.
static func _patch() -> ArrayMesh:
	var s:=SurfaceTool.new()
	s.begin(Mesh.PRIMITIVE_TRIANGLES)
	for band in 4:
		var factor:float=[1.0,0.969,0.94,0.917][band]
		var depth:float=[-0.013,-0.0045,-0.0007,0.0][band]
		for k in 3:
			var dir:=Vector2.UP.rotated(k*TAU/3)
			var radius:=EDGE/sqrt(3.0)
			var pos:=Vector3(dir.x,-dir.y,0)*radius
			s.set_uv(Vector2(0.5,322.0/512.0)+dir*factor*0.576)
			s.set_normal((Vector3.BACK+pos.normalized()*[0.48,0.29,0.12,0.0][band]).normalized())
			s.add_vertex(pos*factor+Vector3.BACK*depth)
		if band>0:
			for k in 3:
				var a:=3*(band-1)+k
				var b:=3*(band-1)+(k+1)%3
				for idx in [a,b,b+3,a,b+3,a+3]:
					s.add_index(idx)
	for idx in [9,10,11]:
		s.add_index(idx)
	return s.commit()

func _ready() -> void:
	_frames()
	var patch:=_patch()
	for i in 3:
		var die:=Node3D.new()
		add_child(die)
		cubes.append(die)
		for index in 20:
			var side:=MeshInstance3D.new()
			side.mesh=patch
			side.basis=faces[index]
			side.position=faces[index].z*HEIGHT
			var mat:=StandardMaterial3D.new()
			mat.albedo_texture=load(get_script().resource_path.get_base_dir().path_join("d%02d.svg"%(index+1)))
			mat.albedo_color=Color("#ffefd7")
			mat.metallic=0.16
			mat.roughness=0.39
			mat.metallic_specular=0.22
			side.material_override=mat
			die.add_child(side)
		var shadow:=_make_shadow()
		add_child(shadow)
		shadows.append(shadow)
		var lamp:=OmniLight3D.new()
		add_child(lamp)
		lamps_off(lamp)
		lights.append(lamp)
		die.visible=false
		shadow.visible=false
		var p:=AudioStreamPlayer.new()
		add_child(p)
		_players.append(p)
		_sounds.append(_sound(i))
	set_process(false)

func lamps_off(lamp:OmniLight3D) -> void:
	lamp.omni_range=2.15
	lamp.light_energy=0.0

func _make_shadow() -> MeshInstance3D:
	var mesh:=MeshInstance3D.new()
	var plane:=PlaneMesh.new()
	plane.size=Vector2(3.35,3.0)
	mesh.mesh=plane
	var tex:=GradientTexture2D.new()
	tex.gradient=Gradient.new()
	tex.gradient.colors=PackedColorArray([Color(0,0,0,0.99),Color(0,0,0,0.70),Color(0,0,0,0)])
	tex.gradient.offsets=PackedFloat32Array([0.0,0.45,1.0])
	tex.fill=GradientTexture2D.FILL_RADIAL
	tex.fill_from=Vector2(0.5,0.5)
	tex.fill_to=Vector2(1,0.5)
	tex.width=128
	tex.height=128
	var mat:=StandardMaterial3D.new()
	mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_texture=tex
	mesh.material_override=mat
	return mesh

# Short impact, low eye tone and high chime. All synthesis is local.
static func _sound(kind:int) -> AudioStreamWAV:
	var sound:=AudioStreamWAV.new()
	sound.mix_rate=22050
	sound.format=AudioStreamWAV.FORMAT_16_BITS
	var data:=PackedByteArray()
	data.resize(2*(3500 if kind==0 else 21000))
	for i in range(data.size() >> 1):
		var t:=i/22050.0
		var w:=TAU*t
		var sample:=0.0
		match kind:
			0: sample=exp(-55*t)*(sin(740*w)+0.62*sin(1302*w)+0.4*sin(2390*w))
			1: sample=sin(PI*t/0.953)*exp(-3*t)*(sin((152-42*t)*w)+0.4*sin(223*w))
			2: sample=(1.0-exp(-100*t))*exp(-5*t)*(sin(880*w)+0.42*sin(1320*w)+0.3*sin(1760*w))
		data.encode_s16(i*2,int(sample*6800))
	sound.data=data
	return sound

func _play(index:int,kind:int) -> void:
	if not audio_enabled or DisplayServer.get_name()=="headless":
		return
	var p:=_players[index]
	p.stream=_sounds[kind]
	p.pitch_scale=1.0+index*0.035
	p.play()

func play_roll(roll:Dictionary) -> bool:
	if active or not is_node_ready() or not roll.get("values") is Array:
		return false
	var input:Array=roll["values"]
	if input.size()<1 or input.size()>3 or typeof(roll.get("sum"))!=TYPE_INT:
		return false
	var check:=0
	for v in input:
		if typeof(v)!=TYPE_INT or v<1 or v>20:
			return false
		check+=v
	if check!=roll.sum:
		return false
	_values.assign(input)
	total=check
	_turn+=1
	_starts.clear()
	_stops.clear()
	_hits=0
	_time=0
	_settled=false
	active=true
	for i in 3:
		var used:=i<input.size()
		cubes[i].visible=used
		shadows[i].visible=used
		lights[i].light_energy=0
		if used:
			_starts.append(cubes[i].basis.get_rotation_quaternion())
			var yaw:=deg_to_rad(10.0*sin(1.7*_turn+2.2*i))
			_stops.append(Basis(Vector3.UP,yaw)*TOP*faces[_values[i]-1].transposed())
			_update(i,0)
	set_process(true)
	return true

func _update(i:int,t:float) -> void:
	var body:=cubes[i]
	var axis:=Vector3(1,0.6+i*0.2,0.72-i*0.61).normalized()
	var spin:=Basis(axis,TAU*2.0*(1.0-pow(1.0-t,2.1)))
	body.basis=spin*Basis(_starts[i].slerp(_stops[i].get_rotation_quaternion(),smoothstep(0,0.91,t))) if t<1 else _stops[i]
	var base:=0.0
	for v in vertices:
		base=maxf(base,-(body.basis*v).y)
	var jump:=0.0
	for arc in [Vector3(0,0.59,0.58),Vector3(0.59,0.86,0.18),Vector3(0.86,1,0.048)]:
		var u:=clampf((t-arc.x)/(arc.y-arc.x),0,1)
		jump+=arc.z*4*u*(1-u)
	var x:=(i-0.5*(_values.size()-1))*2.91
	var z:=0.21+0.14*cos(3.14*i+_turn)+0.38*(1-t)
	body.position=Vector3(x+0.10*sin(t*PI+i*2.0),base+jump,z)
	shadows[i].position=Vector3(body.position.x-0.12-0.14*jump,0.002,z+0.09)
	shadows[i].scale=Vector3.ONE*(1.0+0.22*jump)
	shadows[i].transparency=jump*0.67
	var focus:=smoothstep(0.78,1.0,t)
	for j in 20:
		var mat:StandardMaterial3D=body.get_child(j).material_override
		var target:=Color("#fff6e3") if j+1==_values[i] else Color("#a2a3ae")
		mat.albedo_color=Color("#ffefd7").lerp(target,focus)
	var lamp:=lights[i]
	lamp.position=body.position+Vector3.UP*1.52
	lamp.light_color=Color("#ac49ff") if _values[i]==1 else Color("#ffb433")
	lamp.light_energy=0.0
	if accents_enabled and _values[i] in [1,20] and _time>=SETTLE:
		lamp.light_energy=0.40*sin(PI*clampf((_time-SETTLE)/1.08,0,1))

func _process(delta:float) -> void:
	if not active:
		return
	_time+=delta*clampf(speed,0.25,4)
	for i in _values.size():
		var t:=clampf((_time-0.055*i)/1.16,0,1)
		_update(i,t)
		if t>=0.59 and not (_hits & (1<<i)):
			_hits|=1<<i
			_play(i,0)
	if _time>=SETTLE and not _settled:
		_settled=true
		for i in _values.size():
			if accents_enabled and _values[i] in [1,20]:
				_play(i,1 if _values[i]==1 else 2)
		var token:=_turn
		settled.emit(total)
		if token!=_turn or not active:
			return
	if _time>=END:
		skip()

func skip() -> void:
	if not active:
		return
	_time=END
	for i in _values.size():
		_update(i,1)
		lights[i].light_energy=0
		_players[i].stop()
	active=false
	set_process(false)
	finished.emit(total)

# Call only on the separate D20 world, after Stage.build().
static func frame_camera(world:Node3D) -> void:
	for child in world.get_children():
		if child is Camera3D:
			var cam:=child as Camera3D
			cam.position=Vector3(0,1.07,0)+Vector3(0,0.9510565,0.309017)*14.6
			cam.rotation.x=-deg_to_rad(72)
			return
