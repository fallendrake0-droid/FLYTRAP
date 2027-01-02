extends Node2D

const WORLD_SCRIPT = preload("res://scripts/world/lab_world.gd")
const FLY_SCRIPT = preload("res://scripts/fly/fruit_fly.gd")

var world: LabWorld
var fly: FruitFly
var hud: CanvasLayer
var objective_label: Label
var health_label: Label
var telemetry_label: Label
var food_label: Label
var message_label: Label
var _message_time: float = 0.0
var _escaped: bool = false
var _game_over: bool = false

func _ready() -> void:
	world = WORLD_SCRIPT.new()
	add_child(world)
	fly = FLY_SCRIPT.new()
	add_child(fly)
	fly.configure(world)
	world.spawn_enemies(fly)
	fly.health_changed.connect(_on_health_changed)
	_build_hud()
	fly.set_objective("EXPLORE")

func _process(delta: float) -> void:
	if fly == null:
		return
	if fly.health <= 0.0 and not _game_over:
		_game_over = true
		fly.set_physics_process(false)
		message_label.text = "SPECIMEN LOST — RESTART TO TRY AGAIN"
		message_label.visible = true
	if not _escaped and fly.global_position.distance_to(world.exit_position) < 19.0:
		_escaped = true
		message_label.text = "LABORATORY EXIT REACHED — SPECIMEN SECURED"
		message_label.visible = true
		_message_time = 4.0
		fly.set_objective("EXIT")
	if _message_time > 0.0:
		_message_time -= delta
		if _message_time <= 0.0:
			message_label.visible = false
	_update_hud()

func _build_hud() -> void:
	hud = CanvasLayer.new()
	add_child(hud)
	var panel := PanelContainer.new()
	panel.position = Vector2(10, 10)
	panel.custom_minimum_size = Vector2(260, 112)
	hud.add_child(panel)
	var info := VBoxContainer.new()
	panel.add_child(info)
	var title := Label.new()
	title.text = "FLYTRAP  /  NEURAL LINK"
	title.add_theme_color_override("font_color", Color("#9de2d2"))
	info.add_child(title)
	objective_label = Label.new()
	info.add_child(objective_label)
	health_label = Label.new()
	info.add_child(health_label)
	food_label = Label.new()
	info.add_child(food_label)
	telemetry_label = Label.new()
	telemetry_label.position = Vector2(12, 128)
	telemetry_label.add_theme_color_override("font_color", Color("#c2d5d0"))
	hud.add_child(telemetry_label)
	var controls := HBoxContainer.new()
	controls.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	controls.offset_left = 10
	controls.offset_right = -10
	controls.offset_top = -58
	controls.offset_bottom = -8
	controls.add_theme_constant_override("separation", 6)
	hud.add_child(controls)
	_add_objective_button(controls, "EXPLORE", "EXPLORE")
	_add_objective_button(controls, "SEEK FOOD", "FOOD")
	_add_objective_button(controls, "REACH EXIT", "EXIT")
	_add_objective_button(controls, "EVADE", "EVADE")
	_add_objective_button(controls, "STING", "ATTACK")
	var restart := Button.new()
	restart.text = "RESTART"
	restart.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	restart.custom_minimum_size = Vector2(0, 46)
	restart.pressed.connect(func() -> void: get_tree().reload_current_scene())
	controls.add_child(restart)
	message_label = Label.new()
	message_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	message_label.anchor_left = 0.0
	message_label.anchor_right = 1.0
	message_label.anchor_top = 0.45
	message_label.anchor_bottom = 0.55
	message_label.add_theme_color_override("font_color", Color("#a9f2d6"))
	message_label.add_theme_font_size_override("font_size", 18)
	message_label.visible = false
	hud.add_child(message_label)

func _add_objective_button(parent: HBoxContainer, caption: String, objective: String) -> void:
	var button := Button.new()
	button.text = caption
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.custom_minimum_size = Vector2(0, 46)
	button.pressed.connect(_on_objective_pressed.bind(objective))
	parent.add_child(button)

func _on_objective_pressed(value: String) -> void:
	fly.set_objective(value)

func _on_health_changed(value: float) -> void:
	health_label.text = "HEALTH: %d%%" % int(value)

func _update_hud() -> void:
	objective_label.text = "OPERATOR OBJECTIVE: " + fly.objective
	health_label.text = "HEALTH: %d%%   ENERGY: %d%%" % [int(fly.health), int(fly.energy)]
	food_label.text = "SAMPLES: %d   HOSTILES: %d   SIGNAL: %d%%" % [world.food_positions.size(), world.enemies.size(), int(fly.neural.scanner.signal_quality * 100.0)]
	var decoded: Dictionary = fly.neural.latest_decoded
	var movement: Vector2 = decoded.get("movement", Vector2.ZERO)
	telemetry_label.text = "SCANNER 20 Hz  |  LATENCY %.0f ms  |  QUEUE %d\nDECODED MOTOR VECTOR  X %.2f  Y %.2f  |  %s" % [
		fly.neural.scanner.latency_seconds * 1000.0,
		fly.neural.scanner.get_queue_depth(),
		movement.x, movement.y,
		fly.neural.motor.last_intent
	]
