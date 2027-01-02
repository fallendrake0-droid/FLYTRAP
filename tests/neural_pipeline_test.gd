extends SceneTree

func _initialize() -> void:
	call_deferred("_run_tests")

func _run_tests() -> void:
	var population := NeuralPopulation.new()
	var raw := population.encode_direction(Vector2.RIGHT)
	assert(float(raw["right"]) > 0.7, "Right movement should activate right population")
	assert(float(raw["left"]) < 0.2, "Right movement should not activate left population")

	var scanner := NeuralScanner.new()
	scanner.latency_seconds = 0.10
	scanner.interference = 0.0
	scanner.submit(raw, 0.05)
	assert(scanner.read_ready().is_empty(), "Scanner must respect configured latency")
	scanner.submit(raw, 0.10)
	assert(not scanner.read_ready().is_empty(), "Scanner should release a packet after latency")
	assert(scanner.get_queue_depth() <= NeuralScanner.MAX_QUEUE_SIZE, "Scanner queue must stay bounded")

	var decoder := NeuralDecoder.new()
	var decoded := decoder.decode({"right": 1.0, "left": 0.0, "forward": 0.0, "backward": 0.0})
	assert(decoded["movement"].x > 0.0, "Decoder should reconstruct rightward movement")

	var world := LabWorld.new()
	root.add_child(world)
	await process_frame
	assert(not world.find_path(world.spawn_position, world.exit_position).is_empty(), "Generated maze must connect spawn to exit")
	assert(world.hazards.size() > 0, "Generated laboratory should contain hazards")
	world.queue_free()

	print("FLYTRAP TESTS PASSED")
	quit(0)
