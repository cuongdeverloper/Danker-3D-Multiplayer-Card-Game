extends Area3D
class_name GameChoiceZone

# Vung tuong tac trung lap gan cho ban chua co ai chon game — bat E hien menu
# "Chon tro choi", chon xong moi spawn dung module ban (tien_len_table.tscn
# hoac old_maid_table.tscn) vao table_slot. Map nao cung dung chung 1 script
# nay nen game nao cung choi duoc o bat ky map nao.
@export var table_slot: Node3D
@export var placeholder: Node3D

const TABLE_OPTIONS := [
	{"id": "tien_len", "name": "Tiến Lên", "icon": "🃏", "available": true, "scene": "res://tien_len_table.tscn"},
	{"id": "old_maid", "name": "Old Maid", "icon": "🃟", "available": true, "scene": "res://old_maid_table.tscn"},
	{"id": "poker", "name": "Poker", "icon": "♠", "available": false, "scene": ""},
]

const GOLD := Color(0.83, 0.68, 0.21, 1.0)
const GLASS_BG := Color(0.07, 0.08, 0.1, 0.88)
const TEXT_LIGHT := Color(0.97, 0.96, 0.92, 1)

var player_in_zone := false
var current_player: Node3D = null
var current_table_instance: Node = null
var menu_layer: CanvasLayer

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	_build_menu()

func _on_body_entered(body: Node3D) -> void:
	if body.name == "Player":
		player_in_zone = true
		current_player = body

func _on_body_exited(body: Node3D) -> void:
	if body.name == "Player":
		player_in_zone = false
		current_player = null
		menu_layer.visible = false

func _process(_delta: float) -> void:
	if current_table_instance:
		return
	if player_in_zone and current_player and Input.is_action_just_pressed("interact"):
		menu_layer.visible = not menu_layer.visible

func _build_menu() -> void:
	menu_layer = CanvasLayer.new()
	menu_layer.visible = false
	add_child(menu_layer)

	var panel := PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_CENTER)
	var style := StyleBoxFlat.new()
	style.bg_color = GLASS_BG
	style.border_color = GOLD
	style.set_border_width_all(2)
	style.set_corner_radius_all(16)
	style.set_content_margin_all(24)
	panel.add_theme_stylebox_override("panel", style)
	menu_layer.add_child(panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 10)
	panel.add_child(vbox)

	var title := Label.new()
	title.text = "Chọn trò chơi"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_color_override("font_color", GOLD)
	title.add_theme_font_size_override("font_size", 24)
	vbox.add_child(title)

	for option in TABLE_OPTIONS:
		var btn := Button.new()
		btn.text = "%s %s%s" % [option.icon, option.name, "" if option.available else " (sắp ra mắt)"]
		btn.custom_minimum_size = Vector2(280, 50)
		btn.disabled = not option.available
		btn.add_theme_color_override("font_color", TEXT_LIGHT)
		btn.add_theme_font_size_override("font_size", 18)
		if option.available:
			btn.pressed.connect(_on_option_chosen.bind(option))
		vbox.add_child(btn)

func _set_placeholder_active(active: bool) -> void:
	if not placeholder:
		return
	placeholder.visible = active
	# An placeholder chi doi .visible la khong du — StaticBody3D van con va cham,
	# se dam vao collision cua ban that vua spawn cung 1 cho. Phai tat luon
	# collision shape ben trong.
	for child in placeholder.get_children():
		if child is CollisionShape3D:
			child.disabled = not active

func _on_option_chosen(option: Dictionary) -> void:
	menu_layer.visible = false
	_set_placeholder_active(false)
	var scene: PackedScene = load(option.scene)
	var instance: Node = scene.instantiate()
	table_slot.add_child(instance)
	instance.transform = Transform3D.IDENTITY
	current_table_instance = instance
	monitoring = false

	var iz: Area3D = instance.get_node("Table/InteractZone")
	iz.player_left_table.connect(_on_table_player_left)

func _on_table_player_left() -> void:
	if current_table_instance:
		current_table_instance.queue_free()
		current_table_instance = null
	_set_placeholder_active(true)
	monitoring = true
