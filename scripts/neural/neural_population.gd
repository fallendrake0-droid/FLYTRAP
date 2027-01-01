extends RefCounted
class_name NeuralPopulation
var rng := RandomNumberGenerator.new()
var noise_level: float = 0.055
func _init() -> void:
	rng.randomize()
func encode_direction(direction: Vector2, actions: Dictionary = {}) -> Dictionary:
	var d := direction.limit_length(1.0)
	var signals := {"forward": maxf(0.0, -d.y), "backward": maxf(0.0, d.y), "left": maxf(0.0, -d.x), "right": maxf(0.0, d.x), "flight": float(actions.get("flight", false)), "attack": float(actions.get("attack", false)), "dash": float(actions.get("dash", false)), "defend": float(actions.get("defend", false))}
	for key in signals:
		signals[key] = clampf(float(signals[key]) + rng.randf_range(-noise_level, noise_level), 0.0, 1.0)
	return signals
