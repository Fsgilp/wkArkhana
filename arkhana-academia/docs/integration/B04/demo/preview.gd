extends Control
const F := preload("CormorantGaramond-Regular.ttf")
const T := preload("traits.gd")
const GOLD := Color("e6c17c")
const LIGHT := Color("f6ead0")

func label_for(value: String, px: int, color: Color) -> Label:
	var l := Label.new()
	l.text = value
	l.add_theme_font_override("font",F)
	l.add_theme_font_size_override("font_size",px)
	l.add_theme_color_override("font_color",color)
	return l

func button_for(value: String) -> Button:
	var b := Button.new()
	b.text = value
	b.add_theme_font_override("font",F)
	b.add_theme_font_size_override("font_size",23)
	b.add_theme_color_override("font_color",LIGHT)
	for state in ["normal","hover","pressed"]:
		var s := StyleBoxFlat.new()
		s.bg_color = Color("12273a") if state=="normal" else Color("423527")
		s.border_color = Color("987945")
		s.set_border_width_all(1)
		s.content_margin_left=18
		s.content_margin_right=18
		b.add_theme_stylebox_override(state,s)
	return b

const Stage := preload("stage_hd.gd")
const Tray := preload("ceremonial.gd")
var tray := Tray.new()
var model := T.new()
var rng := RandomNumberGenerator.new()
var buttons := []
var heading: Label
var detail: Label
var slots: Label
var start: Button
var speed: Button
var skip: Button
var queue := []
var current := -1
var data := {}
var reduced := false

func put(control: Control,x: int,y: int,w: int,h: int) -> void:
	control.position=Vector2(x,y)
	control.size=Vector2(w,h)
	add_child(control)

func _ready() -> void:
	var bg := ColorRect.new()
	bg.color=Color("081320")
	put(bg,0,0,1280,720)
	put(label_for("LA ACADEMIA    ·    FICHA",19,GOLD),55,21,500,28)
	put(label_for("Ventajas y desventajas",42,LIGHT),54,45,700,58)
	heading=label_for("Dos ventajas y dos desventajas",26,GOLD)
	heading.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	put(heading,55,120,700,40)
	var box := SubViewportContainer.new()
	box.stretch=true
	put(box,55,173,700,255)
	var vp := SubViewport.new()
	vp.own_world_3d=true
	vp.msaa_3d=Viewport.MSAA_4X
	box.add_child(vp)
	var world := Node3D.new()
	vp.add_child(world)
	Stage.build(world)
	world.add_child(tray)
	tray.hide()
	tray.finished.connect(_next)
	slots=label_for("Decenas             ·             Unidades",23,LIGHT)
	slots.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	put(slots,55,430,700,36)
	for i in 4:
		var b := button_for("")
		b.alignment=HORIZONTAL_ALIGNMENT_LEFT
		b.pressed.connect(inspect_row.bind(i))
		put(b,795,127+i*85,430,76)
		buttons.append(b)
	detail=label_for("",24,LIGHT)
	detail.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	put(detail,55,486,1170,115)
	start=button_for("Tirar los dados")
	start.pressed.connect(begin)
	put(start,55,619,240,54)
	speed=button_for("×1")
	speed.pressed.connect(toggle_speed)
	put(speed,310,619,100,54)
	skip=button_for("Omitir animación")
	skip.pressed.connect(finish)
	put(skip,425,619,252,54)
	put(label_for("Ojo del Muro = 1     ·     Emblema de Arkhana = 6",21,GOLD),746,621,485,50)
	redraw_rows()
	skip.disabled=true
	detail.text="El primer dado marca las decenas y el segundo, las unidades. Si el mismo código aparece en ambas tablas, los dos rasgos se anulan."

func toggle_speed() -> void:
	tray.speed=2.0 if tray.speed==1.0 else 1.0
	speed.text="×"+str(int(tray.speed))

func face() -> int:
	return rng.randi_range(1,6)

func begin() -> void:
	if tray.active or not data.is_empty():
		return
	var history := model.generate(face)
	if not history.has("rows"):
		detail.text="No se ha podido generar la tirada."
		return
	show_history(history)

func show_history(history: Dictionary) -> void:
	if tray.active or not data.is_empty():
		return
	data=history.duplicate(true)
	start.disabled=true
	skip.disabled=false
	detail.text="Los resultados se conservarán al volver a la Ficha."
	for i in 4:
		queue.append([i,data.rows[i].pair])
	for i in 4:
		if data.rows[i].has("face"):
			queue.append([i,[data.rows[i].face]])
	if reduced:
		finish()
	else:
		_next(0)

func _next(_value: int) -> void:
	if queue.is_empty():
		skip.disabled=true
		speed.disabled=true
		redraw_rows()
		inspect_row(0)
		return
	var item: Array=queue.pop_front()
	current=item[0]
	var secondary: bool=item[1].size()==1
	heading.text=("Tirada adicional · "+data.rows[current].name) if secondary else category(current)
	slots.text="Resultado secundario" if secondary else "Decenas             ·             Unidades"
	tray.show()
	if not tray.present(item[1]):
		finish()

func finish() -> void:
	queue.clear()
	if tray.active:
		tray.skip()
	elif not data.is_empty():
		_next(0)

func category(i: int) -> String:
	return ("Ventaja " if i<2 else "Desventaja ")+str(i%2+1)

func redraw_rows() -> void:
	for i in 4:
		var b: Button=buttons[i]
		b.disabled=data.is_empty()
		b.text=category(i)
		if not data.is_empty():
			var row: Dictionary=data.rows[i]
			b.text+="    ·    "+row.id.substr(1)+("    ·    Anulada" if row.status=="neutralized" else ("    ·    Repetida" if row.status=="duplicate" else ""))+"\n"+row.name

func inspect_row(i: int) -> void:
	if data.is_empty() or tray.active:
		return
	var row: Dictionary=data.rows[i]
	tray.show()
	heading.text=category(i)+"     ·     "+row.id.substr(1)
	slots.text="Decenas             ·             Unidades"
	tray.present(row.pair)
	tray.finished.disconnect(_next)
	tray.skip()
	tray.finished.connect(_next)
	detail.text=row.name+"   ·   "+("El mismo código aparece en ambas tablas. Ninguno de los dos efectos se aplica." if row.status=="neutralized" else ("Se conserva la tirada. El efecto ya se aplica en la primera aparición." if row.status=="duplicate" else row.effect))
	if row.has("face"):
		detail.text+="\n1D6 → %d   ·   %s"%[row.face,row.secondary]
