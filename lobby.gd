extends Control

const AD_REWARD := 30
const AD_WATCH_SECONDS := 3.0

# Lobby chỉ chọn MAP (bối cảnh) — trò chơi (Tiến Lên/Old Maid/Poker...) được
# chọn SAU, ngay tại bàn trong map (xem game_choice_zone.gd) — map nào cũng
# chơi được game nào, không ghép cặp cố định map+game nữa.
const PLAY_OPTIONS := [
	{"id": "room", "name": "Quán trọ", "available": true, "scene": "res://room.tscn"},
	{"id": "village", "name": "Làng ven suối", "available": true, "scene": "res://map_village.tscn"},
]

const CATEGORIES := [
	{"id": "all", "name": "Tất cả", "icon": "⭐"},
	{"id": "character_skin", "name": "Nhân vật", "icon": "🧍"},
	{"id": "glasses", "name": "Kính", "icon": "👓"},
	{"id": "pet", "name": "Pet", "icon": "🐾"},
	{"id": "table_color", "name": "Bàn", "icon": "🟩"},
]

const THUMBNAIL_SIZE := 260
const THUMBNAIL_FOV := 32.0
const THUMBNAIL_CAMERA_ANGLE_DEG := 12.0

const COIN_ICON := "res://ui_kit/coin_icon.png"

# Icon trang trí cho menu trái — lấy từ 2 pack có sẵn, không cần tải thêm gì:
# - kenney_ui-pack "_light" là icon TRẮNG THUẦN trên nền trong suốt (đã kiểm tra
#   bằng cách đọc pixel giữa ảnh = (1,1,1,1)), dùng để nhuộm màu qua icon_*_color
#   của Button (chỉ hoạt động đúng với icon trắng vì phép nhân màu, icon đen sẽ
#   luôn ra đen dù nhuộm gì).
# - FreeUIdemo là icon vẽ tay nhiều màu, giữ nguyên màu gốc, không nhuộm.
const MENU_BUTTON_TEX := "res://parchment_ui/parchment_roll.png"  # 426x163 gốc

const ICON_PLAY := "res://kenney_ui-pack/PNG/Extra/Default/icon_play_light.png"
const ICON_REPEAT := "res://kenney_ui-pack/PNG/Extra/Default/icon_repeat_light.png"
const ICON_BAG := "res://FreeUIdemo/Icon_UI_Bag.png"
const ICON_GOLD_COIN := "res://FreeUIdemo/Icon_Currency_Gold.png"

# === Sảnh (menu trái/tiêu đề/coin pill) phong cách Agrou: chữ thuần, không khung,
# không texture — chỉ dựa vào outline chữ để đọc được trên nền 3D quán trọ tối. ===
const TEXT_LIGHT := Color(0.97, 0.96, 0.92, 1)
const TEXT_OUTLINE := Color(0.03, 0.03, 0.04, 0.95)
const TEXT_OUTLINE_SIZE := 4
const ACCENT_GOLD := Color(1.0, 0.82, 0.35, 1)
const CHROME_BG := Color(0.08, 0.07, 0.08, 0.68)          # khối kính mờ tối cho nút quay lại/coin pill
const CHROME_BG_HOVER := Color(0.14, 0.12, 0.1, 0.78)
const CHROME_BORDER := Color(1, 1, 1, 0.12)

# Chữ "mực" tối dùng riêng cho menu trái từ khi đổi nền nút sang parchment_roll —
# nền giờ là giấy da sáng màu nên chữ sáng/vàng cũ (hợp với nền kính mờ tối) sẽ mất
# tương phản, phải đổi sang chữ tối kiểu mực viết tay.
const INK_BROWN := Color(0.3, 0.18, 0.08, 1)
const INK_RED := Color(0.55, 0.12, 0.08, 1)
const INK_DIM := Color(0.45, 0.38, 0.3, 0.75)

# === Shop phong cách Goose Goose Duck: bảng tím than, thẻ tím sáng hơn, viền vàng
# khi chọn/đang dùng. Toàn bộ phẳng (StyleBoxFlat), không dùng texture nào. ===
const SHOP_BG := Color(0.2, 0.16, 0.34, 0.97)
const CARD_BG := Color(0.32, 0.28, 0.5, 1)
const CARD_BG_HOVER := Color(0.38, 0.34, 0.58, 1)
const CARD_BORDER := Color(1, 1, 1, 0.1)
const CARD_BORDER_SELECTED := ACCENT_GOLD
const TEXT_ON_CARD := Color(0.96, 0.95, 0.98, 1)
const TEXT_ON_CARD_DIM := Color(0.78, 0.75, 0.85, 0.75)
const BUY_GREEN := Color(0.24, 0.7, 0.36, 1)
const BUY_GREEN_HOVER := Color(0.3, 0.8, 0.42, 1)
const EQUIP_GOLD := Color(0.96, 0.75, 0.25, 1)
const EQUIP_GOLD_HOVER := Color(1.0, 0.83, 0.35, 1)
const NEUTRAL_GREY := Color(0.5, 0.47, 0.55, 1)

# Màu + nhãn độ hiếm kiểu Goose Goose Duck — dùng nhuộm viền/nền thẻ vật phẩm và
# hiện huy hiệu trong panel chi tiết, thay cho hệ thống rarity chưa từng có trước đây.
const RARITY_INFO := {
	"common": {"color": Color(0.72, 0.72, 0.76, 1), "label": "PHỔ BIẾN"},
	"rare": {"color": Color(0.32, 0.56, 0.95, 1), "label": "HIẾM"},
	"epic": {"color": Color(0.68, 0.32, 0.9, 1), "label": "SỬ THI"},
	"legendary": {"color": Color(0.96, 0.7, 0.15, 1), "label": "HUYỀN THOẠI"},
}

@onready var coins_box: PanelContainer = $UILayer/CoinsBox
@onready var coins_label: Label = $UILayer/CoinsBox/CoinsRow/CoinsLabel
@onready var home_view: VBoxContainer = $UILayer/MainMargin/MainVBox/MainLayout/StageColumn/HomeView
@onready var shop_page: PanelContainer = $UILayer/MainMargin/MainVBox/MainLayout/StageColumn/ShopPage
@onready var category_sidebar: VBoxContainer = $UILayer/MainMargin/MainVBox/MainLayout/StageColumn/ShopPage/ShopPageContent/ShopBody/CategorySidebar
@onready var shop_items_container: GridContainer = $UILayer/MainMargin/MainVBox/MainLayout/StageColumn/ShopPage/ShopPageContent/ShopBody/ShopItemsScroll/ShopItemsContainer
@onready var ad_button: Button = $UILayer/MainMargin/MainVBox/MainLayout/ActionColumn/AdButton
@onready var play_button: Button = $UILayer/MainMargin/MainVBox/MainLayout/ActionColumn/PlayButton
@onready var prev_play_button: Button = $UILayer/MainMargin/MainVBox/MainLayout/ActionColumn/PlaySelectorRow/PrevPlayButton
@onready var next_play_button: Button = $UILayer/MainMargin/MainVBox/MainLayout/ActionColumn/PlaySelectorRow/NextPlayButton
@onready var play_name_label: Label = $UILayer/MainMargin/MainVBox/MainLayout/ActionColumn/PlaySelectorRow/PlayNameLabel
@onready var character_preview = $UILayer/MainMargin/MainVBox/MainLayout/StageColumn/HomeView/PreviewCenter/PreviewPanelContainer/PreviewViewportContainer/PreviewViewport/CharacterPreviewStage
@onready var shop_button: Button = $UILayer/MainMargin/MainVBox/MainLayout/ActionColumn/ShopButton
@onready var back_button: Button = $UILayer/MainMargin/MainVBox/MainLayout/StageColumn/ShopPage/ShopPageContent/TopBar/BackIconButton
@onready var customize_button: Button = $UILayer/MainMargin/MainVBox/MainLayout/ActionColumn/CustomizeButton
@onready var preview_panel: PanelContainer = $UILayer/MainMargin/MainVBox/MainLayout/StageColumn/HomeView/PreviewCenter/PreviewPanelContainer
@onready var title_label: Label = $UILayer/MainMargin/MainVBox/TitleLabel
@onready var shop_title_label: Label = $UILayer/MainMargin/MainVBox/MainLayout/StageColumn/ShopPage/ShopPageContent/TopBar/ShopTitleLabel
@onready var search_bar: LineEdit = $UILayer/MainMargin/MainVBox/MainLayout/StageColumn/ShopPage/ShopPageContent/TopBar/SearchBar
@onready var detail_panel: PanelContainer = $UILayer/MainMargin/MainVBox/MainLayout/StageColumn/ShopPage/ShopPageContent/ShopBody/DetailPanel
@onready var detail_icon: Label = $UILayer/MainMargin/MainVBox/MainLayout/StageColumn/ShopPage/ShopPageContent/ShopBody/DetailPanel/DetailContent/DetailIcon
@onready var detail_rarity: Label = $UILayer/MainMargin/MainVBox/MainLayout/StageColumn/ShopPage/ShopPageContent/ShopBody/DetailPanel/DetailContent/DetailRarity
@onready var detail_name: Label = $UILayer/MainMargin/MainVBox/MainLayout/StageColumn/ShopPage/ShopPageContent/ShopBody/DetailPanel/DetailContent/DetailName
@onready var detail_desc: Label = $UILayer/MainMargin/MainVBox/MainLayout/StageColumn/ShopPage/ShopPageContent/ShopBody/DetailPanel/DetailContent/DetailDesc
@onready var detail_price: Label = $UILayer/MainMargin/MainVBox/MainLayout/StageColumn/ShopPage/ShopPageContent/ShopBody/DetailPanel/DetailContent/DetailPrice
@onready var detail_action_button: Button = $UILayer/MainMargin/MainVBox/MainLayout/StageColumn/ShopPage/ShopPageContent/ShopBody/DetailPanel/DetailContent/DetailActionButton

var selected_category: String = "all"
var search_text: String = ""
var selected_shop_item_id: String = ""
var thumbnail_cache: Dictionary = {}
var thumbnail_viewport: SubViewport
var thumbnail_camera: Camera3D

func _ready() -> void:
	CurrencyManager.coins_changed.connect(_on_coins_changed)
	_on_coins_changed(CurrencyManager.coins)
	home_view.visible = true
	shop_page.visible = false
	_style_menu_button(play_button, true, ICON_PLAY)
	_style_menu_button(shop_button, false, ICON_BAG, false)
	_style_menu_button(customize_button, false, ICON_REPEAT)
	_style_menu_button(ad_button, false, ICON_GOLD_COIN, false)
	_style_chrome_button(back_button)
	back_button.add_theme_font_size_override("font_size", 26)
	back_button.pressed.connect(_on_close_shop_pressed)
	search_bar.text_changed.connect(_on_search_text_changed)
	_style_search_bar()
	_style_preview_panel()
	_style_title_banner(title_label, 42, true)
	_style_title_banner(shop_title_label, 24)
	_style_coins_label()
	_style_shop_background()
	_style_detail_panel()
	prev_play_button.pressed.connect(_on_play_option_step.bind(-1))
	next_play_button.pressed.connect(_on_play_option_step.bind(1))
	_style_chrome_button(prev_play_button)
	_style_chrome_button(next_play_button)
	play_name_label.add_theme_color_override("font_color", TEXT_LIGHT)
	play_name_label.add_theme_color_override("font_outline_color", TEXT_OUTLINE)
	play_name_label.add_theme_constant_override("outline_size", TEXT_OUTLINE_SIZE)
	_refresh_play_selector()
	_refresh_play_button()
	_refresh_categories()
	_refresh_shop()
	_generate_all_thumbnails()

# Chụp sẵn ảnh thật cho mọi vật phẩm có model 3D (nhân vật/kính/pet) bằng 1
# SubViewport ẩn, chạy nền lúc mới vào Lobby — xong cái nào cập nhật lại Shop
# ngay cái đó nếu đang mở, không cần đợi xong hết mới thấy.
func _setup_thumbnail_renderer() -> void:
	thumbnail_viewport = SubViewport.new()
	thumbnail_viewport.size = Vector2i(THUMBNAIL_SIZE, THUMBNAIL_SIZE)
	thumbnail_viewport.transparent_bg = true
	thumbnail_viewport.own_world_3d = true
	thumbnail_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(thumbnail_viewport)

	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0, 0, 0, 0)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.55, 0.55, 0.6, 1)
	env.ambient_light_energy = 1.0
	var world_env := WorldEnvironment.new()
	world_env.environment = env
	thumbnail_viewport.add_child(world_env)

	var key_light := DirectionalLight3D.new()
	key_light.light_energy = 1.2
	key_light.rotation_degrees = Vector3(-45, -35, 0)
	thumbnail_viewport.add_child(key_light)

	thumbnail_camera = Camera3D.new()
	thumbnail_camera.fov = THUMBNAIL_FOV
	thumbnail_viewport.add_child(thumbnail_camera)

func _generate_all_thumbnails() -> void:
	_setup_thumbnail_renderer()
	for item in ShopData.ITEMS:
		if not item.has("model_path"):
			continue
		var tex := await _render_thumbnail(item.model_path)
		if tex:
			thumbnail_cache[item.id] = tex
			if shop_page.visible:
				_refresh_shop()
	thumbnail_viewport.queue_free()
	thumbnail_viewport = null

func _render_thumbnail(model_path: String) -> ImageTexture:
	var scene: PackedScene = load(model_path)
	if not scene:
		return null
	var instance: Node3D = scene.instantiate()
	thumbnail_viewport.add_child(instance)

	var bounds := _compute_full_aabb(instance)
	var center: Vector3 = bounds.get_center()
	var radius: float = bounds.size.length() * 0.5
	if radius < 0.001:
		radius = 0.5
	var distance: float = radius / sin(deg_to_rad(THUMBNAIL_FOV) * 0.5) * 1.2

	var angle := deg_to_rad(THUMBNAIL_CAMERA_ANGLE_DEG)
	var camera_offset := Vector3(0, sin(angle), cos(angle)) * distance
	thumbnail_camera.position = center + camera_offset
	thumbnail_camera.look_at(center, Vector3.UP)
	thumbnail_camera.current = true

	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var image := thumbnail_viewport.get_texture().get_image()
	var texture := ImageTexture.create_from_image(image)

	instance.queue_free()
	return texture

# Gộp AABB của mọi MeshInstance3D trong model, quy đổi về không gian local của
# chính node gốc — dùng để tự canh camera vừa khung dù model to nhỏ khác nhau.
func _compute_full_aabb(root: Node3D) -> AABB:
	var combined := AABB()
	var has_aabb := false
	var root_inverse: Transform3D = root.global_transform.affine_inverse()
	for mesh in root.find_children("*", "MeshInstance3D", true, false):
		var mesh_instance: MeshInstance3D = mesh
		if not mesh_instance.mesh:
			continue
		var relative_transform: Transform3D = root_inverse * mesh_instance.global_transform
		var mesh_aabb: AABB = relative_transform * mesh_instance.mesh.get_aabb()
		if has_aabb:
			combined = combined.merge(mesh_aabb)
		else:
			combined = mesh_aabb
			has_aabb = true
	return combined

# Làm chữ đậm hơn mà KHÔNG đổi font gốc — các font trang trí (Gothic/pixel) đã
# kiểm tra trước đó đều thiếu dấu tiếng Việt nên không dùng được. FontVariation
# giữ nguyên đúng font mặc định của project (đủ dấu) chỉ "tô đậm" giả lập qua
# variation_embolden, an toàn hơn hẳn việc đổi hẳn sang font khác.
func _bold_font(control: Control) -> FontVariation:
	var fv := FontVariation.new()
	fv.base_font = control.get_theme_default_font()
	fv.variation_embolden = 0.6
	return fv

# Card tím GGD dùng cho thẻ mode, ô trang bị, thẻ vật phẩm Shop — phẳng, bo tròn,
# không texture. "selected" chỉ đổi viền sang vàng (dùng qua _add_selection_glow
# riêng, không lồng vào đây, để card selection-state luôn nhất quán 1 nơi).
func _card_style(radius: int = 16, content_margin: int = 12) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = CARD_BG
	style.border_color = CARD_BORDER
	style.set_border_width_all(1)
	style.set_corner_radius_all(radius)
	style.set_content_margin_all(content_margin)
	return style

# Viền sáng vàng phủ lên card khi được chọn/đang trang bị — nền trong suốt nên
# không che nội dung thẻ, chỉ thêm 1 vòng viền nổi bật.
func _add_selection_glow(card: Control) -> void:
	var glow := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0, 0, 0, 0)
	style.border_color = CARD_BORDER_SELECTED
	style.set_border_width_all(3)
	style.set_corner_radius_all(16)
	glow.add_theme_stylebox_override("panel", style)
	glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	glow.set_anchors_preset(Control.PRESET_FULL_RECT)
	card.add_child(glow)

# Nút bấm phẳng dùng trong Shop (danh mục, Mua/Trang bị, Quay lại) — kind quyết
# định màu: "buy" xanh lá, "equip"/"selected" vàng kim, "neutral" tím card mặc định.
func _style_shop_button(button: Button, kind: String) -> void:
	var base_color: Color
	var hover_color: Color
	var text_color := TEXT_ON_CARD
	match kind:
		"buy":
			base_color = BUY_GREEN
			hover_color = BUY_GREEN_HOVER
		"equip", "selected":
			base_color = EQUIP_GOLD
			hover_color = EQUIP_GOLD_HOVER
			text_color = Color(0.25, 0.18, 0.02, 1)
		_:
			base_color = CARD_BG
			hover_color = CARD_BG_HOVER

	var normal := StyleBoxFlat.new()
	normal.bg_color = base_color
	normal.set_corner_radius_all(12)
	button.add_theme_stylebox_override("normal", normal)

	var hover := StyleBoxFlat.new()
	hover.bg_color = hover_color
	hover.set_corner_radius_all(12)
	button.add_theme_stylebox_override("hover", hover)

	var pressed := StyleBoxFlat.new()
	pressed.bg_color = base_color * Color(0.85, 0.85, 0.85, 1)
	pressed.set_corner_radius_all(12)
	button.add_theme_stylebox_override("pressed", pressed)

	var disabled := StyleBoxFlat.new()
	disabled.bg_color = NEUTRAL_GREY
	disabled.set_corner_radius_all(12)
	button.add_theme_stylebox_override("disabled", disabled)

	button.add_theme_color_override("font_color", text_color)
	button.add_theme_color_override("font_hover_color", text_color)
	button.add_theme_color_override("font_pressed_color", text_color)
	button.add_theme_color_override("font_disabled_color", TEXT_ON_CARD_DIM)
	button.add_theme_font_size_override("font_size", 17)
	button.clip_text = true
	button.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	button.autowrap_mode = TextServer.AUTOWRAP_OFF

# Nút khối kính mờ tối dùng ở sảnh (nút Quay lại) — không phải chữ thuần vì đây là
# 1 nút thao tác thật cần trông "bấm được", khác với menu trái chỉ là danh sách.
func _style_chrome_button(button: Button) -> void:
	var normal := StyleBoxFlat.new()
	normal.bg_color = CHROME_BG
	normal.border_color = CHROME_BORDER
	normal.set_border_width_all(1)
	normal.set_corner_radius_all(10)
	button.add_theme_stylebox_override("normal", normal)

	var hover := StyleBoxFlat.new()
	hover.bg_color = CHROME_BG_HOVER
	hover.border_color = CHROME_BORDER
	hover.set_border_width_all(1)
	hover.set_corner_radius_all(10)
	button.add_theme_stylebox_override("hover", hover)

	button.add_theme_color_override("font_color", TEXT_LIGHT)
	button.add_theme_color_override("font_hover_color", ACCENT_GOLD)
	button.add_theme_color_override("font_outline_color", TEXT_OUTLINE)
	button.add_theme_constant_override("outline_size", 3)
	button.add_theme_font_size_override("font_size", 17)

# Margin 9-slice cho parchment_roll.png (426x163 gốc). LƯU Ý: margin phải nhỏ hơn
# nửa kích thước Ô ĐÍCH (control) đang dùng, không phải nửa kích thước ảnh gốc —
# nhầm cái này là đúng lỗi "vỡ khung" ban đầu.
# margin_v=30 (lần trước) hoá ra vẫn sai kiểu khác: đã dò pixel thật của
# parchment_roll.png (alpha theo từng cột) thì dải KHÔNG TRONG SUỐT chỉ nằm ổn
# định ở khoảng hàng ~13-29 (trên) và ~126-137 (dưới) — margin 30 ăn lố qua vùng
# trong suốt ở nhiều cột, khiến viền dưới/trên bị chỗ đặc chỗ rỗng (khách báo
# "mất phần dưới"). Hạ xuống 16 để nằm gọn trong dải luôn đặc, không lem nữa.
const MENU_BUTTON_MARGIN_H := 70
const MENU_BUTTON_MARGIN_V := 16

# Menu trái: nền cuộn giấy da (parchment_roll), is_primary dùng cho "Vào bàn chơi"
# (chữ to hơn + nhuộm ấm hơn) để nổi bật là hành động chính.
func _style_menu_button(button: Button, is_primary: bool, icon_path: String = "", tint_icon: bool = true) -> void:
	# Nền cuộn giấy da parchment_roll thay cho thanh kính mờ tối — chữ đổi sang màu
	# mực tối (INK_BROWN/INK_RED) vì giờ nền sáng màu, chữ sáng/vàng cũ sẽ mất chữ.
	# "Vào bàn chơi" (is_primary) nhuộm ấm hơn (ngả vàng kim rõ hơn) để nổi bật hơn
	# 3 nút còn lại, không tô đậm quá tay làm mất màu giấy da tự nhiên.
	var tint_normal: Color = Color(1.08, 0.98, 0.75, 1) if is_primary else Color(1, 1, 1, 1)
	var tint_hover: Color = Color(1.2, 1.05, 0.7, 1) if is_primary else Color(1.1, 1.04, 0.92, 1)
	for state in ["normal", "hover", "pressed", "disabled"]:
		var style := StyleBoxTexture.new()
		style.texture = load(MENU_BUTTON_TEX)
		style.texture_margin_left = MENU_BUTTON_MARGIN_H
		style.texture_margin_right = MENU_BUTTON_MARGIN_H
		style.texture_margin_top = MENU_BUTTON_MARGIN_V
		style.texture_margin_bottom = MENU_BUTTON_MARGIN_V
		# content_margin_left phải >= texture_margin_left, nếu không icon/chữ sẽ vẽ
		# đè lên đúng vùng hình cuộn giấy cuộn tròn (đã bị lỗi này 1 lần — icon "Vào
		# bàn chơi" nằm chìm dưới nếp cuộn giấy vì margin nội dung nhỏ hơn hẳn).
		style.content_margin_left = MENU_BUTTON_MARGIN_H + 4
		style.content_margin_right = MENU_BUTTON_MARGIN_H + 4
		style.content_margin_top = 10
		style.content_margin_bottom = 10
		match state:
			"hover":
				style.modulate_color = tint_hover
			"pressed":
				style.modulate_color = tint_normal * Color(0.85, 0.8, 0.75, 1)
			"disabled":
				style.modulate_color = Color(0.7, 0.68, 0.65, 0.6)
			_:
				style.modulate_color = tint_normal
		button.add_theme_stylebox_override(state, style)

	button.add_theme_color_override("font_color", INK_BROWN)
	button.add_theme_color_override("font_hover_color", INK_RED)
	button.add_theme_color_override("font_pressed_color", INK_RED)
	button.add_theme_color_override("font_disabled_color", INK_DIM)
	button.add_theme_color_override("font_outline_color", Color(0.16, 0.08, 0.03, 0.55))
	button.add_theme_constant_override("outline_size", 2)
	button.add_theme_font_override("font", _bold_font(button))
	button.add_theme_font_size_override("font_size", 27 if is_primary else 23)
	button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	button.clip_text = false
	button.autowrap_mode = TextServer.AUTOWRAP_OFF
	button.focus_mode = Control.FOCUS_NONE

	if not icon_path.is_empty():
		button.icon = load(icon_path)
		button.expand_icon = true
		button.add_theme_constant_override("icon_max_width", 26)
		button.add_theme_constant_override("h_separation", 14)
		if tint_icon:
			button.add_theme_color_override("icon_normal_color", INK_BROWN)
			button.add_theme_color_override("icon_hover_color", INK_RED)
			button.add_theme_color_override("icon_pressed_color", INK_RED)
			button.add_theme_color_override("icon_disabled_color", INK_DIM)

# Bục xem trước nhân vật không khung/hộp — nhân vật đứng tự do trên nền quán trọ
# 3D phía sau, đúng tinh thần Agrou.
func _style_preview_panel() -> void:
	preview_panel.add_theme_stylebox_override("panel", StyleBoxEmpty.new())

# Tên game chính ở Lobby (with_backdrop=true) dùng CÙNG cuộn giấy da parchment_roll
# với menu trái để đồng bộ 1 hệ thống thiết kế — to hơn (margin lớn hơn) vì đây là
# điểm nhấn quan trọng nhất trên đầu màn hình. Tiêu đề Shop (with_backdrop=false)
# giữ kiểu chữ vàng nổi trần cũ vì đã nằm sẵn trên nền tím, không cần thêm nền.
func _style_title_banner(label: Label, font_size: int, with_backdrop: bool = false) -> void:
	if with_backdrop:
		var style := StyleBoxTexture.new()
		style.texture = load(MENU_BUTTON_TEX)
		style.texture_margin_left = 90
		style.texture_margin_right = 90
		style.texture_margin_top = 16
		style.texture_margin_bottom = 16
		# content_margin >= texture_margin cùng lý do đã ghi ở _style_menu_button —
		# tránh icon/chữ đè lên phần cuộn giấy cuộn tròn 2 đầu.
		style.content_margin_left = 94
		style.content_margin_right = 94
		style.content_margin_top = 16
		style.content_margin_bottom = 16
		style.modulate_color = Color(1.05, 0.96, 0.78, 1)
		label.add_theme_stylebox_override("normal", style)
		label.add_theme_color_override("font_color", INK_BROWN)
		label.add_theme_color_override("font_outline_color", Color(0.16, 0.08, 0.03, 0.5))
		label.add_theme_constant_override("outline_size", 2)
		label.add_theme_font_override("font", _bold_font(label))
	else:
		label.add_theme_stylebox_override("normal", StyleBoxEmpty.new())
		label.add_theme_color_override("font_color", ACCENT_GOLD)
		label.add_theme_color_override("font_outline_color", TEXT_OUTLINE)
		label.add_theme_constant_override("outline_size", TEXT_OUTLINE_SIZE)
	label.add_theme_font_size_override("font_size", font_size)

# Viên "pill" xu góc trên-phải — khối kính mờ tối bo tròn hoàn toàn, gọn nhẹ.
func _style_coins_label() -> void:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.08, 0.07, 0.06, 0.75)
	style.border_color = Color(1, 0.85, 0.5, 0.4)
	style.set_border_width_all(1)
	style.set_corner_radius_all(20)
	style.content_margin_left = 14
	style.content_margin_right = 14
	style.content_margin_top = 6
	style.content_margin_bottom = 6
	coins_box.add_theme_stylebox_override("panel", style)

# Nền cả bảng Shop: khối tím than bo góc lớn kiểu Goose Goose Duck, phẳng hoàn
# toàn (không texture) để tương phản rõ với sảnh tối bên ngoài.
func _style_shop_background() -> void:
	var style := StyleBoxFlat.new()
	style.bg_color = SHOP_BG
	style.set_corner_radius_all(24)
	style.content_margin_left = 24
	style.content_margin_top = 20
	style.content_margin_right = 24
	style.content_margin_bottom = 20
	shop_page.add_theme_stylebox_override("panel", style)

# Ô tìm kiếm trên cùng Shop — LineEdit mặc định nền trắng, phải nhuộm lại tối cho
# khớp tông tím than, không thì lạc quẻ.
func _style_search_bar() -> void:
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(0.15, 0.13, 0.24, 0.9)
	normal.border_color = CARD_BORDER
	normal.set_border_width_all(1)
	normal.set_corner_radius_all(10)
	normal.content_margin_left = 12
	normal.content_margin_right = 12
	search_bar.add_theme_stylebox_override("normal", normal)
	var focus := normal.duplicate()
	focus.border_color = ACCENT_GOLD
	search_bar.add_theme_stylebox_override("focus", focus)
	search_bar.add_theme_color_override("font_color", TEXT_ON_CARD)
	search_bar.add_theme_color_override("font_placeholder_color", TEXT_ON_CARD_DIM)
	search_bar.add_theme_font_size_override("font_size", 16)

# Panel chi tiết vật phẩm ở giữa (giống GGD) — nền tối hơn card thường 1 chút để
# tách biệt rõ với lưới item bên phải.
func _style_detail_panel() -> void:
	var style := StyleBoxFlat.new()
	style.bg_color = SHOP_BG.lightened(0.06)
	style.border_color = CARD_BORDER
	style.set_border_width_all(1)
	style.set_corner_radius_all(16)
	style.content_margin_left = 14
	style.content_margin_right = 14
	style.content_margin_top = 16
	style.content_margin_bottom = 16
	detail_panel.add_theme_stylebox_override("panel", style)
	detail_name.add_theme_color_override("font_color", TEXT_ON_CARD)
	detail_desc.add_theme_color_override("font_color", TEXT_ON_CARD_DIM)
	detail_price.add_theme_color_override("font_color", ACCENT_GOLD)

func _on_coins_changed(new_amount: int) -> void:
	coins_label.text = "%d" % new_amount

func _on_play_pressed() -> void:
	var option := _get_selected_play_option()
	if option.is_empty() or not option.available:
		return
	get_tree().change_scene_to_file(option.scene)

func _get_selected_play_option() -> Dictionary:
	for o in PLAY_OPTIONS:
		if o.id == CurrencyManager.equipped_play_option_id:
			return o
	return PLAY_OPTIONS[0]

func _get_selected_play_option_index() -> int:
	for i in range(PLAY_OPTIONS.size()):
		if PLAY_OPTIONS[i].id == CurrencyManager.equipped_play_option_id:
			return i
	return 0

func _on_play_option_step(delta: int) -> void:
	var count := PLAY_OPTIONS.size()
	var next_index := (_get_selected_play_option_index() + delta + count) % count
	CurrencyManager.equip_play_option(PLAY_OPTIONS[next_index].id)
	_refresh_play_selector()
	_refresh_play_button()

func _refresh_play_selector() -> void:
	var option := _get_selected_play_option()
	play_name_label.text = "%s%s" % [option.name, "" if option.available else " (sắp ra mắt)"]

func _on_shop_pressed() -> void:
	home_view.visible = false
	shop_page.visible = true
	_refresh_shop()

func _on_close_shop_pressed() -> void:
	shop_page.visible = false
	home_view.visible = true
	if character_preview:
		character_preview.reset_preview()

func _on_item_preview(item: Dictionary) -> void:
	if not character_preview or not item.has("model_path"):
		return
	if item.type == "character_skin":
		character_preview.preview_skin(item.model_path)
	elif item.type == "glasses":
		character_preview.preview_glasses(item.model_path)

# Rê chuột ra khỏi thẻ đang xem thử (chưa mua/trang bị) thì trả bục xem trước về
# đúng nhân vật/kính đang thật sự trang bị — tránh xem thử 1 lần rồi bục cứ giữ
# nguyên món chưa sở hữu đó mãi, dễ khiến người chơi tưởng nhầm là đã trang bị.
func _on_item_preview_end() -> void:
	if character_preview:
		character_preview.reset_preview()

func _on_ad_pressed() -> void:
	ad_button.disabled = true
	ad_button.text = "Đang xem quảng cáo..."
	await get_tree().create_timer(AD_WATCH_SECONDS).timeout
	CurrencyManager.add_coins(AD_REWARD)
	ad_button.disabled = false
	ad_button.text = "Xem quảng cáo (+%d xu)" % AD_REWARD

func _refresh_play_button() -> void:
	var option := _get_selected_play_option()
	if option.is_empty() or not option.available:
		play_button.disabled = true
		play_button.text = "Sắp ra mắt"
		return
	play_button.disabled = false
	play_button.text = "VÀO BÀN CHƠI"

func _refresh_categories() -> void:
	for child in category_sidebar.get_children():
		child.queue_free()
	for category in CATEGORIES:
		category_sidebar.add_child(_build_category_tab(category))

func _build_category_tab(category: Dictionary) -> Button:
	var is_selected: bool = category.id == selected_category
	var button := Button.new()
	button.text = category.icon
	button.tooltip_text = category.name
	button.custom_minimum_size = Vector2(56, 56)
	button.size_flags_horizontal = SIZE_SHRINK_CENTER
	button.focus_mode = Control.FOCUS_NONE
	button.alignment = HORIZONTAL_ALIGNMENT_CENTER

	var base_color: Color = CARD_BG_HOVER if is_selected else CARD_BG
	var border_color: Color = CARD_BORDER_SELECTED if is_selected else CARD_BORDER
	var border_width := 2 if is_selected else 1

	var normal := StyleBoxFlat.new()
	normal.bg_color = base_color
	normal.border_color = border_color
	normal.set_border_width_all(border_width)
	normal.set_corner_radius_all(14)
	button.add_theme_stylebox_override("normal", normal)

	var hover := StyleBoxFlat.new()
	hover.bg_color = CARD_BG_HOVER
	hover.border_color = border_color
	hover.set_border_width_all(border_width)
	hover.set_corner_radius_all(14)
	button.add_theme_stylebox_override("hover", hover)

	button.add_theme_font_size_override("font_size", 24)

	button.pressed.connect(_on_category_selected.bind(category.id))
	return button

func _on_category_selected(category_id: String) -> void:
	selected_category = category_id
	_refresh_categories()
	_refresh_shop()

func _on_search_text_changed(new_text: String) -> void:
	search_text = new_text
	_refresh_shop()

func _get_filtered_items() -> Array:
	var search_lower := search_text.to_lower()
	var filtered: Array = []
	for item in ShopData.ITEMS:
		if selected_category != "all" and item.type != selected_category:
			continue
		if not search_lower.is_empty() and not item.name.to_lower().contains(search_lower):
			continue
		filtered.append(item)
	return filtered

func _refresh_shop() -> void:
	for child in shop_items_container.get_children():
		child.queue_free()
	var filtered := _get_filtered_items()
	var still_visible := false
	for item in filtered:
		if item.id == selected_shop_item_id:
			still_visible = true
			break
	if not still_visible:
		selected_shop_item_id = filtered[0].id if filtered.size() > 0 else ""
	for item in filtered:
		shop_items_container.add_child(_build_item_card(item))
	_refresh_detail_panel()

# Bấm vào 1 thẻ trong lưới sẽ chọn nó hiện chi tiết ở panel giữa (giống GGD) —
# nút Mua/Trang bị giờ chỉ nằm trong panel chi tiết, không nằm trên từng thẻ nhỏ
# nữa để lưới đỡ rối, khớp đúng bố cục tham chiếu.
func _select_shop_item(item_id: String) -> void:
	if selected_shop_item_id == item_id:
		return
	selected_shop_item_id = item_id
	_refresh_shop()

func _on_favorite_toggled(item_id: String) -> void:
	CurrencyManager.toggle_favorite(item_id)
	_refresh_shop()

# Thẻ vật phẩm rút gọn: chỉ icon + viền màu theo độ hiếm + tim yêu thích góc trên
# phải. Tên/giá/mô tả/nút mua chuyển hết vào panel chi tiết ở giữa.
func _build_item_card(item: Dictionary) -> Control:
	var is_previewable: bool = item.type in ["character_skin", "glasses"]
	var rarity: String = item.get("rarity", "common")
	var rarity_color: Color = RARITY_INFO.get(rarity, RARITY_INFO["common"]).color
	var is_equippable: bool = item.type in ["table_color", "character_skin", "glasses", "pet"]
	var equipped: bool = is_equippable and _current_equipped_id(item.type) == item.id
	var is_selected: bool = item.id == selected_shop_item_id

	var card := Control.new()
	card.custom_minimum_size = Vector2(150, 150)

	var bg := PanelContainer.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style := StyleBoxFlat.new()
	style.bg_color = CARD_BG.lerp(rarity_color, 0.3)
	style.border_color = rarity_color
	style.set_border_width_all(2)
	style.set_corner_radius_all(14)
	style.set_content_margin_all(8)
	bg.add_theme_stylebox_override("panel", style)
	card.add_child(bg)

	if thumbnail_cache.has(item.id):
		var icon_texture := TextureRect.new()
		icon_texture.texture = thumbnail_cache[item.id]
		icon_texture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon_texture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		bg.add_child(icon_texture)
	else:
		var icon_label := Label.new()
		icon_label.text = item.get("icon", "🎁")
		icon_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		icon_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		icon_label.add_theme_font_size_override("font_size", 44)
		bg.add_child(icon_label)

	if equipped or is_selected:
		_add_selection_glow(card)

	var select_button := Button.new()
	select_button.flat = true
	select_button.focus_mode = Control.FOCUS_NONE
	select_button.set_anchors_preset(Control.PRESET_FULL_RECT)
	select_button.pressed.connect(_select_shop_item.bind(item.id))
	if is_previewable:
		select_button.mouse_entered.connect(_on_item_preview.bind(item))
		select_button.mouse_exited.connect(_on_item_preview_end)
	card.add_child(select_button)

	var is_favorited := CurrencyManager.is_favorited(item.id)
	# Nút tim to hơn (36x36, trước là 28x28) + có nền tròn mờ phía sau để dễ bấm
	# trúng bằng chuột thật và nhìn rõ là 1 nút bấm được, không phải chữ trôi nổi.
	var heart := Button.new()
	heart.focus_mode = Control.FOCUS_NONE
	heart.text = "♥" if is_favorited else "♡"
	heart.add_theme_font_size_override("font_size", 20)
	var heart_color: Color = Color(1.0, 0.35, 0.45, 1) if is_favorited else Color(1, 1, 1, 0.75)
	heart.add_theme_color_override("font_color", heart_color)
	heart.add_theme_color_override("font_hover_color", heart_color)
	heart.add_theme_color_override("font_pressed_color", heart_color)
	var heart_bg := StyleBoxFlat.new()
	heart_bg.bg_color = Color(0, 0, 0, 0.35)
	heart_bg.set_corner_radius_all(18)
	heart.add_theme_stylebox_override("normal", heart_bg)
	var heart_bg_hover := StyleBoxFlat.new()
	heart_bg_hover.bg_color = Color(0, 0, 0, 0.55)
	heart_bg_hover.set_corner_radius_all(18)
	heart.add_theme_stylebox_override("hover", heart_bg_hover)
	heart.add_theme_stylebox_override("pressed", heart_bg_hover)
	heart.anchor_left = 1.0
	heart.anchor_right = 1.0
	heart.offset_left = -40
	heart.offset_right = -4
	heart.offset_top = 4
	heart.offset_bottom = 40
	heart.pressed.connect(_on_favorite_toggled.bind(item.id))
	card.add_child(heart)

	return card

# Panel chi tiết ở giữa — hiện icon/độ hiếm/tên/mô tả/giá + đúng 1 nút hành động
# (Mua/Trang bị/Đang dùng) cho vật phẩm đang chọn trong lưới.
func _refresh_detail_panel() -> void:
	var item := ShopData.get_item(selected_shop_item_id)
	_disconnect_all(detail_action_button.pressed)
	if item.is_empty():
		detail_icon.text = "🎁"
		detail_rarity.text = ""
		detail_name.text = "Chọn 1 vật phẩm"
		detail_desc.text = ""
		detail_price.text = ""
		detail_action_button.visible = false
		return

	detail_action_button.visible = true
	detail_icon.text = item.get("icon", "🎁")
	var rarity: String = item.get("rarity", "common")
	var rarity_info: Dictionary = RARITY_INFO.get(rarity, RARITY_INFO["common"])
	detail_rarity.text = rarity_info.label
	detail_rarity.add_theme_color_override("font_color", rarity_info.color)
	detail_name.text = item.name
	detail_desc.text = item.get("desc", "")
	detail_price.text = "%d xu" % item.price

	var is_equippable: bool = item.type in ["table_color", "character_skin", "glasses", "pet"]
	var owned: bool = CurrencyManager.owns_item(item.id)
	var equipped: bool = is_equippable and _current_equipped_id(item.type) == item.id
	if equipped:
		detail_action_button.text = "Đang dùng"
		detail_action_button.disabled = true
		_style_shop_button(detail_action_button, "neutral")
	elif owned:
		if is_equippable:
			detail_action_button.text = "Trang bị"
			detail_action_button.disabled = false
			detail_action_button.pressed.connect(_on_equip_pressed.bind(item.id, item.type))
			_style_shop_button(detail_action_button, "equip")
		else:
			detail_action_button.text = "Đã sở hữu"
			detail_action_button.disabled = true
			_style_shop_button(detail_action_button, "neutral")
	else:
		detail_action_button.text = "Mua"
		detail_action_button.disabled = false
		detail_action_button.pressed.connect(_on_buy_pressed.bind(item.id, item.price))
		_style_shop_button(detail_action_button, "buy")

# DetailActionButton là 1 node cố định (không tạo lại mỗi lần refresh như card),
# nên phải gỡ hết kết nối cũ trước khi nối lại — nếu không mỗi lần chọn item mới
# sẽ cộng dồn nhiều callback cũ (bấm 1 lần mà mua/trang bị nhiều lần).
func _disconnect_all(sig: Signal) -> void:
	for connection in sig.get_connections():
		sig.disconnect(connection.callable)

func _current_equipped_id(item_type: String) -> String:
	match item_type:
		"table_color": return CurrencyManager.equipped_table_color_id
		"character_skin": return CurrencyManager.equipped_character_skin_id
		"glasses": return CurrencyManager.equipped_glasses_id
		"pet": return CurrencyManager.equipped_pet_id
	return ""

func _on_buy_pressed(item_id: String, price: int) -> void:
	if CurrencyManager.buy_item(item_id, price):
		_refresh_shop()

func _on_equip_pressed(item_id: String, item_type: String) -> void:
	match item_type:
		"table_color": CurrencyManager.equip_table_color(item_id)
		"character_skin": CurrencyManager.equip_character_skin(item_id)
		"glasses": CurrencyManager.equip_glasses(item_id)
		"pet": CurrencyManager.equip_pet(item_id)
	_refresh_shop()
	if character_preview and item_type in ["character_skin", "glasses"]:
		character_preview.reset_preview()
