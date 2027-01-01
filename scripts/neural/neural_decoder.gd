extends RefCounted
class_name NeuralDecoder
var smoothing: float = 0.42
var threshold: float = 0.16
var decoded: Dictionary = {"forward":0.0,"backward":0.0,"left":0.0,"right":0.0,"flight":0.0,"attack":0.0,"dash":0.0,"defend":0.0}
func decode(packet: Dictionary) -> Dictionary:
	if packet.is_empty():
		return decoded.duplicate(true)
	for key in decoded:
		decoded[key] = lerpf(float(decoded[key]), float(packet.get(key, 0.0)), smoothing)
	var horizontal := float(decoded["right"]) - float(decoded["left"])
	var vertical := float(decoded["backward"]) - float(decoded["forward"])
	var movement := Vector2(horizontal, vertical)
	if movement.length() < threshold:
		movement = Vector2.ZERO
	else:
		movement = movement.normalized() * clampf(movement.length(), 0.0, 1.0)
	var result := decoded.duplicate(true)
	result["movement"] = movement
	result["confidence"] = clampf(1.0 - absf(horizontal) * 0.08 - absf(vertical) * 0.08, 0.0, 1.0)
	return result
