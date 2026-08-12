extends Node
class_name ShopData

const ITEMS := [
	{"id": "cloth_red", "name": "Khăn bàn Đỏ Rượu", "price": 100, "type": "table_color", "icon": "🟥", "color": Color(0.45, 0.06, 0.08), "rarity": "common", "desc": "Khăn trải bàn đỏ rượu vang, ấm áp và cổ điển."},
	{"id": "cloth_blue", "name": "Khăn bàn Xanh Hoàng Gia", "price": 100, "type": "table_color", "icon": "🟦", "color": Color(0.08, 0.16, 0.42), "rarity": "common", "desc": "Sắc xanh hoàng gia sang trọng cho bàn chơi."},
	{"id": "cloth_gold", "name": "Khăn bàn Vàng Kim", "price": 250, "type": "table_color", "icon": "🟨", "color": Color(0.55, 0.42, 0.08), "rarity": "rare", "desc": "Ánh vàng kim lấp lánh, nổi bật cả bàn tiệc."},
	{"id": "glasses_classic", "name": "Kính cổ điển", "price": 100, "type": "glasses", "icon": "👓", "model_path": "res://glasses/Glasses by iPoly3D - 1TJPsi4VIT.glb", "rarity": "common", "desc": "Gọng kính cổ điển, lịch lãm mọi lúc."},
	{"id": "glasses_round", "name": "Kính tròn", "price": 100, "type": "glasses", "icon": "👓", "model_path": "res://glasses/Glasses by iPoly3D - yYdsPoULg1.glb", "rarity": "common", "desc": "Dáng kính tròn nhẹ nhàng, dễ phối đồ."},
	{"id": "glasses_aviator", "name": "Kính phi công", "price": 150, "type": "glasses", "icon": "🕶️", "model_path": "res://glasses/Aviator sunglasses by Poly by Google - 0Wsi-ygmiIX.glb", "rarity": "common", "desc": "Phong cách phi công ngầu, cá tính."},
	{"id": "glasses_pixel", "name": "Kính pixel", "price": 180, "type": "glasses", "icon": "🤖", "model_path": "res://glasses/Pixel Glasses by iPoly3D - VQuqLwtyTa.glb", "rarity": "rare", "desc": "Kính pixel độc lạ, đậm chất retro-game."},
	{"id": "glasses_party", "name": "Kính tiệc tùng", "price": 200, "type": "glasses", "icon": "🥳", "model_path": "res://glasses/Party Glasses by iPoly3D - tPrk0HHagr.glb", "rarity": "rare", "desc": "Rực rỡ sắc màu, sẵn sàng cho bữa tiệc."},
	{"id": "pet_mouse", "name": "Chuột nhỏ", "price": 200, "type": "pet", "icon": "🐭", "model_path": "res://pets/Mouse by jeremy - 6DOjEGKd8nx.glb", "rarity": "common", "desc": "Người bạn nhỏ tinh nghịch theo bạn khắp bàn."},
	{"id": "pet_cat", "name": "Mèo cưng", "price": 300, "type": "pet", "icon": "🐱", "model_path": "res://pets/Cat by elkiotbear - ovFy5UldDq.glb", "rarity": "rare", "desc": "Chú mèo đáng yêu, quấn quýt bên chủ."},
	{"id": "pet_poodle", "name": "Poodle", "price": 400, "type": "pet", "icon": "🐩", "model_path": "res://pets/Poodle by jeremy - 2ig2NlSneau.glb", "rarity": "rare", "desc": "Bộ lông xoăn bồng bềnh, sang chảnh."},
	{"id": "pet_husky", "name": "Husky", "price": 500, "type": "pet", "icon": "🐕", "model_path": "res://pets/Husky by Quaternius - wcWiuEqwzq.glb", "rarity": "epic", "desc": "Ánh mắt xanh biếc, khí chất thủ lĩnh bầy đàn."},
	{"id": "pet_shiba", "name": "Shiba Inu", "price": 500, "type": "pet", "icon": "🦊", "model_path": "res://pets/Shiba Inu by Quaternius - y4wdQpg767.glb", "rarity": "epic", "desc": "Nụ cười Shiba huyền thoại, vui vẻ suốt trận."},
	{"id": "skin_ch17", "name": "Quý ông lịch lãm", "price": 300, "type": "character_skin", "icon": "🤵", "model_path": "res://characterskins/Ch17_nonPBR.fbx", "rarity": "common", "desc": "Trang phục lịch lãm cho mọi ván bài."},
	{"id": "skin_ch46", "name": "Người lạ mặt", "price": 300, "type": "character_skin", "icon": "🕵️", "model_path": "res://characterskins/Ch46_nonPBR.fbx", "rarity": "common", "desc": "Bí ẩn và khó đoán, đúng chất cao thủ."},
	{"id": "skin_peasant_girl", "name": "Cô gái nông dân", "price": 400, "type": "character_skin", "icon": "👩‍🌾", "model_path": "res://characterskins/Peasant Girl.fbx", "rarity": "rare", "desc": "Giản dị mộc mạc nhưng không kém phần cá tính."},
	{"id": "skin_prisoner", "name": "Tù nhân", "price": 500, "type": "character_skin", "icon": "⛓️", "model_path": "res://characterskins/Prisoner B Styperek.fbx", "rarity": "epic", "desc": "Từng vượt ngục để đến được bàn chơi này."},
	{"id": "skin_vampire", "name": "Ma cà rồng", "price": 600, "type": "character_skin", "icon": "🧛", "model_path": "res://characterskins/Vampire A Lusth.fbx", "rarity": "legendary", "desc": "Bất tử qua bao ván bài, khát máu chiến thắng."},
	{"id": "skin_demon", "name": "Ác quỷ", "price": 600, "type": "character_skin", "icon": "👹", "model_path": "res://characterskins/Demon T Wiezzorek.fbx", "rarity": "legendary", "desc": "Đối thủ khiếp sợ chỉ vì diện mạo này."},
]

const RARITY_ORDER := ["common", "rare", "epic", "legendary"]

static func get_item(item_id: String) -> Dictionary:
	for item in ITEMS:
		if item.id == item_id:
			return item
	return {}

static func get_table_color(item_id: String) -> Color:
	var item := get_item(item_id)
	if item.is_empty():
		return Color.WHITE
	return item.get("color", Color.WHITE)
