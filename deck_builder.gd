extends Node
class_name DeckBuilder

static func create_full_deck() -> Array[CardData]:
	var suits = ["clubs", "diamonds", "hearts", "spades"]
	var ranks = ["02","03","04","05","06","07","08","09","10","J","Q","K","A"]
	var deck: Array[CardData] = []
	for suit in suits:
		for rank in ranks:
			deck.append(CardData.new(suit, rank))
	return deck

static func shuffle_deck(deck: Array[CardData]) -> void:
	deck.shuffle()

# 52 lá thường + đúng 1 Joker, dùng cho Old Maid — không đụng create_full_deck()
# vì Tiến Lên không có khái niệm Joker.
static func create_old_maid_deck() -> Array[CardData]:
	var deck := create_full_deck()
	deck.append(CardData.new("joker", "red"))
	return deck
