extends HBoxContainer

func show_cards(cards: Array) -> void:
	for child in get_children():
		child.queue_free()

	for card in cards:
		var texture_rect := TextureRect.new()
		var tex := load(card.get_texture_path())
		texture_rect.texture = tex
		texture_rect.custom_minimum_size = Vector2(70, 105)
		texture_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		texture_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		add_child(texture_rect)

	_update_frame_visibility(not cards.is_empty())

# Khung "BÀI TRÊN BÀN" chỉ hiện khi thật sự có bài, tránh 1 ô trống to giữa màn hình
func _update_frame_visibility(show_frame: bool) -> void:
	var card_ui := get_parent().get_parent()
	if not card_ui:
		return
	var backdrop: CanvasItem = card_ui.get_node_or_null("PlayedCardsBackdrop")
	if backdrop:
		backdrop.visible = show_frame
	var caption: CanvasItem = card_ui.get_node_or_null("PlayedCardsCaption")
	if caption:
		caption.visible = show_frame
