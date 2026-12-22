extends Control
const Stage=preload("res://game/gui/ceremonial_dice/stage_hd.gd")
const D20=preload("res://game/gui/ceremonial_dice/d20/d20.gd")
const ARTBOARD := Vector2(1280, 720)
var tray:=D20.new()
var readout:=Label.new()
var values:Array=[]
var local_rng:=RandomNumberGenerator.new()
var board: Control

func _ready():
	local_rng.randomize()
	board=Control.new()
	board.size=ARTBOARD
	add_child(board)
	resized.connect(_layout)
	_layout()
	var bg:=ColorRect.new()
	bg.color=Color("#081525")
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	board.add_child(bg)
	var container:=SubViewportContainer.new()
	container.position=Vector2(0,75)
	container.size=Vector2(1280,432)
	container.stretch=true
	container.mouse_filter=Control.MOUSE_FILTER_IGNORE
	board.add_child(container)
	var viewport:=SubViewport.new()
	viewport.own_world_3d=true
	viewport.msaa_3d=Viewport.MSAA_4X
	container.add_child(viewport)
	var world:=Node3D.new()
	viewport.add_child(world)
	Stage.build(world)
	D20.frame_camera(world)
	world.add_child(tray)
	var heading:=Label.new()
	heading.text="A R K H A N A      /      D 2 0                                     Ojo del Muro  ·  1       ◇       Emblema de Arkhana  ·  20"
	heading.position=Vector2(0,22)
	heading.size.x=1280
	heading.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	heading.add_theme_color_override("font_color",Color("#dfbf7f"))
	board.add_child(heading)
	readout.position=Vector2(0,510)
	readout.size.x=1280
	readout.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	readout.add_theme_color_override("font_color",Color("#ffe3a2"))
	readout.add_theme_font_size_override("font_size",24)
	board.add_child(readout)
	var bar:=HBoxContainer.new()
	bar.position=Vector2(0,566)
	bar.size.x=1280
	bar.alignment=BoxContainer.ALIGNMENT_CENTER
	bar.add_theme_constant_override("separation",10)
	board.add_child(bar)
	for label in ["1D20","2D20","3D20","Ejemplo","Omitir","×2","Sonido","Destellos"]:
		var button:=Button.new()
		button.text=label
		button.custom_minimum_size=Vector2(122,42)
		button.toggle_mode=label in ["×2","Sonido","Destellos"]
		button.button_pressed=label in ["Sonido","Destellos"]
		button.pressed.connect(_button.bind(label))
		bar.add_child(button)
	tray.settled.connect(_result)
	tray.finished.connect(_result)
	_button("Ejemplo")

func _layout() -> void:
	var factor := minf(size.x / ARTBOARD.x, size.y / ARTBOARD.y)
	board.scale = Vector2.ONE * factor
	board.position = (size - ARTBOARD * factor) * 0.5

func _result(sum_value:int):
	var terms:=PackedStringArray()
	for v in values:
		terms.append(str(v))
	readout.text="Resultado    ·    "+"  +  ".join(terms)+("    =    "+str(sum_value) if terms.size()>1 else "")

func _button(label:String):
	match label:
		"Omitir": tray.skip()
		"×2": tray.speed=3-tray.speed
		"Sonido": tray.audio_enabled=not tray.audio_enabled
		"Destellos": tray.accents_enabled=not tray.accents_enabled
		_:
			if tray.active:return
			values=[]
			if label=="Ejemplo":
				values=[1,20,13]
			else:
				for i in int(label.left(1)):
					values.append(local_rng.randi_range(1,20))
			readout.text="Lanzando…"
			if not tray.play_roll({"values":values,"sum":values.reduce(func(a,b):return a+b,0)}):
				push_error("Could not start the D20 preview.")
				readout.text="No se pudo iniciar la presentación."
