extends Control

const PARTICLE_COUNT := 48

var _particles: Array[Dictionary] = []
var _motion_enabled := true


func _ready() -> void:
	for index in PARTICLE_COUNT:
		_particles.append({
			"position": Vector2(
				fposmod(index * 0.3731, 1.13) - 0.1,
				0.34 + fposmod(index * 0.1917, 0.63)
			),
			"velocity": Vector2(0.025 + fposmod(index * 0.013, 0.035), -0.008 - fposmod(index * 0.017, 0.018)),
			"length": 2.0 + float(index % 4),
			"width": 1.0 + float(index % 3) * 0.4,
			"phase": fposmod(index * 0.37, 1.0),
			"speed": 0.035 + fposmod(index * 0.021, 0.05),
		})
	set_process(_motion_enabled)


func set_motion_enabled(enabled: bool) -> void:
	_motion_enabled = enabled
	visible = enabled
	set_process(enabled)


func _process(delta: float) -> void:
	for particle in _particles:
		var position: Vector2 = particle["position"]
		var velocity: Vector2 = particle["velocity"]
		position += velocity * delta
		if position.x > 1.1 or position.y < 0.25:
			position = Vector2(-0.1, 0.38 + fposmod(position.x * 0.73, 0.58))
		particle["position"] = position
		particle["phase"] = fposmod(float(particle["phase"]) + float(particle["speed"]) * delta, 1.0)
	queue_redraw()


func _draw() -> void:
	for particle in _particles:
		var normalized_position: Vector2 = particle["position"]
		var position := normalized_position * size
		var phase := float(particle["phase"])
		var alpha := 0.56 * sin(phase * PI)
		var length := float(particle["length"])
		var color := Color(0.87, 0.76, 0.52, alpha)
		draw_line(position, position + Vector2(length, -length * 0.24), color, float(particle["width"]), true)
