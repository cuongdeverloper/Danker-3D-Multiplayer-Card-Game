extends Node
class_name OldMaidRules

# Chia bài xoay vòng (round-robin) cho player_count người, chia hết bộ deck
# — không dùng slice() như Tiến Lên vì Old Maid không chia đều theo số lượng
# cố định (53 lá / 7 người dư 4, cần chia rải đều thay vì dồn hết dư cho 1 ai).
static func deal(deck: Array[CardData], player_count: int) -> Array:
	var hands: Array = []
	for i in range(player_count):
		hands.append([])
	for i in range(deck.size()):
		hands[i % player_count].append(deck[i])
	return hands

# Gom bài theo rank (bỏ qua Joker — không bao giờ ghép đôi được), loại từng
# cặp trùng hạng ra khỏi tay (kể cả khi 1 hạng có tới 4 lá → loại 2 đôi liền).
static func discard_pairs(hand: Array) -> Array:
	var rank_groups := {}
	for card in hand:
		if card.is_joker():
			continue
		if not rank_groups.has(card.rank):
			rank_groups[card.rank] = []
		rank_groups[card.rank].append(card)

	var to_remove := []
	for rank in rank_groups:
		var group: Array = rank_groups[rank]
		var pair_count := group.size() / 2
		for i in range(pair_count * 2):
			to_remove.append(group[i])

	var result: Array = []
	for card in hand:
		var idx := to_remove.find(card)
		if idx != -1:
			to_remove.remove_at(idx)
		else:
			result.append(card)
	return result
