@tool
extends Control

const FONTS := [
	{"name": "Super12White", "path": "res://Font/Super12White.fnt", "base": 12, "tintable": true},
	{"name": "Super12Black", "path": "res://Font/Super12Black.fnt", "base": 12, "tintable": false},
	{"name": "Venice16",     "path": "res://Font/Venice16.fnt",     "base": 16, "tintable": true},
]

const STRINGS := [
	"Bitmap Fonts!",
	"The quick brown fox jumps over the lazy dog",
	"ABCDEFGHIJKLM",
	"NOPQRSTUVWXYZ",
	"abcdefghijklm",
	"nopqrstuvwxyz",
	"0123456789",
	"Hello, World!",
	"Godot 4",
	"Pixel Perfect",
	"TINTED",
	"Super12White",
	"Super12Black",
	"Venice16",
	"*.fnt + *.png",
	"Sharp & Clean",
	"Retro Style",
	"Game UI",
	"Score: 99999",
	"HP 100/100",
	"LEVEL UP!",
	"Press Start",
	"~!@#$%^&*()_+",
	"Pack my box with five dozen liquor jugs",
	"Sphinx of black quartz, judge my vow",
	"How vexingly quick daft zebras jump",
]

const PALETTE := [
	Color(1.0, 1.0, 1.0),
	Color(1.0, 0.95, 0.75),
	Color(1.0, 0.85, 0.3),
	Color(1.0, 0.6, 0.4),
	Color(1.0, 0.45, 0.6),
	Color(0.9, 0.55, 1.0),
	Color(0.6, 0.7, 1.0),
	Color(0.45, 0.9, 1.0),
	Color(0.5, 1.0, 0.75),
	Color(0.75, 1.0, 0.45),
	Color(1.0, 0.75, 0.6),
	Color(0.8, 0.85, 1.0),
	Color(0.95, 0.9, 1.0),
]

@export var seed_value: int = 1337
@export var count: int = 140

func _ready():
	_build()

func _notification(what):
	if what == NOTIFICATION_RESIZED:
		# Rebuild on resize so it fills the screen.
		if is_node_ready():
			_build()

func _build():
	# Clear previous generated labels (keep Background).
	for child in get_children():
		if child.name != "Background":
			child.queue_free()

	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value

	var area_size := size
	if area_size.x <= 0 or area_size.y <= 0:
		area_size = get_viewport_rect().size

	var loaded := []
	for f in FONTS:
		var res: Font = load(f.path)
		loaded.append({
			"name": f.name,
			"res": res,
			"base": f.base,
			"tintable": f.tintable,
		})

	for i in range(count):
		var entry = loaded[rng.randi_range(0, loaded.size() - 1)]
		var label := Label.new()
		label.text = STRINGS[rng.randi_range(0, STRINGS.size() - 1)]
		label.autowrap_mode = TextServer.AUTOWRAP_OFF

		if entry.res:
			label.add_theme_font_override("font", entry.res)

		# Mix of sizes: mostly 1-3x, occasional bigger hero.
		var scale_mul := 1
		var roll := rng.randf()
		if roll < 0.10:
			scale_mul = 5
		elif roll < 0.25:
			scale_mul = 3
		elif roll < 0.55:
			scale_mul = 2
		else:
			scale_mul = 1
		label.add_theme_font_size_override("font_size", entry.base * scale_mul)

		var tint: Color = PALETTE[rng.randi_range(0, PALETTE.size() - 1)]
		# For the non-tintable dark font, use modulate on light-ish colors only
		# so it stays visible; otherwise keep it dark for variety.
		if entry.tintable:
			label.add_theme_color_override("font_color", tint)
		else:
			# Super12Black: visible as dark text; give it a light/dark mix via modulate
			# to add some variety without pretending it tints.
			if tint.get_luminance() < 0.25:
				label.add_theme_color_override("font_color", Color(0.15, 0.15, 0.15))
				label.modulate = Color(1, 1, 1, 0.9)
			else:
				label.add_theme_color_override("font_color", Color(0.1, 0.1, 0.1))
				label.modulate = Color(tint.r, tint.g, tint.b, 0.95)

		# Random position (allow some overflow so it feels packed).
		var margin := 80.0
		label.position = Vector2(
			rng.randf_range(-margin, area_size.x - margin),
			rng.randf_range(-margin, area_size.y - margin)
		)

		# Random rotation.
		label.rotation_degrees = rng.randf_range(-35.0, 35.0)

		# Slight random alpha variation for depth.
		var a := rng.randf_range(0.75, 1.0)
		label.modulate.a = label.modulate.a * a

		# Randomly bring some to front by order (later = on top) - already natural.
		add_child(label)

func _unhandled_input(event):
	if event is InputEventKey and event.pressed:
		if event.keycode == KEY_F11:
			var current_mode = DisplayServer.window_get_mode()
			if current_mode == DisplayServer.WINDOW_MODE_FULLSCREEN:
				DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
			else:
				DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
		elif event.keycode == KEY_SPACE:
			# Re-roll with a new seed for a different layout.
			seed_value = randi()
			_build()
