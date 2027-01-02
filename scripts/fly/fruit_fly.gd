extends CharacterBody2D
class_name FruitFly
signal health_changed(value: float)
var world: LabWorld
var brain := AutonomousBrain.new()
var neural := NeuralController.new()
var health: float = 100.0
var energy: float = 100.0
var objective: String = "EXPLORE"
var _damage_cooldown: float = 0.0
var _attack_cooldown: float = 0.0
var _wing_phase: float = 0.0
func _ready() -> void:
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	var collision := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 7.0
	collision.shape = circle
	add_child(collision)

func configure(lab_world: LabWorld) -> void:
	world = lab_world
	global_position = world.spawn_position
func set_objective(value: String) -> void:
	objective = value.to_upper()
	brain.set_objective(objective)
func _physics_process(delta: float) -> void:
	if world == null:
		return
	_wing_phase += delta*18.0
	_damage_cooldown = maxf(0.0,_damage_cooldown-delta)
	_attack_cooldown = maxf(0.0, _attack_cooldown - delta)
	var direction := brain.think(world,global_position,delta)
	neural.process_brain(direction, delta, {"attack": objective == "ATTACK"})
	velocity = neural.get_velocity()
	move_and_slide()
	if objective == "ATTACK" and _attack_cooldown <= 0.0:
		if world.damage_nearest_enemy(global_position, 34.0, 18.0):
			_attack_cooldown = 0.42
	if world.is_hazard_damaging(global_position) and _damage_cooldown <= 0.0:
		health = maxf(0.0, health - 8.0)
		_damage_cooldown = 0.65
		health_changed.emit(health)
	if world.get_nearest_threat_distance(global_position) < 23.0 and _damage_cooldown <= 0.0:
		health = maxf(0.0,health-12.0)
		_damage_cooldown = 0.8
		health_changed.emit(health)
	if world.collect_food_at(global_position):
		energy = minf(100.0,energy+18.0)
		health = minf(100.0,health+5.0)
		health_changed.emit(health)
	queue_redraw()
func _draw() -> void:
	var wing := sin(_wing_phase)*3.0
	_ellipse(Vector2(-5,-8+wing),Vector2(5,9),Color("#b9e8e3",0.72))
	_ellipse(Vector2(5,-8-wing),Vector2(5,9),Color("#b9e8e3",0.72))
	for side in [-1.0,1.0]:
		draw_line(Vector2(side*3,2),Vector2(side*10,8),Color("#202a2e"),2.0)
		draw_line(Vector2(side*4,0),Vector2(side*11,1),Color("#202a2e"),2.0)
		draw_line(Vector2(side*3,-2),Vector2(side*9,-7),Color("#202a2e"),2.0)
	_ellipse(Vector2.ZERO,Vector2(8,11),Color("#b76b37"))
	draw_circle(Vector2(-5,-6),3.5,Color("#e34e56"))
	draw_circle(Vector2(5,-6),3.5,Color("#e34e56"))
	draw_circle(Vector2(-5,-6),1.5,Color("#fff0dc"))
	draw_circle(Vector2(5,-6),1.5,Color("#fff0dc"))
	draw_circle(Vector2(0,-10),2.5,Color("#e6a65f"))
func _ellipse(center: Vector2,radii: Vector2,color: Color) -> void:
	var points := PackedVector2Array()
	for i in range(12):
		var a := TAU*float(i)/12.0
		points.append(center+Vector2(cos(a)*radii.x,sin(a)*radii.y))
	draw_colored_polygon(points,color)
