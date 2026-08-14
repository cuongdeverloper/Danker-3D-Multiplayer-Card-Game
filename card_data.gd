extends Resource
class_name CardData

var suit: String  # "clubs", "diamonds", "hearts", "spades"
var rank: String  # "02".."10", "J", "Q", "K", "A"

func _init(p_suit: String = "", p_rank: String = "") -> void:
	suit = p_suit
	rank = p_rank

func get_texture_path() -> String:
	return "res://cards/card_%s_%s.png" % [suit, rank]

func is_joker() -> bool:
	return suit == "joker"

# Giá trị so sánh độ lớn lá bài theo luật Tiến Lên (3 nhỏ nhất, 2 lớn nhất)
func get_rank_value() -> int:
	var order = ["03","04","05","06","07","08","09","10","J","Q","K","A","02"]
	return order.find(rank)
