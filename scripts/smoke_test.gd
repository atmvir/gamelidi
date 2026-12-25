extends SceneTree

func _initialize() -> void:
	var packed: PackedScene = load("res://scenes/main.tscn")
	assert(packed != null, "Main scene failed to load")
	var instance := packed.instantiate()
	assert(instance != null, "Main scene failed to instantiate")
	root.add_child(instance)
	await process_frame
	assert(instance.get("status_label") != null, "HUD status label was not created")
	assert(instance.get("message_label") != null, "Narrative message label was not created")
	assert(instance.get("interact_button") != null, "Interaction control was not created")
	print("LIDI smoke test passed: main scene and core HUD instantiated.")
	instance.queue_free()
	quit(0)
