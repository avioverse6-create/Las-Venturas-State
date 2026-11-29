extends Control

var elapsed := 0.0
var progress := 0.0
var title_label: Label
var status_label: Label

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_build_screen()

func _build_screen() -> void:
	var bg := ColorRect.new()
	bg.color = Color("#101b27")
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var art := Control.new()
	art.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	art.draw.connect(_draw_winter_art.bind(art))
	add_child(art)

	var shade := ColorRect.new()
	shade.color = Color(0.02, 0.05, 0.09, 0.34)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(shade)

	var content := VBoxContainer.new()
	content.set_anchors_preset(Control.PRESET_CENTER)
	content.position = Vector2(-210, -85)
	content.size = Vector2(420, 170)
	content.alignment = BoxContainer.ALIGNMENT_CENTER
	content.add_theme_constant_override("separation", 14)
	add_child(content)

	title_label = Label.new()
	title_label.text = "LAS VENTURAS STATE"
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_label.add_theme_font_size_override("font_size", 30)
	title_label.add_theme_color_override("font_color", Color.WHITE)
	content.add_child(title_label)

	status_label = Label.new()
	status_label.text = "ЗАГРУЗКА ЗИМНЕГО МИРА"
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status_label.add_theme_font_size_override("font_size", 12)
	status_label.add_theme_color_override("font_color", Color("#d6e5f1"))
	content.add_child(status_label)

	var bar_bg := Panel.new()
	bar_bg.custom_minimum_size = Vector2(240, 5)
	bar_bg.add_theme_stylebox_override("panel", _flat_style(Color(1, 1, 1, 0.22), 4))
	content.add_child(bar_bg)
	var bar := ProgressBar.new()
	bar.name = "Progress"
	bar.custom_minimum_size = Vector2(240, 5)
	bar.show_percentage = false
	bar.max_value = 100
	bar.add_theme_stylebox_override("background", _flat_style(Color(1, 1, 1, 0.15), 4))
	bar.add_theme_stylebox_override("fill", _flat_style(Color("#e8f4ff"), 4))
	bar_bg.add_child(bar)
	bar.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

func _flat_style(color: Color, radius: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.corner_radius_top_left = radius
	style.corner_radius_top_right = radius
	style.corner_radius_bottom_left = radius
	style.corner_radius_bottom_right = radius
	return style

func _draw_winter_art(_control: Control) -> void:
	var size := get_viewport_rect().size
	var horizon := size.y * 0.61
	_control.draw_rect(Rect2(Vector2.ZERO, size), Color("#263d50"))
	_control.draw_colored_polygon(PackedVector2Array([
		Vector2(0, horizon + 40), Vector2(size.x * 0.18, size.y * 0.29),
		Vector2(size.x * 0.37, horizon + 10), Vector2(size.x * 0.57, size.y * 0.22),
		Vector2(size.x * 0.77, horizon + 8), Vector2(size.x, size.y * 0.34),
		Vector2(size.x, size.y), Vector2(0, size.y)
	]), Color("#d8e6ee"))
	_control.draw_colored_polygon(PackedVector2Array([
		Vector2(0, horizon + 75), Vector2(size.x * 0.23, size.y * 0.45),
		Vector2(size.x * 0.43, horizon + 45), Vector2(size.x * 0.69, size.y * 0.42),
		Vector2(size.x, horizon + 25), Vector2(size.x, size.y), Vector2(0, size.y)
	]), Color("#a9c1d0"))
	_control.draw_rect(Rect2(0, horizon + 120, size.x, size.y - horizon), Color("#e7eef2"))

func _process(delta: float) -> void:
	elapsed += delta
	progress = minf(100.0, progress + delta * 62.0)
	var bar := get_node_or_null("VBoxContainer/Progress") as ProgressBar
	if bar:
		bar.value = progress
	if elapsed > 1.8:
		get_tree().change_scene_to_file("res://scenes/main.tscn")
