@tool
extends Control

# Side-by-side demo of the three BMFont "Scaling Mode" import values.
# All three fonts are identical copies of Venice19.fnt; only their
# *.fnt.import [params] scaling_mode differs (0, 1, 2).

const SAMPLE := "Sphinx 1234 !?."

const MODES := [
	{
		"name": "0  Disabled - never scales",
		"path": "res://Font/scale_disabled/Venice19.fnt",
		"note": "Glyphs stay at the native 19 px no matter what size you ask for.",
	},
	{
		"name": "1  Enabled (Integer) - crisp steps",
		"path": "res://Font/scale_integer/Venice19.fnt",
		"note": "round(asked / 19): 29 px rounds to 2x, so glyphs draw at 38 px.",
	},
	{
		"name": "2  Enabled (Fractional) - Godot default",
		"path": "res://Font/scale_fractional/Venice19.fnt",
		"note": "asked / 19 exactly: 29 px = 1.53x, so glyphs are stretched and blurry.",
	},
]

# 19 is the native size. 29 is 1.53x (the interesting one). 38 is exactly 2x.
const SIZES := [19, 29, 38]

func _ready() -> void:
	var root := VBoxContainer.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(root)

	var title := Label.new()
	title.text = "Venice19 scaling_mode comparison (native size = 19 px)"
	root.add_child(title)

	var help := Label.new()
	help.text = "Compare the middle column (29 px): 0 = tiny native glyphs, 1 = crisp 2x glyphs, 2 = stretched/blurry glyphs."
	help.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	root.add_child(help)

	for mode in MODES:
		root.add_child(HSeparator.new())

		var header := Label.new()
		header.text = String(mode["name"])
		root.add_child(header)

		var desc := Label.new()
		desc.text = String(mode["note"])
		desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		root.add_child(desc)

		var font: Font = load(String(mode["path"]))
		var row := HBoxContainer.new()
		row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		root.add_child(row)

		for size in SIZES:
			row.add_child(_make_cell(font, int(size)))

func _make_cell(font: Font, size: int) -> Control:
	var cell := VBoxContainer.new()
	cell.size_flags_horizontal = Control.SIZE_EXPAND_FILL

	var size_label := Label.new()
	size_label.text = "asked size: %d px" % size
	cell.add_child(size_label)

	var panel := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.82, 0.82, 0.82)
	sb.content_margin_left = 6
	sb.content_margin_right = 6
	sb.content_margin_top = 6
	sb.content_margin_bottom = 6
	panel.add_theme_stylebox_override("panel", sb)

	var sample := Label.new()
	if font != null:
		sample.add_theme_font_override("font", font)
		# Venice19's atlas is black glyphs on transparent, so use dark text.
		sample.add_theme_color_override("font_color", Color(0, 0, 0))
	sample.add_theme_font_size_override("font_size", size)
	sample.text = SAMPLE
	sample.autowrap_mode = TextServer.AUTOWRAP_OFF
	panel.add_child(sample)
	cell.add_child(panel)

	var metrics := Label.new()
	metrics.autowrap_mode = TextServer.AUTOWRAP_OFF
	if font == null:
		metrics.text = "FONT LOAD FAILED"
	else:
		var extents := font.get_string_size(SAMPLE, HORIZONTAL_ALIGNMENT_LEFT, -1, size)
		metrics.text = "measured %d px wide, height %d" % [int(extents.x), font.get_height(size)]
	cell.add_child(metrics)

	return cell
