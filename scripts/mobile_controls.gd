extends Control
var stick_touch := -1
var look_touch := -1
var action_touches := {}
var stick_origin := Vector2.ZERO
var stick_vector := Vector2.ZERO
var look_last_position := Vector2.ZERO
var jump_pressed := false
var pulse_pressed := false
var sprint_pressed := false
var scan_pressed := false
var shoot_pressed := false
var stick_radius := 78.0
func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	set_process_input(true)
func _input(event: InputEvent) -> void:
	# Explicit casts keep Godot's static analyser from treating touch events
	# as the generic InputEvent type when reading their position/index fields.
	if event is InputEventScreenTouch:
		var touch_event := event as InputEventScreenTouch
		if touch_event.pressed:
			_handle_touch_start(touch_event.index, touch_event.position)
		else:
			_handle_touch_end(touch_event.index)
	elif event is InputEventScreenDrag:
		var drag_event := event as InputEventScreenDrag
		if drag_event.index == stick_touch:
			stick_vector = ((drag_event.position - stick_origin) / stick_radius).limit_length(1.0)
		elif drag_event.index == look_touch:
			var movement: Vector2 = drag_event.position - look_last_position
			look_last_position = drag_event.position
			var player := get_tree().get_first_node_in_group("player")
			if player and player.has_method("apply_touch_look"):
				player.apply_touch_look(movement)
func _handle_touch_start(index: int, pos: Vector2) -> void:
	var size := get_viewport_rect().size
	if pos.x < size.x * 0.48 and stick_touch == -1:
		stick_touch = index
		stick_origin = pos
		stick_vector = Vector2.ZERO
	elif pos.x > size.x * 0.78 and pos.y > size.y * 0.76:
		jump_pressed = true
		action_touches[index] = "jump"
	elif pos.x > size.x * 0.78 and pos.y > size.y * 0.56:
		pulse_pressed = true
		action_touches[index] = "pulse"
	elif pos.x > size.x * 0.78 and pos.y > size.y * 0.36:
		sprint_pressed = true
		action_touches[index] = "sprint"
	elif pos.x > size.x * 0.78 and pos.y < size.y * 0.18:
		shoot_pressed = true
		action_touches[index] = "shoot"
	elif pos.x > size.x * 0.78 and pos.y > size.y * 0.18:
		scan_pressed = true
		action_touches[index] = "scan"
	elif pos.x >= size.x * 0.48 and look_touch == -1:
		look_touch = index
		look_last_position = pos
func _handle_touch_end(index: int) -> void:
	if index == stick_touch:
		stick_touch = -1
		stick_vector = Vector2.ZERO
	if index == look_touch:
		look_touch = -1
	if action_touches.has(index):
		var action: String = action_touches[index]
		match action:
			"jump": jump_pressed = false
			"pulse": pulse_pressed = false
			"sprint": sprint_pressed = false
			"scan": scan_pressed = false
			"shoot": shoot_pressed = false
		action_touches.erase(index)
func _process(_delta: float) -> void:
	_set_action("move_left", stick_vector.x < -0.18)
	_set_action("move_right", stick_vector.x > 0.18)
	_set_action("move_forward", stick_vector.y < -0.18)
	_set_action("move_back", stick_vector.y > 0.18)
	_set_action("jump", jump_pressed)
	_set_action("pulse", pulse_pressed)
	_set_action("sprint", sprint_pressed)
	_set_action("scan", scan_pressed)
	_set_action("shoot", shoot_pressed)
	queue_redraw()
func _set_action(action: String, pressed: bool) -> void:
	if pressed:
		if not Input.is_action_pressed(action):
			Input.action_press(action)
	else:
		if Input.is_action_pressed(action):
			Input.action_release(action)
func _draw() -> void:
	var size := get_viewport_rect().size
	var base := stick_origin if stick_touch != -1 else Vector2(125, size.y - 130)
	draw_circle(base, stick_radius, Color(0.2, 0.65, 0.85, 0.18))
	draw_arc(base, stick_radius, 0, TAU, 48, Color(0.4, 0.82, 1.0, 0.55), 3.0)
	var knob := base + stick_vector * stick_radius * 0.55
	draw_circle(knob, 31, Color(0.35, 0.8, 1.0, 0.55))
	_draw_button(Vector2(size.x - 92, size.y - 105), "SALTO", jump_pressed)
	_draw_button(Vector2(size.x - 92, size.y - 220), "PULSO", pulse_pressed)
	_draw_button(Vector2(size.x - 92, size.y - 335), "CORRER", sprint_pressed)
	_draw_button(Vector2(size.x - 92, size.y - 500), "SCAN", scan_pressed)
	_draw_button(Vector2(size.x - 92, 95), "FIRE", shoot_pressed)
	draw_line(Vector2(size.x * 0.5 - 8, size.y * 0.5), Vector2(size.x * 0.5 + 8, size.y * 0.5), Color(0.65, 0.9, 1.0, 0.8), 2.0)
	draw_line(Vector2(size.x * 0.5, size.y * 0.5 - 8), Vector2(size.x * 0.5, size.y * 0.5 + 8), Color(0.65, 0.9, 1.0, 0.8), 2.0)
	var player := get_tree().get_first_node_in_group("player")
	if player:
		var info := "VIDA %d   ENERGIA %d   CRISTALES %d" % [int(player.health), int(player.energy), int(player.crystals)]
		draw_string(ThemeDB.fallback_font, Vector2(28, 42), info, HORIZONTAL_ALIGNMENT_LEFT, 520, 18, Color(0.72, 0.92, 1.0, 0.95))
	draw_string(ThemeDB.fallback_font, Vector2(size.x * 0.48, 38), "DESLIZA PARA MIRAR", HORIZONTAL_ALIGNMENT_LEFT, 240, 14, Color(0.65, 0.85, 0.95, 0.7))
func _draw_button(center: Vector2, label: String, active: bool) -> void:
	var fill := Color(0.1, 0.7, 0.95, 0.5) if active else Color(0.08, 0.22, 0.3, 0.48)
	draw_circle(center, 43, fill)
	draw_arc(center, 43, 0, TAU, 40, Color(0.45, 0.85, 1.0, 0.8), 3.0)
	draw_string(ThemeDB.fallback_font, center + Vector2(-35, 6), label, HORIZONTAL_ALIGNMENT_CENTER, 70, 13, Color.WHITE)
