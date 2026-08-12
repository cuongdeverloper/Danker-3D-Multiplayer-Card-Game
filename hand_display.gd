extends Control
signal hand_updated
var selected_cards: Array[TextureRect] = []
var card_data_map: Dictionary = {}
var interactive: bool = true
const CARD_SIZE := Vector2(80, 120)
const MAX_SPREAD_DEG := 26.0
const CARD_SPACING := 46.0

func display_hand(cards: Array) -> void:
	_clear_children()
	selected_cards.clear()
	card_data_map.clear()
	for i in range(cards.size()):
		var card = cards[i]
		var texture_rect := TextureRect.new()
		var tex := load(card.get_texture_path())
		texture_rect.texture = tex
		texture_rect.custom_minimum_size = CARD_SIZE
		texture_rect.size = CARD_SIZE
		texture_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		texture_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		texture_rect.pivot_offset = CARD_SIZE / 2.0
		texture_rect.mouse_filter = Control.MOUSE_FILTER_STOP if interactive else Control.MOUSE_FILTER_IGNORE
		texture_rect.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		texture_rect.gui_input.connect(_on_card_input.bind(texture_rect))
		texture_rect.mouse_entered.connect(_on_card_hover.bind(texture_rect, true))
		texture_rect.mouse_exited.connect(_on_card_hover.bind(texture_rect, false))
		card_data_map[texture_rect] = card
		add_child(texture_rect)
	_relayout()
	await get_tree().process_frame
	hand_updated.emit()

# Tính lại vị trí/góc xoè quạt cho các lá CÒN LẠI theo đúng số lượng hiện tại,
# tránh lá bài mang vị trí cũ (tính theo tay bài trước khi đánh) bị lệch/tụt xuống.
func _relayout() -> void:
	var cards := get_children()
	var count := cards.size()
	var mid := (count - 1) / 2.0
	for i in range(count):
		var texture_rect: TextureRect = cards[i]
		var offset: float = i - mid
		var t: float = 0.0
		if count > 1:
			t = offset / mid
		texture_rect.rotation_degrees = t * MAX_SPREAD_DEG * 0.5
		var arc_lift: float = abs(t) * abs(t) * 18.0
		texture_rect.position = Vector2(size.x / 2.0 + offset * CARD_SPACING - CARD_SIZE.x / 2.0, arc_lift)
		texture_rect.set_meta("base_y", arc_lift)
		texture_rect.z_index = i

func _clear_children() -> void:
	for child in get_children():
		remove_child(child)
		child.queue_free()

func _on_card_input(event: InputEvent, card_node: TextureRect) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_toggle_select(card_node)

func _on_card_hover(card_node: TextureRect, entered: bool) -> void:
	if card_node in selected_cards:
		return
	var tween := create_tween()
	tween.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	var base_y: float = card_node.get_meta("base_y", card_node.position.y)
	card_node.set_meta("base_y", base_y)
	var target_y := base_y - 14.0 if entered else base_y
	tween.tween_property(card_node, "position:y", target_y, 0.12)

func _toggle_select(card_node: TextureRect) -> void:
	var tween := create_tween()
	tween.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	var base_y: float = card_node.get_meta("base_y", card_node.position.y)
	card_node.set_meta("base_y", base_y)
	if card_node in selected_cards:
		selected_cards.erase(card_node)
		tween.tween_property(card_node, "position:y", base_y, 0.15)
		tween.parallel().tween_property(card_node, "modulate", Color(1, 1, 1, 1), 0.15)
	else:
		selected_cards.append(card_node)
		tween.tween_property(card_node, "position:y", base_y - 32.0, 0.15)
		tween.parallel().tween_property(card_node, "modulate", Color(1.0, 0.9, 0.55, 1.0), 0.15)

func get_selected_card_data() -> Array:
	var result: Array[CardData] = []
	for node in selected_cards:
		result.append(card_data_map[node])
	return result

func clear_hand() -> void:
	_clear_children()
	selected_cards.clear()
	card_data_map.clear()
	hand_updated.emit()

func remove_played_cards() -> void:
	for node in selected_cards:
		remove_child(node)
		node.queue_free()
		card_data_map.erase(node)
	selected_cards.clear()
	_relayout()
	hand_updated.emit()

func get_remaining_count() -> int:
	return card_data_map.size()

func set_cards_interactive(enabled: bool) -> void:
	interactive = enabled
	for child in get_children():
		if child is Control:
			child.mouse_filter = Control.MOUSE_FILTER_STOP if enabled else Control.MOUSE_FILTER_IGNORE
