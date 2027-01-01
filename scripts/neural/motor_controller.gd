extends RefCounted
class_name MotorController
var speed: float = 112.0
var last_intent: String = "IDLE"
func get_velocity(decoded: Dictionary) -> Vector2:
	var movement: Vector2 = decoded.get("movement", Vector2.ZERO)
	last_intent = "IDLE" if movement.length_squared() < 0.01 else "MOVE"
	var multiplier := 1.0
	if float(decoded.get("flight", 0.0)) > 0.55:
		multiplier = 1.25
	if float(decoded.get("dash", 0.0)) > 0.72:
		multiplier = 1.65
	return movement * speed * multiplier
