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
