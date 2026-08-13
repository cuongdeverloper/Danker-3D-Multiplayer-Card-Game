extends Node
class_name BotAI

# Liệt kê mọi bộ Tứ quý / Đôi thông (>=3 đôi liên tiếp) có thể tạo từ tay bài,
# dùng để tìm bom chặt heo hoặc chặt Đôi thông của đối thủ.
static func _find_bomb_candidates(rank_groups: Dictionary) -> Array:
	var candidates: Array = []

	for rank in rank_groups:
		if rank_groups[rank].size() >= 4:
			candidates.append(rank_groups[rank].slice(0, 4))

	var pair_entries: Array = []
	for rank in rank_groups:
		if rank != "02" and rank_groups[rank].size() >= 2:
			pair_entries.append({"rank": rank, "value": rank_groups[rank][0].get_rank_value()})
	pair_entries.sort_custom(func(a, b): return a.value < b.value)

	var i = 0
	while i < pair_entries.size():
		var run: Array = [pair_entries[i]]
		var j = i + 1
		while j < pair_entries.size() and pair_entries[j].value == run[-1].value + 1:
			run.append(pair_entries[j])
			j += 1
		if run.size() >= 3:
			for start in range(0, run.size() - 2):
				for length in range(3, run.size() - start + 1):
					var seq_cards: Array = []
					for k in range(start, start + length):
						seq_cards.append_array(rank_groups[run[k].rank].slice(0, 2))
					candidates.append(seq_cards)
		i = j
	return candidates

static func _find_beating_bomb(rank_groups: Dictionary, last_type: String, last_cards: Array) -> Array:
	for c in _find_bomb_candidates(rank_groups):
		var c_type = PokerRules.check_combo(c)
		if PokerRules.can_beat(c_type, c, last_type, last_cards):
			return c
	return []

static func find_move(hand: Array, last_type: String, last_cards: Array) -> Array:
	var sorted_hand = hand.duplicate()
	sorted_hand.sort_custom(func(a, b): return a.get_rank_value() < b.get_rank_value())

	# Nhóm bài theo rank để tìm đôi/sám/tứ quý
	var rank_groups = {}
	for card in sorted_hand:
		if not rank_groups.has(card.rank):
			rank_groups[card.rank] = []
		rank_groups[card.rank].append(card)

	if last_type == "" or last_type == "Bài lẻ":
		if last_cards.is_empty():
			if sorted_hand.size() > 0:
				return [sorted_hand[0]]
			return []
		for card in sorted_hand:
			if card.get_rank_value() > last_cards[0].get_rank_value():
				return [card]
		if last_cards[0].rank == "02":
			return _find_beating_bomb(rank_groups, last_type, last_cards)
		return []

	if last_type == "Đôi":
		for rank in rank_groups:
			if rank_groups[rank].size() >= 2:
				var pair = rank_groups[rank].slice(0, 2)
				if pair[0].get_rank_value() > last_cards[0].get_rank_value():
					return pair
		if last_cards[0].rank == "02":
			return _find_beating_bomb(rank_groups, last_type, last_cards)
		return []

	if last_type == "Sám (bộ 3)":
		for rank in rank_groups:
			if rank_groups[rank].size() >= 3:
				var triple = rank_groups[rank].slice(0, 3)
				if triple[0].get_rank_value() > last_cards[0].get_rank_value():
					return triple
		return _find_beating_bomb(rank_groups, last_type, last_cards)

	if last_type == "Tứ quý":
		for rank in rank_groups:
			if rank_groups[rank].size() >= 4:
				var quad = rank_groups[rank].slice(0, 4)
				if quad[0].get_rank_value() > last_cards[0].get_rank_value():
					return quad
		return []

	if last_type.begins_with("Đôi thông"):
		return _find_beating_bomb(rank_groups, last_type, last_cards)

	if last_type.begins_with("Sảnh"):
		var needed_length = last_cards.size()
		var last_highest = last_cards[last_cards.size() - 1].get_rank_value()
		# Thử tìm 1 dãy liên tiếp trong tay bot dài đúng bằng needed_length, cao hơn last_highest
		for start_i in range(sorted_hand.size()):
			if sorted_hand[start_i].get_rank_value() <= last_highest:
				continue
			var straight = [sorted_hand[start_i]]
			var current_value = sorted_hand[start_i].get_rank_value()
			for j in range(start_i + 1, sorted_hand.size()):
				if sorted_hand[j].get_rank_value() == current_value + 1:
					straight.append(sorted_hand[j])
					current_value += 1
					if straight.size() == needed_length:
						break
				elif sorted_hand[j].get_rank_value() != current_value:
					break
			if straight.size() == needed_length:
				return straight
		return _find_beating_bomb(rank_groups, last_type, last_cards)

	return []
