extends Area3D
class_name OldMaidInteractZone

signal player_left_table

# Ghế người chơi luôn là ghế cuối cùng (index 6 trong 7 ghế), giống hệt quy
# ước "Seat_4 ẩn, luôn trống cho người chơi" của bàn Tiến Lên (interact_zone.gd).
const PLAYER_SEAT := 6
const SEAT_COUNT := 7
const ANTE_AMOUNT := 20

@export var seats: Array[Node3D] = []
@export var card_ui: CanvasLayer
@export var hand_container: Control
@export var hand_display: Control
@export var opponent_row: Control
@export var turn_status_label: Label
@export var draw_button: Button
@export var controls_hint: Label
@export var history_label: RichTextLabel
@export var table_card_anchor: Node3D

var occupied_seats: Array[bool] = []
var player_in_zone := false
var current_player: Node3D = null
var game_over := false
var current_pot := 0

var hands: Array = []
var turn_order: Array[int] = []
var current_seat := 0
var table_card_nodes: Array[Node3D] = []

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	occupied_seats.resize(SEAT_COUNT)
	for i in range(SEAT_COUNT):
		occupied_seats[i] = i != PLAYER_SEAT
	if draw_button:
		draw_button.pressed.connect(_on_draw_button_pressed)
	_reset_table_ui()

func _on_body_entered(body: Node3D) -> void:
	if body.name == "Player":
		player_in_zone = true
		current_player = body

func _on_body_exited(body: Node3D) -> void:
	if body.name == "Player" and current_player and not current_player.is_sitting:
		player_in_zone = false
		current_player = null

func _process(_delta: float) -> void:
	if player_in_zone and current_player and Input.is_action_just_pressed("interact"):
		if not current_player.is_sitting:
			_try_sit_down()
		else:
			_stand_up()

func _try_sit_down() -> void:
	if occupied_seats[PLAYER_SEAT]:
		print("Bàn đã đầy")
		return
	if not CurrencyManager.can_afford(ANTE_AMOUNT):
		print("Không đủ xu để vào ván (cần %d xu)" % ANTE_AMOUNT)
		return
	occupied_seats[PLAYER_SEAT] = true
	current_player.seat_index = PLAYER_SEAT
	var table_center: Vector3 = seats[PLAYER_SEAT].get_parent().global_position
	current_player.sit_down(seats[PLAYER_SEAT].global_position, table_center)
	_start_new_round()

func _stand_up() -> void:
	# "Đứng dậy khỏi bàn? Coi như chết" — đứng dậy giữa ván bị loại ngay,
	# mất cược, ván kết thúc luôn cho người chơi (không chờ bot chơi tiếp).
	if not game_over and turn_order.has(PLAYER_SEAT):
		_log("[color=#a83232]Bạn đứng dậy giữa ván — coi như thua![/color]")
		game_over = true
		turn_order.clear()
	occupied_seats[PLAYER_SEAT] = false
	current_player.stand_up()
	player_in_zone = false
	_reset_table_ui()
	player_left_table.emit()

func _log(text: String) -> void:
	if not history_label:
		return
	history_label.append_text(text + "\n")
	await get_tree().process_frame
	history_label.scroll_to_line(history_label.get_line_count())

func _start_new_round() -> void:
	game_over = false
	current_pot = ANTE_AMOUNT * SEAT_COUNT
	CurrencyManager.spend_coins(ANTE_AMOUNT)

	var deck: Array[CardData] = DeckBuilder.create_old_maid_deck()
	DeckBuilder.shuffle_deck(deck)
	hands = OldMaidRules.deal(deck, SEAT_COUNT)
	for i in range(SEAT_COUNT):
		hands[i] = OldMaidRules.discard_pairs(hands[i])

	turn_order.clear()
	for i in range(SEAT_COUNT):
		if not hands[i].is_empty():
			turn_order.append(i)
	current_seat = PLAYER_SEAT if turn_order.has(PLAYER_SEAT) else turn_order[0]

	card_ui.visible = true
	hand_container.visible = true
	if draw_button:
		draw_button.visible = false
	hand_display.display_hand(hands[PLAYER_SEAT])
	if controls_hint:
		controls_hint.visible = true
	if history_label:
		history_label.clear()
	_log("[color=#d4ae35]— Ván mới bắt đầu — 7 người, 1 Joker duy nhất —[/color]")
	_refresh_opponent_row()
	_process_turns()

func _reset_table_ui() -> void:
	hand_display.clear_hand()
	card_ui.visible = false
	hand_container.visible = false
	if draw_button:
		draw_button.visible = false
	if controls_hint:
		controls_hint.visible = false
	_update_table_cards([])

func _seat_label(seat_idx: int) -> String:
	return "Bạn" if seat_idx == PLAYER_SEAT else "Bot %d" % (seat_idx + 1)

# Vòng lặp lượt chơi — dừng lại (return) khi tới lượt người chơi để chờ bấm
# nút Rút bài; bot tự động rút sau 1 khoảng trễ ngắn, giống process_bot_turns()
# của Tiến Lên (interact_zone.gd) nhưng đơn giản hơn vì bot không cần "quyết định" gì.
func _process_turns() -> void:
	while turn_order.size() > 1:
		if current_seat == PLAYER_SEAT:
			turn_status_label.show_message("Đến lượt bạn — bấm Rút bài!")
			if draw_button:
				draw_button.visible = true
			return
		await get_tree().create_timer(0.9).timeout
		var next_seat := _take_turn(current_seat)
		if turn_order.size() <= 1:
			break
		current_seat = next_seat
	_finish_round()

func _on_draw_button_pressed() -> void:
	if draw_button:
		draw_button.visible = false
	var next_seat := _take_turn(PLAYER_SEAT)
	if turn_order.size() <= 1:
		_finish_round()
		return
	current_seat = next_seat
	_process_turns()

func _next_seat_after(seat_idx: int) -> int:
	var pos := turn_order.find(seat_idx)
	return turn_order[(pos + 1) % turn_order.size()]

# Người chơi ở seat_idx rút 1 lá úp ngẫu nhiên từ tay người kế tiếp (neighbor)
# trong turn_order. Rút trúng Joker → neighbor bị loại ngay. Rút thường →
# ghép đôi nếu được; nếu SAU KHI ghép đôi tay của neighbor HOẶC tay của chính
# seat_idx rỗng thì người đó "an toàn" (không chỉ neighbor — người rút cũng có
# thể tự hết bài ngay lượt của mình).
# Trả về ghế sẽ đi tiếp theo, tính theo đúng thứ tự xoay vòng GỐC (trước khi
# loại ai) để không lệch dù seat_idx hay neighbor (hoặc cả hai) vừa bị loại.
func _take_turn(seat_idx: int) -> int:
	var order_snapshot := turn_order.duplicate()
	var start_pos := order_snapshot.find(seat_idx)
	var neighbor_seat: int = order_snapshot[(start_pos + 1) % order_snapshot.size()]
	if neighbor_seat == seat_idx:
		return seat_idx

	var neighbor_hand: Array = hands[neighbor_seat]
	var draw_idx := randi() % neighbor_hand.size()
	var card: CardData = neighbor_hand[draw_idx]
	neighbor_hand.remove_at(draw_idx)

	if card.is_joker():
		hands[seat_idx].append(card)
		var msg := "%s rút trúng Joker từ %s — %s bị loại!" % [_seat_label(seat_idx), _seat_label(neighbor_seat), _seat_label(neighbor_seat)]
		turn_status_label.show_message(msg)
		_log("[color=#a83232]%s[/color]" % msg)
		turn_order.erase(neighbor_seat)
		hands[neighbor_seat] = []
	else:
		hands[seat_idx].append(card)
		hands[seat_idx] = OldMaidRules.discard_pairs(hands[seat_idx])
		turn_status_label.show_message("%s rút 1 lá từ %s" % [_seat_label(seat_idx), _seat_label(neighbor_seat)])
		_log("%s rút 1 lá từ %s" % [_seat_label(seat_idx), _seat_label(neighbor_seat)])
		if neighbor_hand.is_empty() and turn_order.has(neighbor_seat):
			turn_order.erase(neighbor_seat)
			_log("%s đã hết bài — an toàn!" % _seat_label(neighbor_seat))
		if hands[seat_idx].is_empty() and turn_order.has(seat_idx):
			turn_order.erase(seat_idx)
			_log("%s đã hết bài — an toàn!" % _seat_label(seat_idx))

	if seat_idx == PLAYER_SEAT:
		hand_display.display_hand(hands[PLAYER_SEAT])
	_refresh_opponent_row()

	if turn_order.size() <= 1:
		return turn_order[0] if turn_order.size() == 1 else -1
	for step in range(1, order_snapshot.size()):
		var candidate: int = order_snapshot[(start_pos + step) % order_snapshot.size()]
		if turn_order.has(candidate):
			return candidate
	return turn_order[0]

func _refresh_opponent_row() -> void:
	if not opponent_row:
		return
	var counts: Array = []
	for i in range(SEAT_COUNT - 1):
		counts.append({"label": _seat_label(i), "count": hands[i].size(), "active": turn_order.has(i)})
	opponent_row.refresh(counts)

func _finish_round() -> void:
	game_over = true
	if draw_button:
		draw_button.visible = false
	var winner_seat := turn_order[0] if turn_order.size() == 1 else -1
	if winner_seat == PLAYER_SEAT:
		CurrencyManager.add_coins(current_pot)
		turn_status_label.show_message("BẠN GIỮ JOKER ĐẾN CUỐI — THẮNG! (+%d xu)" % current_pot)
		_log("[color=#d4ae35]Bạn giữ Joker đến cuối — THẮNG! (+%d xu)[/color]" % current_pot)
	elif winner_seat != -1:
		turn_status_label.show_message("%s giữ Joker đến cuối — thắng ván này" % _seat_label(winner_seat))
		_log("[color=#d4ae35]%s giữ Joker đến cuối — thắng ván này[/color]" % _seat_label(winner_seat))
	_auto_start_next_round()

func _auto_start_next_round() -> void:
	await get_tree().create_timer(3.0).timeout
	if not game_over or not (current_player and current_player.is_sitting):
		return
	if not CurrencyManager.can_afford(ANTE_AMOUNT):
		turn_status_label.show_message("Không đủ xu để chơi ván mới!")
		_log("[color=#d4ae35]Không đủ xu để chơi ván mới — hãy đứng dậy kiếm thêm xu.[/color]")
		return
	_start_new_round()

func _update_table_cards(cards: Array) -> void:
	for node in table_card_nodes:
		node.queue_free()
	table_card_nodes.clear()
