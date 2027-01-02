extends Node2D
class_name LabWorld
const ENEMY_SCRIPT = preload("res://scripts/world/lab_enemy.gd")
const HAZARD_SCRIPT = preload("res://scripts/world/lab_hazard.gd")
const CELL := 32
const GRID_WIDTH := 29
const GRID_HEIGHT := 19
var cells: Array[PackedInt32Array] = []
var astar := AStarGrid2D.new()
var food_positions: Array[Vector2] = []
var threat_positions: Array[Vector2] = []
var exit_position: Vector2 = Vector2.ZERO
var spawn_position: Vector2 = Vector2.ZERO
var explored: Dictionary = {}
var enemies: Array[LabEnemy] = []
var hazards: Array[LabHazard] = []
var rng := RandomNumberGenerator.new()
func _ready() -> void:
	rng.randomize()
	generate()
func generate() -> void:
	cells.clear()
	for y in range(GRID_HEIGHT):
		var row := PackedInt32Array()
		row.resize(GRID_WIDTH)
		row.fill(1)
		cells.append(row)
	var visited: Dictionary = {}
	var stack: Array[Vector2i] = [Vector2i(1, 1)]
	cells[1][1] = 0
	visited[Vector2i(1, 1)] = true
	var directions: Array[Vector2i] = [Vector2i(2,0),Vector2i(-2,0),Vector2i(0,2),Vector2i(0,-2)]
	while not stack.is_empty():
		var current: Vector2i = stack[-1]
		var options: Array[Vector2i] = []
		for direction in directions:
			var next := current + direction
			if next.x > 0 and next.y > 0 and next.x < GRID_WIDTH - 1 and next.y < GRID_HEIGHT - 1 and not visited.has(next):
				options.append(next)
		if options.is_empty():
			stack.pop_back()
		else:
			var next_cell: Vector2i = options[rng.randi_range(0, options.size()-1)]
			var middle := current + (next_cell - current) / 2
			cells[middle.y][middle.x] = 0
			cells[next_cell.y][next_cell.x] = 0
			visited[next_cell] = true
			stack.append(next_cell)
	for i in range(22):
		var x := rng.randi_range(1, GRID_WIDTH-2)
		var y := rng.randi_range(1, GRID_HEIGHT-2)
		if cells[y][x] == 1 and ((cells[y][x-1] == 0 and cells[y][x+1] == 0) or (cells[y-1][x] == 0 and cells[y+1][x] == 0)):
			cells[y][x] = 0
	spawn_position = cell_to_world(Vector2i(1,1))
	exit_position = cell_to_world(Vector2i(GRID_WIDTH-2,GRID_HEIGHT-2))
	food_positions.clear()
	threat_positions.clear()
	for i in range(8):
		var p := _random_floor_position()
		if p.distance_to(spawn_position) > 100.0 and p.distance_to(exit_position) > 80.0:
			food_positions.append(p)
	for i in range(5):
		var p := _random_floor_position()
		if p.distance_to(spawn_position) > 130.0:
			threat_positions.append(p)
	_setup_astar()
	_build_wall_collisions()
	_build_hazards()
	queue_redraw()
func _setup_astar() -> void:
	astar.region = Rect2i(0,0,GRID_WIDTH,GRID_HEIGHT)
	astar.cell_size = Vector2(CELL,CELL)
	astar.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_NEVER
	astar.update()
	for y in range(GRID_HEIGHT):
		for x in range(GRID_WIDTH):
			astar.set_point_solid(Vector2i(x,y), cells[y][x] == 1)

func _build_wall_collisions() -> void:
	for y in range(GRID_HEIGHT):
		var x := 0
		while x < GRID_WIDTH:
			if cells[y][x] == 0:
				x += 1
				continue
			var start_x := x
			while x < GRID_WIDTH and cells[y][x] == 1:
				x += 1
			var run_width := x - start_x
			var body := StaticBody2D.new()
			body.position = Vector2((start_x + run_width * 0.5) * CELL, (y + 0.5) * CELL)
			var collision := CollisionShape2D.new()
			var rectangle := RectangleShape2D.new()
			rectangle.size = Vector2(run_width * CELL, CELL)
			collision.shape = rectangle
			body.add_child(collision)
			add_child(body)

func spawn_enemies(fly: Node2D) -> void:
	enemies.clear()
	for start in threat_positions:
		var enemy: LabEnemy = ENEMY_SCRIPT.new()
		add_child(enemy)
		enemy.configure(self, fly, start)
		enemies.append(enemy)

func _build_hazards() -> void:
	hazards.clear()
	var kinds := ["LASER", "ELECTRIC", "STEAM", "LASER", "ELECTRIC"]
	for i in range(kinds.size()):
		var point := _random_floor_position()
		if point.distance_to(spawn_position) < 125.0 or point.distance_to(exit_position) < 100.0:
			continue
		var hazard: LabHazard = HAZARD_SCRIPT.new()
		hazard.configure(kinds[i], rng.randf_range(0.0, 2.4))
		hazard.position = point
		add_child(hazard)
		hazards.append(hazard)

func random_walkable_near(origin: Vector2, distance: float) -> Vector2:
	for attempt in range(40):
		var angle := rng.randf_range(0.0, TAU)
		var point := origin + Vector2.RIGHT.rotated(angle) * rng.randf_range(35.0, distance)
		var cell := world_to_cell(point)
		if cell.x > 0 and cell.y > 0 and cell.x < GRID_WIDTH - 1 and cell.y < GRID_HEIGHT - 1 and cells[cell.y][cell.x] == 0:
			return cell_to_world(cell)
	return origin

func is_hazard_damaging(point: Vector2) -> bool:
	for hazard in hazards:
		if hazard.active and hazard.global_position.distance_to(point) < hazard.radius + 7.0:
			return true
	return false

func get_enemy_positions() -> Array:
	var result: Array = []
	for enemy in enemies:
		if is_instance_valid(enemy):
			result.append(enemy.global_position)
	return result

func damage_nearest_enemy(point: Vector2, radius: float, amount: float) -> bool:
	for i in range(enemies.size() - 1, -1, -1):
		var enemy := enemies[i]
		if not is_instance_valid(enemy):
			enemies.remove_at(i)
			continue
		if enemy.global_position.distance_to(point) <= radius:
			if enemy.take_damage(amount):
				enemy.queue_free()
				enemies.remove_at(i)
			return true
	return false

func _random_floor_position() -> Vector2:
	for attempt in range(300):
		var cell := Vector2i(rng.randi_range(1,GRID_WIDTH-2),rng.randi_range(1,GRID_HEIGHT-2))
		if cells[cell.y][cell.x] == 0:
			return cell_to_world(cell)
	return spawn_position
func cell_to_world(cell: Vector2i) -> Vector2:
	return Vector2(cell.x*CELL+CELL*0.5,cell.y*CELL+CELL*0.5)
func world_to_cell(point: Vector2) -> Vector2i:
	return Vector2i(floori(point.x/CELL),floori(point.y/CELL))
func find_path(from_position: Vector2, to_position: Vector2) -> PackedVector2Array:
	var start := world_to_cell(from_position)
	var finish := world_to_cell(to_position)
	start.x = clampi(start.x,1,GRID_WIDTH-2)
	start.y = clampi(start.y,1,GRID_HEIGHT-2)
	finish.x = clampi(finish.x,1,GRID_WIDTH-2)
	finish.y = clampi(finish.y,1,GRID_HEIGHT-2)
	if astar.is_point_solid(finish):
		finish = _nearest_open_cell(finish)
	if astar.is_point_solid(start):
		start = _nearest_open_cell(start)
	var result := PackedVector2Array()
	for cell in astar.get_id_path(start,finish):
		result.append(cell_to_world(cell))
	return result
func _nearest_open_cell(origin: Vector2i) -> Vector2i:
	for radius in range(1,6):
		for y in range(-radius,radius+1):
			for x in range(-radius,radius+1):
				var c := origin + Vector2i(x,y)
				if c.x > 0 and c.y > 0 and c.x < GRID_WIDTH-1 and c.y < GRID_HEIGHT-1 and not astar.is_point_solid(c):
					return c
	return Vector2i(1,1)
func clamp_to_walkable(point: Vector2, fallback: Vector2) -> Vector2:
	var c := world_to_cell(point)
	if c.x > 0 and c.y > 0 and c.x < GRID_WIDTH-1 and c.y < GRID_HEIGHT-1 and cells[c.y][c.x] == 0:
		return point
	return fallback
func get_exploration_target(from_position: Vector2) -> Vector2:
	var best := Vector2.INF
	var best_score := -INF
	for y in range(1,GRID_HEIGHT-1):
		for x in range(1,GRID_WIDTH-1):
			if cells[y][x] != 0:
				continue
			var p := cell_to_world(Vector2i(x,y))
			var key := str(x,":",y)
			var score := (500.0 if not explored.has(key) else 0.0) - from_position.distance_to(p)
			if score > best_score:
				best_score = score
				best = p
	if best != Vector2.INF:
		var c := world_to_cell(best)
		explored[str(c.x,":",c.y)] = true
	return best
func collect_food_at(point: Vector2, radius: float = 17.0) -> bool:
	for i in range(food_positions.size()-1,-1,-1):
		if food_positions[i].distance_to(point) < radius:
			food_positions.remove_at(i)
			queue_redraw()
			return true
	return false
func get_nearest_threat_distance(point: Vector2) -> float:
	var nearest := INF
	for enemy in enemies:
		if is_instance_valid(enemy):
			nearest = minf(nearest, point.distance_to(enemy.global_position))
	return nearest
func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO,Vector2(GRID_WIDTH*CELL,GRID_HEIGHT*CELL)),Color("#101b20"))
	for y in range(GRID_HEIGHT):
		for x in range(GRID_WIDTH):
			var r := Rect2(Vector2(x*CELL,y*CELL),Vector2(CELL,CELL))
			if cells[y][x] == 1:
				draw_rect(r,Color("#33454b"))
				draw_rect(Rect2(r.position+Vector2(2,2),r.size-Vector2(4,4)),Color("#26373d"))
			else:
				draw_rect(r,Color("#17272b"))
	for p in food_positions:
		draw_circle(p,6.0,Color("#a9e66e"))
		draw_circle(p,2.0,Color("#e7ffb0"))

	draw_rect(Rect2(exit_position-Vector2(11,11),Vector2(22,22)),Color("#65d6cb"),false,3.0)
	draw_line(exit_position+Vector2(-6,0),exit_position+Vector2(6,0),Color.WHITE,2.0)
