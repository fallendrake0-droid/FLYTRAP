extends RefCounted
class_name AutonomousBrain

var objective: String = "EXPLORE"
var current_target: Vector2 = Vector2.ZERO
var has_target: bool = false
var _path: PackedVector2Array = PackedVector2Array()
var _path_index: int = 0
var _repath_timer: float = 0.0

func set_objective(value: String) -> void:
	objective = value.to_upper()
	has_target = false
	_path.clear()
	_path_index = 0
	_repath_timer = 0.0

func think(world: Node, position: Vector2, delta: float) -> Vector2:
	_repath_timer -= delta
	var choose_new_target := not has_target or position.distance_to(current_target) < 18.0
	if objective == "FOOD" and has_target:
		var food_still_exists := false
		for food_point in world.get("food_positions"):
			var candidate: Vector2 = food_point
			if candidate.distance_to(current_target) < 8.0:
				food_still_exists = true
				break
		if not food_still_exists:
			choose_new_target = true
	if (objective == "EVADE" or objective == "ATTACK") and _repath_timer <= 0.0:
		choose_new_target = true
	if choose_new_target:
		current_target = _choose_target(world, position)
		has_target = true
		_path.clear()
		_path_index = 0
	if _path.is_empty() or _repath_timer <= 0.0:
		_path = world.find_path(position, current_target)
		_path_index = 0
		_repath_timer = 0.35
	if _path.is_empty():
		return Vector2.ZERO
	while _path_index < _path.size() - 1 and position.distance_to(_path[_path_index]) < 13.0:
		_path_index += 1
	return (_path[_path_index] - position).normalized()

func _choose_target(world: Node, position: Vector2) -> Vector2:
	var threats: Array = world.get_enemy_positions()
	var food: Array = world.get("food_positions")
	var exit_point: Vector2 = world.get("exit_position")
	if objective == "EXIT":
		return exit_point
	if objective == "FOOD" and not food.is_empty():
		return _nearest(position, food)
	if objective == "ATTACK" and not threats.is_empty():
		return _nearest(position, threats)
	if objective == "EVADE" and not threats.is_empty():
		var away := (position - _nearest(position, threats)).normalized()
		return world.clamp_to_walkable(position + away * 150.0, position)
	if objective == "EXPLORE":
		var explore_target: Vector2 = world.get_exploration_target(position)
		if explore_target != Vector2.INF:
			return explore_target
	if not food.is_empty():
		return _nearest(position, food)
	return exit_point

func _nearest(origin: Vector2, points: Array) -> Vector2:
	var best := Vector2.INF
	var best_distance := INF
	for item in points:
		var point: Vector2 = item
		var distance := origin.distance_squared_to(point)
		if distance < best_distance:
			best_distance = distance
			best = point
	return best
