extends CanvasLayer

var move_vector := Vector2.ZERO
var joystick_active := false
var joystick_touch := -1
var joystick: Control
var look_area: Control
var look_touch := -1
var look_active := false
var look_delta := Vector2.ZERO
var money_label: Label
var health_fill: ColorRect
var armor_fill: ColorRect
var jump_requested := false
var sprint_active := false

func _ready() -> void:
	_build_hud()
	get_viewport().size_changed.connect(_layout_hud)

func _build_hud() -> void:
	var root := Control.new()
	root.name = "HUD"
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_PASS
	add_child(root)

	look_area = Control.new()
	look_area.name = "CameraLookArea"
	look_area.anchor_left = 0.5
	look_area.anchor_right = 1.0
	look_area.anchor_top = 0.0
	look_area.anchor_bottom = 1.0
	look_area.mouse_filter = Control.MOUSE_FILTER_STOP
	look_area.gui_input.connect(_on_look_input)
	root.add_child(look_area)

	var panel := Panel.new()
	panel.name = "StatusPanel"
	panel.position = Vector2(-206, 22)
	panel.anchor_left = 1.0
	panel.anchor_right = 1.0
	panel.size = Vector2(184, 116)
	panel.add_theme_stylebox_override("panel", _panel_style())
	root.add_child(panel)

	var top := HBoxContainer.new()
	top.position = Vector2(12, 8)
	top.size = Vector2(160, 34)
	panel.add_child(top)
	var fist := Label.new()
	fist.text = "✊"
	fist.add_theme_font_size_override("font_size", 22)
	fist.add_theme_color_override("font_color", Color("#f3f5f7"))
	top.add_child(fist)
	money_label = Label.new()
	money_label.text = "€ 1 250"
	money_label.add_theme_font_size_override("font_size", 18)
	money_label.add_theme_color_override("font_color", Color("#e9f2f7"))
	top.add_child(money_label)

	var health_title := Label.new()
	health_title.text = "ЗДОРОВЬЕ"
	health_title.position = Vector2(12, 51)
	health_title.add_theme_font_size_override("font_size", 9)
	health_title.add_theme_color_override("font_color", Color("#c6d3dc"))
	panel.add_child(health_title)
	health_fill = _make_bar(panel, Vector2(12, 66), Color("#d64c4c"), 1.0)

	var armor_title := Label.new()
	armor_title.text = "БРОНЯ"
	armor_title.position = Vector2(12, 84)
	armor_title.add_theme_font_size_override("font_size", 9)
	armor_title.add_theme_color_override("font_color", Color("#c6d3dc"))
	panel.add_child(armor_title)
	armor_fill = _make_bar(panel, Vector2(12, 98), Color("#6a9ec5"), 0.72)

	joystick = Control.new()
	joystick.name = "Joystick"
	joystick.position = Vector2(26, -190)
	joystick.anchor_top = 1.0
	joystick.anchor_bottom = 1.0
	joystick.size = Vector2(154, 154)
	joystick.mouse_filter = Control.MOUSE_FILTER_STOP
	joystick.draw.connect(_draw_joystick)
	joystick.gui_input.connect(_on_joystick_input)
	root.add_child(joystick)

	var jump_button := Button.new()
	jump_button.text = "ПРЫЖОК"
	jump_button.position = Vector2(-142, -112)
	jump_button.anchor_left = 1.0
	jump_button.anchor_right = 1.0
	jump_button.anchor_top = 1.0
	jump_button.anchor_bottom = 1.0
	jump_button.size = Vector2(112, 52)
	jump_button.add_theme_font_size_override("font_size", 11)
	jump_button.add_theme_stylebox_override("normal", _button_style())
	jump_button.add_theme_stylebox_override("pressed", _button_style(Color("#526d80")))
	jump_button.button_down.connect(_on_jump_down)
	root.add_child(jump_button)

	var sprint_button := Button.new()
	sprint_button.text = "БЕГ"
	sprint_button.position = Vector2(-142, -174)
	sprint_button.anchor_left = 1.0
	sprint_button.anchor_right = 1.0
	sprint_button.anchor_top = 1.0
	sprint_button.anchor_bottom = 1.0
	sprint_button.size = Vector2(112, 48)
	sprint_button.add_theme_font_size_override("font_size", 11)
	sprint_button.add_theme_stylebox_override("normal", _button_style())
	sprint_button.add_theme_stylebox_override("pressed", _button_style(Color("#526d80")))
	sprint_button.button_down.connect(_on_sprint_down)
	sprint_button.button_up.connect(_on_sprint_up)
	root.add_child(sprint_button)

func _on_jump_down() -> void:
	jump_requested = true

func _on_sprint_down() -> void:
	sprint_active = true

func _on_sprint_up() -> void:
	sprint_active = false

func consume_jump_request() -> bool:
	var requested := jump_requested
	jump_requested = false
	return requested

func is_sprint_active() -> bool:
	return sprint_active

func _layout_hud() -> void:
	if joystick:
		joystick.queue_redraw()

func _on_look_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed and look_touch == -1:
			look_touch = event.index
			look_active = true
		elif not event.pressed and event.index == look_touch:
			look_touch = -1
			look_active = false
	elif event is InputEventScreenDrag and event.index == look_touch:
		look_delta += event.relative
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		look_active = event.pressed
	elif event is InputEventMouseMotion and look_active:
		look_delta += event.relative

func consume_look_delta() -> Vector2:
	var result := look_delta
	look_delta = Vector2.ZERO
	return result

func _panel_style() -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = Color(0.035, 0.055, 0.075, 0.82)
	s.border_color = Color(0.78, 0.86, 0.92, 0.48)
	s.set_border_width_all(1)
	s.set_corner_radius_all(7)
	return s

func _button_style(color := Color(0.05, 0.08, 0.11, 0.78)) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = color
	s.border_color = Color(0.8, 0.88, 0.94, 0.58)
	s.set_border_width_all(1)
	s.set_corner_radius_all(28)
	return s

func _make_bar(parent: Control, pos: Vector2, color: Color, amount: float) -> ColorRect:
	var back := ColorRect.new()
	back.position = pos
	back.size = Vector2(158, 7)
	back.color = Color(0.8, 0.86, 0.9, 0.22)
	parent.add_child(back)
	var fill := ColorRect.new()
	fill.size = Vector2(158 * amount, 7)
	fill.color = color
	back.add_child(fill)
	return fill

func _draw_joystick() -> void:
	var center := joystick.size * 0.5
	joystick.draw_circle(center, 70.0, Color(0.04, 0.07, 0.10, 0.48))
	joystick.draw_arc(center, 70.0, 0.0, TAU, 64, Color(0.86, 0.93, 0.97, 0.65), 2.0)
	var knob := center + move_vector * 42.0
	joystick.draw_circle(knob, 31.0, Color(0.76, 0.85, 0.91, 0.26))
	joystick.draw_arc(knob, 31.0, 0.0, TAU, 48, Color(0.95, 0.98, 1.0, 0.72), 2.0)

func _on_joystick_input(event: InputEvent) -> void:
	var center := joystick.size * 0.5
	if event is InputEventScreenTouch:
		if event.pressed and joystick_touch == -1:
			joystick_touch = event.index
			joystick_active = true
			_update_stick(event.position, center)
		elif not event.pressed and event.index == joystick_touch:
			joystick_touch = -1
			joystick_active = false
			move_vector = Vector2.ZERO
			joystick.queue_redraw()
	elif event is InputEventScreenDrag and event.index == joystick_touch:
		_update_stick(event.position, center)
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		joystick_active = event.pressed
		if not event.pressed:
			move_vector = Vector2.ZERO
			joystick.queue_redraw()
	elif event is InputEventMouseMotion and joystick_active:
		_update_stick(event.position, center)

func _update_stick(local_position: Vector2, center: Vector2) -> void:
	move_vector = ((local_position - center) / 54.0).limit_length(1.0)
	joystick.queue_redraw()

func get_move_vector() -> Vector2:
	return move_vector
