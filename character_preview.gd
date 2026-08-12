extends Node3D

const POSE_ROTATION_DEG := 0.0
const DEFAULT_CHARACTER_PATH := "res://character/Idle.fbx"
const GLASSES_HEAD_BONE := "mixamorig_Head"
const GLASSES_OFFSET_POSITION := Vector3(0, 0.15, 0.06)
const GLASSES_OFFSET_SCALE := Vector3(0.4, 0.4, 0.4)

@onready var anim_player: AnimationPlayer = $Idle/AnimationPlayer

var glasses_attachment: BoneAttachment3D = null
var has_swapped_skin: bool = false

func _ready() -> void:
	reset_preview()
	# Nhân vật mặc định (chưa đổi skin) chưa từng được lệnh play animation — đứng
	# tư thế bind-pose (2 tay dang ngang) thay vì idle. Bug có sẵn, chỉ không rõ khi
	# bục xem trước còn nhỏ; giờ phóng to nên lộ rõ.
	if anim_player and anim_player.has_animation("mixamo_com"):
		anim_player.play("mixamo_com")
	# Trước đây tự xoay liên tục (rotate_y mỗi frame) — bỏ theo yêu cầu, đứng yên 1
	# góc nghiêng nhẹ cố định để thấy rõ dáng người thay vì quay vòng vòng.
	rotation.y = deg_to_rad(POSE_ROTATION_DEG)

# Xem thử 1 nhân vật khác lên bục — gọi khi rê chuột vào 1 món trong Shop,
# chưa mua/trang bị thật, chỉ đổi hình lúc xem.
func preview_skin(model_path: String) -> void:
	_swap_skin(model_path)

func preview_glasses(model_path: String) -> void:
	_show_glasses(model_path)

# Quay lại đúng nhân vật + kính đang thật sự trang bị (gọi khi đóng Shop
# hoặc sau khi mua/trang bị xong để cập nhật lại "mặc định" của bục xem trước).
# Nếu chưa từng đổi model (chưa ai trang bị/xem thử nhân vật khác) thì GIỮ NGUYÊN
# node "Idle" gốc trong scene này — tránh load lại "Idle.fbx" một cách thô, có thể
# mất material override đã set sẵn và gây loang trắng trên mesh.
func reset_preview() -> void:
	var equipped_skin_id: String = CurrencyManager.equipped_character_skin_id
	if has_swapped_skin or not equipped_skin_id.is_empty():
		var skin_path := DEFAULT_CHARACTER_PATH
		if not equipped_skin_id.is_empty():
			var skin := ShopData.get_item(equipped_skin_id)
			if skin.has("model_path"):
				skin_path = skin.model_path
		_swap_skin(skin_path)
	if not CurrencyManager.equipped_glasses_id.is_empty():
		var item := ShopData.get_item(CurrencyManager.equipped_glasses_id)
		if item.has("model_path"):
			_show_glasses(item.model_path)
			return
	_clear_glasses()

func _swap_skin(model_path: String) -> void:
	var scene: PackedScene = load(model_path)
	if not scene:
		return
	var old_idle: Node3D = get_node_or_null("Idle")
	if not old_idle:
		return
	has_swapped_skin = true
	_clear_glasses()
	var new_idle: Node3D = scene.instantiate()
	new_idle.name = "Idle"
	new_idle.transform = old_idle.transform
	remove_child(old_idle)
	old_idle.free()
	add_child(new_idle)
	move_child(new_idle, 0)
	anim_player = new_idle.find_child("AnimationPlayer", true, false)
	if anim_player:
		if anim_player.has_animation_library(""):
			anim_player.remove_animation_library("")
		anim_player.add_animation_library("", load("res://animations/player_animations.tres"))
		if anim_player.has_animation("mixamo_com"):
			anim_player.play("mixamo_com")
	_fit_camera_to_model(new_idle)

# Thay vì phóng to/thu nhỏ nhân vật cho khớp camera cố định (dễ vỡ hình nếu đo
# sai kích thước gốc), camera bục xem trước sẽ tự lùi xa/lại gần theo đúng kích
# thước THẬT của model — dù đo có lệch, camera vẫn luôn canh vừa khung, không
# bao giờ bị phóng to bất thường như phóng to nhân vật + camera đứng yên.
func _fit_camera_to_model(root: Node3D) -> void:
	var camera: Camera3D = get_parent().get_node_or_null("Camera3D")
	if not camera:
		return
	var bounds := _compute_full_aabb(root)
	if bounds.size.length() < 0.01:
		return
	var world_center: Vector3 = root.global_transform * bounds.get_center()
	var half_height: float = bounds.size.y * 0.5
	var half_width: float = max(bounds.size.x, bounds.size.z) * 0.5
	var radius: float = max(half_height, half_width)
	# Nhân 1.1 (trước là 1.6) để nhân vật đứng gần/to hơn, kiểu Agrou — chấp nhận
	# có thể hụt đỉnh đầu 1 chút thay vì canh quá an toàn làm nhân vật nhỏ xa.
	var distance: float = radius / sin(deg_to_rad(camera.fov) * 0.5) * 1.1
	camera.position = Vector3(world_center.x, world_center.y, world_center.z + distance)
	camera.look_at(world_center, Vector3.UP)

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

func _show_glasses(model_path: String) -> void:
	_clear_glasses()
	var scene: PackedScene = load(model_path)
	if not scene:
		return
	var skeleton: Skeleton3D = get_node_or_null("Idle/Skeleton3D")
	if not skeleton:
		return
	glasses_attachment = BoneAttachment3D.new()
	glasses_attachment.bone_name = GLASSES_HEAD_BONE
	skeleton.add_child(glasses_attachment)
	var glasses: Node3D = scene.instantiate()
	glasses.position = GLASSES_OFFSET_POSITION
	glasses.scale = GLASSES_OFFSET_SCALE
	glasses_attachment.add_child(glasses)

func _clear_glasses() -> void:
	if glasses_attachment and is_instance_valid(glasses_attachment):
		glasses_attachment.queue_free()
	glasses_attachment = null
