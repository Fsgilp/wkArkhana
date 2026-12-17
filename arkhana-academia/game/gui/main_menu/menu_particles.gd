extends Control

const PARTICLE_COUNT := 32

var _points: Array[Vector2] = []
var _speeds: Array[Vector2] = []
var _sizes: Array[float] = []
var _elapsed := 0.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var random := RandomNumberGenerator.new()
	random.seed = 713_029
	for _index in PARTICLE_COUNT:
		_points.append(Vector2(random.randf(), random.randf()))
		_speeds.append(Vector2(random.randf_range(0.004, 0.012), random.randf_range(-0.006, -0.002)))
		_sizes.append(random.randf_range(1.0, 2.4))


func _process(delta: float) -> void:
	_elapsed += delta
	for index in _points.size():
		_points[index] += _speeds[index] * delta
		if _points[index].x > 1.02:
			_points[index].x = -0.02
		if _points[index].y < -0.02:
			_points[index].y = 1.02
	queue_redraw()


func _draw() -> void:
	for index in _points.size():
		var phase := _elapsed * 0.6 + float(index) * 0.71
		var alpha := 0.14 + (sin(phase) + 1.0) * 0.13
		draw_circle(
			_points[index] * size,
			_sizes[index],
			Color(0.88, 0.75, 0.51, alpha)
		)
