extends Node

signal coins_changed(new_amount: int)

const SAVE_PATH := "user://wallet.json"
const STARTING_COINS := 500

var coins: int = STARTING_COINS
var owned_items: Array[String] = []
var favorited_items: Array[String] = []
var equipped_table_color_id: String = ""
var equipped_character_skin_id: String = ""
var equipped_glasses_id: String = ""
var equipped_pet_id: String = ""
var equipped_play_option_id: String = "tien_len_room"

func _ready() -> void:
	_load()

func add_coins(amount: int) -> void:
	coins += amount
	coins_changed.emit(coins)
	_save()

func can_afford(amount: int) -> bool:
	return coins >= amount

func spend_coins(amount: int) -> bool:
	if not can_afford(amount):
		return false
	coins -= amount
	coins_changed.emit(coins)
	_save()
	return true

func owns_item(item_id: String) -> bool:
	return owned_items.has(item_id)

func is_favorited(item_id: String) -> bool:
	return favorited_items.has(item_id)

func toggle_favorite(item_id: String) -> void:
	if favorited_items.has(item_id):
		favorited_items.erase(item_id)
	else:
		favorited_items.append(item_id)
	_save()

func buy_item(item_id: String, price: int) -> bool:
	if owns_item(item_id):
		return false
	if not spend_coins(price):
		return false
	owned_items.append(item_id)
	_save()
	return true

func equip_table_color(item_id: String) -> void:
	equipped_table_color_id = item_id
	_save()

func equip_character_skin(item_id: String) -> void:
	equipped_character_skin_id = item_id
	_save()

func equip_glasses(item_id: String) -> void:
	equipped_glasses_id = item_id
	_save()

func equip_pet(item_id: String) -> void:
	equipped_pet_id = item_id
	_save()

func equip_play_option(option_id: String) -> void:
	equipped_play_option_id = option_id
	_save()

func _save() -> void:
	var data := {
		"coins": coins,
		"owned_items": owned_items,
		"favorited_items": favorited_items,
		"equipped_table_color_id": equipped_table_color_id,
		"equipped_character_skin_id": equipped_character_skin_id,
		"equipped_glasses_id": equipped_glasses_id,
		"equipped_pet_id": equipped_pet_id,
		"equipped_play_option_id": equipped_play_option_id,
	}
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(data))

func _load() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not file:
		return
	var parsed = JSON.parse_string(file.get_as_text())
	if typeof(parsed) != TYPE_DICTIONARY:
		return
	coins = parsed.get("coins", STARTING_COINS)
	owned_items.assign(parsed.get("owned_items", []))
	favorited_items.assign(parsed.get("favorited_items", []))
	equipped_table_color_id = parsed.get("equipped_table_color_id", "")
	equipped_character_skin_id = parsed.get("equipped_character_skin_id", "")
	equipped_glasses_id = parsed.get("equipped_glasses_id", "")
	equipped_pet_id = parsed.get("equipped_pet_id", "")
	equipped_play_option_id = parsed.get("equipped_play_option_id", "tien_len_room")
