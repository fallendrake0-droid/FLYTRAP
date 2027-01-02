extends RefCounted
class_name NeuralController
var population := NeuralPopulation.new()
var scanner := NeuralScanner.new()
var decoder := NeuralDecoder.new()
var motor := MotorController.new()
var latest_decoded: Dictionary = {}
func process_brain(direction: Vector2, delta: float, actions: Dictionary = {}) -> Dictionary:
	var raw := population.encode_direction(direction, actions)
	scanner.submit(raw, delta)
	var packet := scanner.read_ready()
	if not packet.is_empty():
		latest_decoded = decoder.decode(packet)
	return latest_decoded
func get_velocity() -> Vector2:
	return motor.get_velocity(latest_decoded)
