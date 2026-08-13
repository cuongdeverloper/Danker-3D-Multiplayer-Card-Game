extends Node
class_name PokerRules

static func check_combo(cards: Array) -> String:
	if cards.is_empty():
		return ""

	var count = cards.size()
	var ranks: Array = []
	for c in cards:
		ranks.append(c.rank)

	if count == 1:
		return "Bài lẻ"

	if count == 2:
		if ranks[0] == ranks[1]:
			return "Đôi"
		return "invalid"

	if count == 3 or count == 4:
		var all_same = true
		for r in ranks:
			if r != ranks[0]:
				all_same = false
				break
		if all_same:
			if count == 3:
				return "Sám (bộ 3)"
			else:
				return "Tứ quý"

	# Đôi thông: từ 3 đôi liên tiếp trở lên (>=6 lá, số chẵn), không chứa lá "02"
	if count >= 6 and count % 2 == 0:
		var sorted_cards = cards.duplicate()
		sorted_cards.sort_custom(func(a, b): return a.get_rank_value() < b.get_rank_value())
		var is_doi_thong = true
		var pair_values: Array = []
		var i = 0
		while i < sorted_cards.size():
			if i + 1 >= sorted_cards.size() or sorted_cards[i].rank != sorted_cards[i + 1].rank:
				is_doi_thong = false
				break
			if sorted_cards[i].rank == "02":
				is_doi_thong = false
				break
			pair_values.append(sorted_cards[i].get_rank_value())
			i += 2
		if is_doi_thong:
			for j in range(pair_values.size() - 1):
				if pair_values[j] != pair_values[j + 1] - 1:
					is_doi_thong = false
					break
			if is_doi_thong:
				return "Đôi thông (%d đôi)" % pair_values.size()

	if count >= 3:
		var sorted_cards2 = cards.duplicate()
		sorted_cards2.sort_custom(func(a, b): return a.get_rank_value() < b.get_rank_value())
		var is_straight = true
		for i in range(sorted_cards2.size() - 1):
			if sorted_cards2[i].get_rank_value() != sorted_cards2[i + 1].get_rank_value() - 1:
				is_straight = false
				break
			if sorted_cards2[i].rank == "02" or sorted_cards2[i + 1].rank == "02":
				is_straight = false
				break
		if is_straight:
			return "Sảnh (%d lá)" % count

	return "invalid"

# Trả về "sức mạnh chặt" — 0 nghĩa là bộ bài thường, không phải bomb
static func _get_bomb_power(combo_type: String, cards: Array) -> int:
	if combo_type == "Tứ quý":
		return 200 + cards[0].get_rank_value()
	if combo_type.begins_with("Đôi thông"):
		var sorted_cards = cards.duplicate()
		sorted_cards.sort_custom(func(a, b): return a.get_rank_value() < b.get_rank_value())
		var pair_count = cards.size() / 2
		# Mỗi đôi thêm là 1 "bậc" sức mạnh riêng (0..12), lá cao nhất chỉ so trong cùng bậc
		return 100 + pair_count * 13 + sorted_cards[-1].get_rank_value()
	return 0

# Kiểm tra bộ bài mới (new_type, new_cards) có được phép đánh đè lên
# bộ bài trước (last_type, last_cards) hay không
static func can_beat(new_type: String, new_cards: Array, last_type: String, last_cards: Array) -> bool:
	if last_type == "" or last_cards.is_empty():
		return true  # mở lượt mới, đánh gì cũng được

	var new_bomb = _get_bomb_power(new_type, new_cards)
	var last_bomb = _get_bomb_power(last_type, last_cards)
	var last_is_heo = (last_type == "Bài lẻ" and last_cards[0].rank == "02")
	var last_is_doi_heo = (last_type == "Đôi" and last_cards[0].rank == "02")

	if new_bomb > 0:
		if last_is_heo:
			return true  # mọi bomb đều chặt được 1 con heo lẻ
		if last_is_doi_heo:
			# đôi heo chỉ bị chặt bởi Tứ quý hoặc Đôi thông từ 4 đôi trở lên
			if new_type == "Tứ quý":
				return true
			if new_type.begins_with("Đôi thông"):
				return new_cards.size() / 2 >= 4
			return false
		if last_bomb > 0:
			return new_bomb > last_bomb  # bomb chỉ chặt được bomb yếu hơn
		return true  # bomb chặt được mọi bộ bài thường khác

	if last_bomb > 0:
		return false  # bộ thường không chặt được bomb

	if new_type != last_type or new_cards.size() != last_cards.size():
		return false

	var new_sorted = new_cards.duplicate()
	new_sorted.sort_custom(func(a, b): return a.get_rank_value() < b.get_rank_value())
	var last_sorted = last_cards.duplicate()
	last_sorted.sort_custom(func(a, b): return a.get_rank_value() < b.get_rank_value())
	return new_sorted[-1].get_rank_value() > last_sorted[-1].get_rank_value()
