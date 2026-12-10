@tool
extends Control

@onready var grid: GridContainer = $ScrollContainer/VBoxContainer/TintGrid

const SAMPLE := "The quick brown fox jumps over 0123456789!?"

const TINTS := [
	{"name": "White",     "color": Color(1.0, 1.0, 1.0)},
	{"name": "Black",     "color": Color(0.0, 0.0, 0.0)},
	{"name": "Cream",     "color": Color(1.0, 0.95, 0.8)},
	{"name": "Gold",      "color": Color(1.0, 0.85, 0.35)},
	{"name": "Mint",      "color": Color(0.6, 1.0, 0.75)},
	{"name": "Cyan",      "color": Color(0.45, 0.9, 1.0)},
	{"name": "Sky",       "color": Color(0.55, 0.7, 1.0)},
	{"name": "Lavender",  "color": Color(0.8, 0.7, 1.0)},
	{"name": "Pink",      "color": Color(1.0, 0.65, 0.8)},
	{"name": "Coral",     "color": Color(1.0, 0.55, 0.45)},
	{"name": "Peach",     "color": Color(1.0, 0.75, 0.6)},
]

const FONTS := [
	{"name": "Super12White", "path": "res://Font/Super12White.fnt", "base": 12},
	{"name": "Super12Black", "path": "res://Font/Super12Black.fnt", "base": 12},
	{"name": "Venice16",     "path": "res://Font/Venice16.fnt",     "base": 16},
]

const SCALES := [1, 2, 3]

func _ready():
	_build_grid()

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

	grid.columns = TINTS.size() + 1

	# Header row
	_add_header("Font")
	for tint in TINTS:
		_add_header(tint.name)

	for entry in FONTS:
		var font_res: Font = load(entry.path)
		for s in SCALES:
			var name_label := Label.new()
			name_label.text = "%s\nx%d (%d)" % [entry.name, s, entry.base * s]
			name_label.self_modulate = Color(0.9, 0.9, 0.9)
			grid.add_child(name_label)

			for tint in TINTS:
				var panel := PanelContainer.new()
				var sb := StyleBoxFlat.new()
				# Dark panel so tinted light fonts pop.
				sb.bg_color = Color(0.12, 0.12, 0.14)
				sb.content_margin_left = 8
				sb.content_margin_right = 8
				sb.content_margin_top = 6
				sb.content_margin_bottom = 6
				sb.corner_radius_top_left = 2
				sb.corner_radius_top_right = 2
				sb.corner_radius_bottom_left = 2
				sb.corner_radius_bottom_right = 2
				panel.add_theme_stylebox_override("panel", sb)

				var sample :Label= Label.new()
				sample.text = SAMPLE
				sample.autowrap_mode = TextServer.AUTOWRAP_OFF
				if font_res:
					sample.add_theme_font_override("font", font_res)
				sample.add_theme_font_size_override("font_size", entry.base * s)

				# Apply the tint via font_color for all fonts.
				sample.add_theme_color_override("font_color", tint.color)

				panel.add_child(sample)
				grid.add_child(panel)

func _add_header(text: String) -> void:
	var l := Label.new()
	l.text = text
	l.add_theme_color_override("font_color", Color(0.85, 0.85, 0.85))
	grid.add_child(l)
