extends CanvasLayer

const GOLD := Color(0.83, 0.68, 0.21, 1.0)
const GOLD_BRIGHT := Color(0.95, 0.8, 0.35, 1.0)
const GLASS_BG := Color(0.07, 0.08, 0.1, 0.6)

func _ready() -> void:
	var root := get_tree().current_scene
	var hand_container: Control = root.find_child("HandContainer", true, false)
	var card_row: Control = root.find_child("CardRow", true, false)
	var hand_bg: Control = root.find_child("HandBackground", true, false)
	if hand_container and card_row and hand_bg:
		var parent := hand_container.get_parent()
		if hand_bg.get_parent() != parent:
			hand_bg.get_parent().remove_child(hand_bg)
			parent.add_child(hand_bg)
		parent.move_child(hand_bg, hand_container.get_index())
		hand_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_sync_bg_rect(hand_bg, card_row)
		card_row.hand_updated.connect(func(): _sync_bg_rect(hand_bg, card_row))
		_style_panel(hand_bg)
	else:
		print("UI Theme: khong tim thay HandContainer/CardRow/HandBackground")
	_style_label(root.find_child("TurnStatusLabel", true, false))
	_style_label(root.find_child("ControlsHint", true, false), 13)
	_style_panel(root.find_child("HistoryPanel", true, false))
	_style_panel(root.find_child("PlayedCardsBackdrop", true, false))
	_style_hint_button(root.find_child("HintToggleButton", true, false))

func _sync_bg_rect(bg: Control, card_row: Control) -> void:
	if card_row.get_child_count() == 0:
		bg.visible = false
		return
	bg.visible = true
	var pad := 18.0
	var first: Control = card_row.get_child(0)
	var last: Control = card_row.get_child(card_row.get_child_count() - 1)
	var top_left: Vector2 = first.global_position
	var bottom_right: Vector2 = last.global_position + last.size
	bg.global_position = top_left - Vector2(pad, pad)
	bg.size = (bottom_right - top_left) + Vector2(pad * 2, pad * 2)

func _style_panel(panel: Control) -> void:
	if panel == null:
		return
	panel.modulate = Color(1, 1, 1, 1)
	var style := StyleBoxFlat.new()
	style.bg_color = GLASS_BG
	style.set_corner_radius_all(20)
	style.border_color = GOLD
	style.set_border_width_all(2)
	style.set_content_margin_all(14)
	style.shadow_color = Color(0, 0, 0, 0.35)
	style.shadow_size = 10
	style.anti_aliasing = true
	panel.add_theme_stylebox_override("panel", style)

func _style_hint_button(button: Button) -> void:
	if button == null:
		return
	var normal := StyleBoxFlat.new()
	normal.bg_color = GLASS_BG
	normal.set_corner_radius_all(10)
	normal.border_color = GOLD
	normal.set_border_width_all(2)
	normal.set_content_margin_all(8)
	button.add_theme_stylebox_override("normal", normal)

	var hover := StyleBoxFlat.new()
	hover.bg_color = Color(0.15, 0.16, 0.12, 0.85)
	hover.set_corner_radius_all(10)
	hover.border_color = GOLD_BRIGHT
	hover.set_border_width_all(2)
	hover.set_content_margin_all(8)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("pressed", hover)

	button.add_theme_color_override("font_color", GOLD_BRIGHT)
	button.add_theme_font_size_override("font_size", 15)

func _style_label(label: Label, font_size: int = 24) -> void:
	if label == null:
		return
	var style := StyleBoxFlat.new()
	style.bg_color = GLASS_BG
	style.set_corner_radius_all(14)
	style.border_color = GOLD
	style.set_border_width_all(2)
	style.set_content_margin_all(14)
	style.shadow_color = Color(0, 0, 0, 0.3)
	style.shadow_size = 6
	label.add_theme_stylebox_override("normal", style)
	label.add_theme_color_override("font_color", GOLD_BRIGHT)
	label.add_theme_font_size_override("font_size", font_size)
