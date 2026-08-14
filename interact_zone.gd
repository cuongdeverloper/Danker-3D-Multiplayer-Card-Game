extends Area3D
class_name InteractZone

# Bao cho GameChoiceZone (neu ban nay duoc spawn dong vao 1 map dung chung
# nhieu game) biet nguoi choi da roi ban de don dep + cho chon game khac.
signal player_left_table

@export var card_ui: CanvasLayer
@export var main_camera: Camera3D
@export var table_camera: Camera3D
@export var seats: Array[Node3D] = []
@export var hand_container: Control
@export var played_cards_display: HBoxContainer
@export var turn_status_label: Label
@export var table_card_anchor: Node3D
@export var hand_display: Control
@export var controls_hint: Label
@export var history_label: RichTextLabel

var table_card_nodes: Array[Node3D] = []
var player_in_zone = false
var current_player: Node3D = null
var occupied_seats: Array[bool] = [false, false, false, false]
var game_over: bool = false

var current_turn: int = 0
var last_played_combo: Array = []
var last_played_type: String = ""
var bot_hands: Array = [[], [], []]
var last_played_by: int = 0

const ANTE_AMOUNT := 20
var current_pot: int = 0

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	occupied_seats[0] = true
	occupied_seats[1] = true
	occupied_seats[2] = true
	_reset_table_ui()
	_apply_table_skin()

func _apply_table_skin() -> void:
	if CurrencyManager.equipped_table_color_id.is_empty():
		return
	var table_cloth := get_parent().get_node_or_null("TableCloth")
	if not table_cloth:
		return
	var mat := StandardMaterial3D.new()
	mat.albedo_color = ShopData.get_table_color(CurrencyManager.equipped_table_color_id)
	table_cloth.material_override = mat

func _on_body_entered(body: Node3D) -> void:
	if body.name == "Player":
		player_in_zone = true
		current_player = body

func _on_body_exited(body: Node3D) -> void:
	if body.name == "Player" and current_player and not current_player.is_sitting:
		player_in_zone = false
		current_player = null

func _find_free_seat_index() -> int:
	for i in range(occupied_seats.size()):
		if not occupied_seats[i]:
			return i
	return -1

func _process(delta: float) -> void:
	if player_in_zone and current_player and Input.is_action_just_pressed("interact"):
		if not current_player.is_sitting:
			_try_sit_down()
		else:
			_stand_up()

func _unhandled_input(event: InputEvent) -> void:
	if not (current_player and current_player.is_sitting):
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_SPACE:
			_try_play_selected()
			get_viewport().set_input_as_handled()
		elif event.keycode == KEY_BACKSPACE:
			_try_skip()
			get_viewport().set_input_as_handled()

func _try_play_selected() -> void:
	if game_over or current_turn != 0:
		return
	var selected = hand_display.get_selected_card_data()
	if selected.is_empty():
		turn_status_label.show_message("Chưa chọn lá bài nào!")
		return
	var combo_type = PokerRules.check_combo(selected)
	if combo_type == "invalid":
		turn_status_label.show_message("Bộ bài không hợp lệ!")
		return
	if not PokerRules.can_beat(combo_type, selected, last_played_type, last_played_combo):
		turn_status_label.show_message("Bộ bài này không lớn hơn/không chặt được lượt trước!")
		return
	played_cards_display.show_cards(selected)
	hand_display.remove_played_cards()
	player_played(combo_type, selected)

func _try_skip() -> void:
	if game_over or current_turn != 0:
		return
	player_skip()

func _try_sit_down() -> void:
	var free_index = _find_free_seat_index()
	if free_index == -1:
		print("Bàn đã đầy, không còn ghế trống")
		return
	if not CurrencyManager.can_afford(ANTE_AMOUNT):
		print("Không đủ xu để vào ván (cần %d xu)" % ANTE_AMOUNT)
		return
	occupied_seats[free_index] = true
	current_player.seat_index = free_index
	var table_center: Vector3 = seats[free_index].get_parent().global_position
	current_player.sit_down(seats[free_index].global_position, table_center)
	_start_new_round()

func _stand_up() -> void:
	occupied_seats[current_player.seat_index] = false
	current_player.stand_up()
	player_in_zone = false
	_reset_table_ui()
	_update_table_cards([])
	player_left_table.emit()

func _log(text: String) -> void:
	if not history_label:
		return
	history_label.append_text(text + "\n")
	await get_tree().process_frame
	history_label.scroll_to_line(history_label.get_line_count())

func _start_new_round() -> void:
	game_over = false
	current_turn = 0
	last_played_type = ""
	last_played_combo = []
	last_played_by = 0

	CurrencyManager.spend_coins(ANTE_AMOUNT)
	current_pot = ANTE_AMOUNT * 4

	var deck: Array[CardData] = DeckBuilder.create_full_deck()
	DeckBuilder.shuffle_deck(deck)
	var my_hand: Array[CardData] = deck.slice(0, 13)
	bot_hands[0] = deck.slice(13, 26)
	bot_hands[1] = deck.slice(26, 39)
	bot_hands[2] = deck.slice(39, 52)
	my_hand.sort_custom(func(a, b): return a.get_rank_value() < b.get_rank_value())

	card_ui.visible = true
	hand_container.visible = true
	hand_display.display_hand(my_hand)
	played_cards_display.show_cards([])
	turn_status_label.show_message("Ván mới bắt đầu! Đến lượt bạn.")
	if controls_hint:
		controls_hint.visible = true
	if history_label:
		history_label.clear()
	_log("[color=#d4ae35]— Ván mới bắt đầu —[/color]")

func _reset_table_ui() -> void:
	hand_display.clear_hand()
	played_cards_display.show_cards([])
	card_ui.visible = false
	hand_container.visible = false
	if controls_hint:
		controls_hint.visible = false
	_update_table_cards([])

func player_played(combo_type: String, cards: Array) -> void:
	if current_player:
		current_player.play_card_action()
	turn_status_label.show_message("Bạn đánh: " + combo_type)
	_log("Bạn đánh: " + combo_type)
	last_played_type = combo_type
	last_played_combo = cards
	last_played_by = 0
	_update_table_cards(cards)
	if hand_display.get_remaining_count() == 0:
		announce_win("Bạn")
		return
	current_turn = 1
	await process_bot_turns()

func process_bot_turns() -> void:
	await get_tree().create_timer(0.8).timeout
	while current_turn >= 1 and current_turn <= 3:
		var bot_index = current_turn - 1
		if current_turn == last_played_by:
			last_played_type = ""
			last_played_combo = []
			turn_status_label.show_message("Bot %d được mở lượt mới" % current_turn)
			_log("Bot %d được mở lượt mới" % current_turn)
		var move = BotAI.find_move(bot_hands[bot_index], last_played_type, last_played_combo)
		if move.is_empty():
			turn_status_label.show_message("Bot %d bỏ lượt" % current_turn)
			_log("Bot %d bỏ lượt" % current_turn)
		else:
			var move_type = PokerRules.check_combo(move)
			turn_status_label.show_message("Bot %d đánh: %s" % [current_turn, move_type])
			_log("Bot %d đánh: %s" % [current_turn, move_type])
			for c in move:
				bot_hands[bot_index].erase(c)
			last_played_type = move_type
			last_played_combo = move
			last_played_by = current_turn
			played_cards_display.show_cards(move)
			_update_table_cards(move)
			if bot_hands[bot_index].size() == 0:
				announce_win("Bot %d" % current_turn)
				return
		await get_tree().create_timer(0.8).timeout
		current_turn += 1
	current_turn = 0
	if last_played_by == 0:
		last_played_type = ""
		last_played_combo = []
		turn_status_label.show_message("Bạn được mở lượt mới, đánh bài bất kỳ!")
	game_over = false

func announce_win(winner_name: String) -> void:
	game_over = true
	if winner_name == "Bạn":
		CurrencyManager.add_coins(current_pot)
		turn_status_label.show_message("BẠN ĐÃ THẮNG VÁN NÀY! (+%d xu)" % current_pot)
		_log("[color=#d4ae35]Bạn ĐÃ THẮNG VÁN NÀY! (+%d xu)[/color]" % current_pot)
	else:
		turn_status_label.show_message("%s ĐÃ THẮNG VÁN NÀY! (bạn mất %d xu tiền cược)" % [winner_name, ANTE_AMOUNT])
		_log("[color=#d4ae35]%s ĐÃ THẮNG VÁN NÀY![/color] (bạn mất %d xu tiền cược)" % [winner_name, ANTE_AMOUNT])
	_auto_start_next_round()

# Tự động bắt đầu ván mới sau khi ván trước kết thúc, miễn là người chơi vẫn còn
# ngồi ở bàn và đủ xu cược — không cần đứng dậy rồi ngồi lại mới chơi tiếp được.
func _auto_start_next_round() -> void:
	await get_tree().create_timer(3.0).timeout
	# game_over có thể đã bị đặt lại thành false nếu người chơi tự đứng dậy rồi
	# ngồi lại (kích hoạt _start_new_round thủ công) trước khi bộ đếm này chạy xong —
	# lúc đó không được tự khởi động thêm 1 ván nữa đè lên ván đang chơi.
	if not game_over or not (current_player and current_player.is_sitting):
		return
	if not CurrencyManager.can_afford(ANTE_AMOUNT):
		turn_status_label.show_message("Không đủ xu để chơi ván mới!")
		_log("[color=#d4ae35]Không đủ xu để chơi ván mới — hãy đứng dậy kiếm thêm xu.[/color]")
		return
	_start_new_round()

func player_skip() -> void:
	turn_status_label.show_message("Bạn bỏ lượt")
	_log("Bạn bỏ lượt")
	current_turn = 1
	await process_bot_turns()

func _update_table_cards(cards: Array) -> void:
	for node in table_card_nodes:
		node.queue_free()
	table_card_nodes.clear()
	if not table_card_anchor or cards.is_empty():
		return
	var spacing := 0.18
	var start_x := -spacing * (cards.size() - 1) / 2.0
	for i in range(cards.size()):
		var card = cards[i]
		var quad := MeshInstance3D.new()
		var mesh := QuadMesh.new()
		mesh.size = Vector2(0.14, 0.2)
		quad.mesh = mesh
		var mat := StandardMaterial3D.new()
		mat.albedo_texture = load(card.get_texture_path())
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		quad.material_override = mat
		quad.rotation_degrees = Vector3(-90, 0, 0)
		quad.position = Vector3(start_x + i * spacing, 0.02, 0)
		table_card_anchor.add_child(quad)
		table_card_nodes.append(quad)
