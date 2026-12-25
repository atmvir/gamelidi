extends Node2D

# First playable foundation: a compact corridor, evidence interaction, and gated exit.
# Visuals are intentionally procedural placeholders until original art production.

const PLAYER_SPEED := 245.0
const WORLD_RECT := Rect2(70, 90, 1140, 540)
const INTERACT_DISTANCE := 105.0

var player_position := Vector2(260, 390)
var evidence_found := false
var ending_reached := false
var message := "THE BLACKOUT\nBuilding 17 — 02:13 AM"
var message_timer := 4.0
var move_touch := Vector2.ZERO
var touch_move_id := -1

var ui_layer: CanvasLayer
var status_label: Label
var message_label: Label
var interact_button: Button
var evidence_position := Vector2(785, 350)
var door_position := Vector2(1080, 350)
var intercom_position := Vector2(410, 260)

func _ready() -> void:
	_build_ui()
	_show_message("The elevator stopped between floors.\nThe stairwell is the only way out.")
	queue_redraw()

func _process(delta: float) -> void:
	if ending_reached:
		return
	var direction := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	direction += move_touch
	if direction.length() > 1.0:
		direction = direction.normalized()
	player_position += direction * PLAYER_SPEED * delta
	player_position.x = clampf(player_position.x, WORLD_RECT.position.x + 35, WORLD_RECT.end.x - 35)
	player_position.y = clampf(player_position.y, WORLD_RECT.position.y + 75, WORLD_RECT.end.y - 35)
	if message_timer > 0.0:
		message_timer -= delta
		if message_timer <= 0.0:
			message_label.text = ""
	queue_redraw()
	_update_status()

func _unhandled_key_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_accept") or event.is_action_pressed("ui_select"):
		_interact()

func _draw() -> void:
	# Corridor floor and walls.
	draw_rect(Rect2(0, 0, 1280, 720), Color("#080b11"))
	draw_rect(Rect2(70, 90, 1140, 540), Color("#171b22"))
	draw_rect(Rect2(70, 90, 1140, 38), Color("#282b31"))
	draw_rect(Rect2(70, 592, 1140, 38), Color("#282b31"))
	for x in range(90, 1210, 80):
		draw_line(Vector2(x, 130), Vector2(x, 592), Color(0.24, 0.25, 0.27, 0.18), 1.0)
	# Cold ceiling lights.
	for x in [220, 520, 820, 1120]:
		draw_rect(Rect2(x - 45, 98, 90, 5), Color("#65717a"))
		draw_circle(Vector2(x, 155), 90, Color(0.38, 0.48, 0.58, 0.035))
	# Door silhouettes.
	_draw_door(Vector2(160, 180), "APT 01")
	_draw_door(Vector2(590, 180), "APT 02")
	_draw_door(Vector2(980, 180), "STAIRS")
	# Intercom.
	draw_rect(Rect2(intercom_position - Vector2(24, 35), Vector2(48, 70)), Color("#343a40"))
	draw_rect(Rect2(intercom_position - Vector2(15, 25), Vector2(30, 16)), Color("#111820"))
	draw_circle(intercom_position + Vector2(0, 12), 4, Color("#a34d4d"))
	draw_string(ThemeDB.fallback_font, intercom_position + Vector2(-32, -48), "INTERCOM", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color("#aeb6bd"))
	# Evidence: a damp envelope.
	if not evidence_found:
		draw_rect(Rect2(evidence_position - Vector2(23, 15), Vector2(46, 30)), Color("#b7aa91"))
		draw_line(evidence_position + Vector2(-22, -13), evidence_position, Color("#645b50"), 2)
		draw_line(evidence_position + Vector2(22, -13), evidence_position, Color("#645b50"), 2)
		draw_string(ThemeDB.fallback_font, evidence_position + Vector2(-42, 34), "ENVELOPE", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color("#c4b9a5"))
	# Exit door.
	_draw_door(door_position - Vector2(45, 0), "EXIT")
	if evidence_found:
		draw_circle(door_position, 5, Color("#78a58b"))
	# Player shadow and figure.
	draw_circle(player_position + Vector2(0, 18), 20, Color(0, 0, 0, 0.45))
	draw_circle(player_position, 13, Color("#b7b2aa"))
	draw_circle(player_position + Vector2(0, -13), 9, Color("#d0c8b9"))
	draw_rect(Rect2(player_position + Vector2(-9, 0), Vector2(18, 24)), Color("#343b46"))
	# Vignette-like edge darkening.
	draw_rect(Rect2(0, 0, 1280, 78), Color(0, 0, 0, 0.42))
	draw_rect(Rect2(0, 642, 1280, 78), Color(0, 0, 0, 0.52))
	if ending_reached:
		draw_rect(Rect2(0, 0, 1280, 720), Color(0, 0, 0, 0.88))
		draw_string(ThemeDB.fallback_font, Vector2(220, 310), "SOMEONE LEFT THE LIGHT ON.", HORIZONTAL_ALIGNMENT_LEFT, 850, 34, Color("#d8d1c5"))
		draw_string(ThemeDB.fallback_font, Vector2(220, 360), "END OF PROLOGUE — THE STORY CONTINUES IN DEVELOPMENT", HORIZONTAL_ALIGNMENT_LEFT, 850, 16, Color("#9ba3a9"))

func _draw_door(center: Vector2, sign_text: String) -> void:
	draw_rect(Rect2(center - Vector2(48, 70), Vector2(96, 140)), Color("#090d12"))
	draw_rect(Rect2(center - Vector2(42, 64), Vector2(84, 128)), Color("#3a3532"))
	draw_rect(Rect2(center - Vector2(34, 56), Vector2(68, 112)), Color("#28292c"))
	draw_circle(center + Vector2(25, 5), 4, Color("#9b8968"))
	draw_string(ThemeDB.fallback_font, center + Vector2(-34, -76), sign_text, HORIZONTAL_ALIGNMENT_LEFT, 90, 11, Color("#c2b9a8"))

func _build_ui() -> void:
	ui_layer = CanvasLayer.new()
	add_child(ui_layer)
	var panel := PanelContainer.new()
	panel.position = Vector2(18, 16)
	panel.custom_minimum_size = Vector2(330, 64)
	ui_layer.add_child(panel)
	var column := VBoxContainer.new()
	panel.add_child(column)
	status_label = Label.new()
	status_label.text = "EVIDENCE  0/1"
	status_label.add_theme_font_size_override("font_size", 17)
	column.add_child(status_label)
	message_label = Label.new()
	message_label.add_theme_font_size_override("font_size", 16)
	message_label.add_theme_color_override("font_color", Color("#e0d9ce"))
	message_label.position = Vector2(360, 20)
	message_label.custom_minimum_size = Vector2(560, 70)
	ui_layer.add_child(message_label)
	var controls := HBoxContainer.new()
	controls.position = Vector2(24, 565)
	controls.add_theme_constant_override("separation", 8)
	ui_layer.add_child(controls)
	for item in [["↑", Vector2.UP], ["←", Vector2.LEFT], ["↓", Vector2.DOWN], ["→", Vector2.RIGHT]]:
		var button := Button.new()
		button.text = item[0]
		button.custom_minimum_size = Vector2(62, 62)
		button.button_down.connect(func(): move_touch = item[1])
		button.button_up.connect(func(): move_touch = Vector2.ZERO)
		controls.add_child(button)
	interact_button = Button.new()
	interact_button.text = "INTERACT"
	interact_button.custom_minimum_size = Vector2(150, 62)
	interact_button.position = Vector2(1080, 570)
	interact_button.pressed.connect(_interact)
	ui_layer.add_child(interact_button)

func _interact() -> void:
	if ending_reached:
		return
	var nearest := player_position.distance_to(evidence_position) if not evidence_found else 99999.0
	if player_position.distance_to(intercom_position) < nearest:
		nearest = player_position.distance_to(intercom_position)
		if nearest < INTERACT_DISTANCE:
			_show_message("INTERCOM: A child's voice whispers, “You came back.”")
			return
	if not evidence_found and player_position.distance_to(evidence_position) <= INTERACT_DISTANCE:
		evidence_found = true
		_show_message("You found a wet envelope. Inside: a key and a note in your handwriting.")
		queue_redraw()
		return
	if player_position.distance_to(door_position) <= INTERACT_DISTANCE:
		if evidence_found:
			ending_reached = true
			_show_message("The key turns. The stairwell smells of rain.")
			queue_redraw()
		else:
			_show_message("The exit is locked. Something is missing.")
		return
	_show_message("Nothing to interact with here.")

func _show_message(value: String) -> void:
	message_label.text = value
	message_timer = 5.5

func _update_status() -> void:
	status_label.text = "EVIDENCE  %d/1     %s" % [1 if evidence_found else 0, "EXIT OPEN" if evidence_found else "FIND A WAY OUT"]
