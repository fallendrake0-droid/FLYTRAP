extends CharacterBody2D
class_name LabEnemy
var world: LabWorld
var target: Node2D
var patrol_target: Vector2
var health: float = 35.0
var _repath: float = 0.0
var _path: PackedVector2Array = PackedVector2Array()
var _path_index: int = 0
var _phase: float = 0.0
func configure(lab: LabWorld, fly: Node2D, start: Vector2) -> void:
	world = lab
	target = fly
	global_position = start
	patrol_target = start
func _ready() -> void:
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	var collision := CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = 8.0
	collision.shape = shape
	add_child(collision)
func _physics_process(delta: float) -> void:
	if world == null or target == null:
		return
	_phase += delta * 7.0
	_repath -= delta
	var distance := global_position.distance_to(target.global_position)
	var destination := target.global_position if distance < 190.0 else patrol_target
	if global_position.distance_to(destination) < 20.0 and distance >= 190.0:
		patrol_target = world.random_walkable_near(global_position, 115.0)
		destination = patrol_target
	if _repath <= 0.0:
		_path = world.find_path(global_position, destination)
		_path_index = 0
		_repath = 0.32
	if not _path.is_empty():
		while _path_index < _path.size() - 1 and global_position.distance_to(_path[_path_index]) < 12.0:
			_path_index += 1
		velocity = (_path[_path_index] - global_position).normalized() * (48.0 if distance >= 190.0 else 66.0)
	else:
		velocity = Vector2.ZERO
	move_and_slide()
	queue_redraw()
func take_damage(amount: float) -> bool:
	health = maxf(0.0, health - amount)
	return health <= 0.0
func _draw() -> void:
	var bob := sin(_phase) * 1.2
	draw_circle(Vector2(0, bob), 9.0, Color("#d45a55"))
	draw_circle(Vector2(-3, -2 + bob), 2.2, Color("#fff0d8"))
	draw_circle(Vector2(3, -2 + bob), 2.2, Color("#fff0d8"))
	draw_line(Vector2(-5, 5 + bob), Vector2(-10, 11 + bob), Color("#693d45"), 2.0)
	draw_line(Vector2(5, 5 + bob), Vector2(10, 11 + bob), Color("#693d45"), 2.0)
	draw_rect(Rect2(-9, -15 + bob, 18, 2), Color("#381f25"))
	draw_rect(Rect2(-9, -15 + bob, 18.0 * health / 35.0, 2), Color("#ff8270"))
