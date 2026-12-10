@tool
extends Control

@onready var grid: GridContainer = $ScrollContainer/VBoxContainer/SizeGrid

const SAMPLE := "ABCDEFG abcdefg 0123 !?."

func _ready():
	get_window().size_changed.connect(_update_grid)
	await get_tree().process_frame
	_build_grid()
	_update_grid()

func _unhandled_input(event):
	if event is InputEventKey and event.pressed and event.keycode == KEY_F11:
		var current_mode = DisplayServer.window_get_mode()
		if current_mode == DisplayServer.WINDOW_MODE_FULLSCREEN:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
		else:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)

func _build_grid():
	for child in grid.get_children():
		child.queue_free()

	var fonts := [
		{"name": "Super12Black", "path": "res://Font/Super12Black.fnt", "base": 12},
		{"name": "Super12White", "path": "res://Font/Super12White.fnt", "base": 12},
		{"name": "Venice16", "path": "res://Font/Venice16.fnt", "base": 16},
	]
	var scales := [1, 2, 4]

	# Header row
	_add_header("Font")
	for s in scales:
		_add_header("x%d" % s)

	for entry in fonts:
		var font_res: Font = load(entry.path)
		var name_label := Label.new()
		var status := "OK" if font_res else "LOAD FAILED"
		name_label.text = "%s\n(base %d)\n%s" % [entry.name, entry.base, status]
		grid.add_child(name_label)

		for s in scales:
			var cell := VBoxContainer.new()
			cell.size_flags_horizontal = Control.SIZE_EXPAND_FILL

			var sample := Label.new()
			sample.text = SAMPLE
			sample.autowrap_mode = TextServer.AUTOWRAP_OFF
			var font_size: int = entry.base * s
			if font_res:
				sample.add_theme_font_override("font", font_res)
			sample.add_theme_font_size_override("font_size", font_size)
			sample.set_meta("font_res", font_res)
			sample.set_meta("font_name", entry.name)
			sample.set_meta("font_size", font_size)
			sample.set_meta("scale", s)

			# Neutral background so both black and white fonts are visible.
			var panel := PanelContainer.new()
			var sb := StyleBoxFlat.new()
			sb.bg_color = Color(0.75, 0.75, 0.75)
			sb.content_margin_left = 4
			sb.content_margin_right = 4
			sb.content_margin_top = 4
			sb.content_margin_bottom = 4
			panel.add_theme_stylebox_override("panel", sb)
			panel.add_child(sample)

			var metrics := Label.new()
			metrics.autowrap_mode = TextServer.AUTOWRAP_OFF
			metrics.text = "loading..."

			cell.add_child(panel)
			cell.add_child(metrics)
			cell.set_meta("sample", sample)
			cell.set_meta("metrics", metrics)
			grid.add_child(cell)

func _add_header(text: String) -> void:
	var l := Label.new()
	l.text = text
	grid.add_child(l)

func _update_grid():
	if not is_instance_valid(grid):
		return
	for cell in grid.get_children():
		if not cell.has_meta("sample"):
			continue
		var sample: Label = cell.get_meta("sample")
		var metrics: Label = cell.get_meta("metrics")
		var font: Font = sample.get_meta("font_res")
		var font_size: int = sample.get_meta("font_size")
		var font_name: String = sample.get_meta("font_name")
		var font_scale: int = sample.get_meta("scale")
		if font == null:
			metrics.text = "size=%d\nFONT LOAD FAILED" % font_size
			print("--- %s x%s --- LOAD FAILED ---" % [font_name, font_scale])
			continue
		var string_size := font.get_string_size(sample.text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size)
		var font_height := font.get_height(font_size)
		var ascent := font.get_ascent(font_size)
		var descent := font.get_descent(font_size)
		metrics.text = "size=%d\nmeasured=%dx%d\nheight=%d (a=%d d=%d)" % [
			font_size, int(string_size.x), int(string_size.y), font_height, ascent, descent
		]
		print("--- %s x%s --- size=%d measured=%s height=%d ascent=%d descent=%d" % [
			font_name, font_scale, font_size, string_size, font_height, ascent, descent
		])
