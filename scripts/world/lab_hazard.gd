extends Node2D
class_name LabHazard
var radius: float = 20.0
var cycle: float = 2.4
var active_time: float = 1.05
var phase: float = 0.0
var active: bool = false
var kind: String = "LASER"
var _clock: float = 0.0
func configure(hazard_kind: String, offset: float = 0.0) -> void:
	kind = hazard_kind
	_clock = offset
	if kind == "ELECTRIC":
		cycle = 3.0
		active_time = 1.35
	elif kind == "STEAM":
		cycle = 2.5
		active_time = 0.9
func _process(delta: float) -> void:
	_clock += delta
	var next_active := fposmod(_clock, cycle) < active_time
	if next_active != active:
		active = next_active
		queue_redraw()
	phase += delta * 4.0
	queue_redraw()
func _draw() -> void:
	var tint := Color("#ff536b") if kind == "LASER" else (Color("#73cfff") if kind == "ELECTRIC" else Color("#c9d9d0"))
	draw_circle(Vector2.ZERO, radius + 4.0, Color(tint, 0.10))
	draw_circle(Vector2.ZERO, radius, Color(tint, 0.30 if active else 0.10))
	draw_arc(Vector2.ZERO, radius, 0.0, TAU, 32, tint if active else Color(tint, 0.42), 2.0)
	if kind == "LASER":
		draw_line(Vector2(-radius * 0.7, 0), Vector2(radius * 0.7, 0), tint if active else Color(tint, 0.35), 3.0)
	elif kind == "ELECTRIC":
		draw_line(Vector2(-8, -8), Vector2(1, 1), tint, 2.0)
		draw_line(Vector2(1, 1), Vector2(-2, 8), tint, 2.0)
	else:
		draw_circle(Vector2.ZERO, 4.0 + sin(phase) * 2.0, tint if active else Color(tint, 0.35))
