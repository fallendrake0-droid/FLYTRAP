extends RefCounted
class_name NeuralScanner
const SAMPLE_INTERVAL := 0.05
const MAX_QUEUE_SIZE := 12
const MAX_PACKET_AGE := 0.8
var latency_seconds: float = 0.10
var interference: float = 0.025
var signal_quality: float = 1.0
var _accumulator: float = 0.0
var _clock: float = 0.0
var _queue: Array[Dictionary] = []
var rng := RandomNumberGenerator.new()
func _init() -> void:
	rng.randomize()
func submit(signals: Dictionary, delta: float) -> void:
	_clock += delta
	_accumulator += delta
	while _accumulator >= SAMPLE_INTERVAL:
		_accumulator -= SAMPLE_INTERVAL
		var packet := signals.duplicate(true)
		var quality := clampf(1.0 - interference - rng.randf_range(0.0, 0.08), 0.0, 1.0)
		signal_quality = lerpf(signal_quality, quality, 0.25)
		for key in packet:
			packet[key] = clampf(float(packet[key]) + rng.randf_range(-interference, interference), 0.0, 1.0)
		_queue.append({"time": _clock + maxf(0.0, latency_seconds), "created": _clock, "signals": packet})
		while _queue.size() > MAX_QUEUE_SIZE:
			_queue.pop_front()
	_prune_stale()
func read_ready() -> Dictionary:
	_prune_stale()
	if _queue.is_empty() or float(_queue[0]["time"]) > _clock:
		return {}
	var packet: Dictionary = _queue.pop_front()
	return packet["signals"]
func _prune_stale() -> void:
	while not _queue.is_empty():
		if _clock - float(_queue[0]["created"]) <= MAX_PACKET_AGE:
			break
		_queue.pop_front()
func get_queue_depth() -> int:
	return _queue.size()
