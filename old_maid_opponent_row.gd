extends HBoxContainer

const GOLD := Color(0.83, 0.68, 0.21, 1.0)
const DIM := Color(0.5, 0.47, 0.42, 0.6)
const GLASS_BG := Color(0.07, 0.08, 0.1, 0.6)

# data: Array of {"label": String, "count": int, "active": bool}
func refresh(data: Array) -> void:
	for child in get_children():
		child.queue_free()
	for entry in data:
		add_child(_build_card(entry))

func _build_card(entry: Dictionary) -> Control:
	var panel := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = GLASS_BG
	style.set_corner_radius_all(10)
	style.set_content_margin_all(8)
	if entry.active:
		style.border_color = GOLD
		style.set_border_width_all(1)
	panel.add_theme_stylebox_override("panel", style)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 2)

	var name_label := Label.new()
	name_label.text = entry.label
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_label.add_theme_color_override("font_color", GOLD if entry.active else DIM)
	name_label.add_theme_font_size_override("font_size", 14)
	vbox.add_child(name_label)

	var count_label := Label.new()
	count_label.text = ("%d lá" % entry.count) if entry.active else "ra khỏi ván"
	count_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	count_label.add_theme_color_override("font_color", Color(0.95, 0.94, 0.9, 1) if entry.active else DIM)
	count_label.add_theme_font_size_override("font_size", 13)
	vbox.add_child(count_label)

	panel.add_child(vbox)
	return panel
