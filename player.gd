extends CharacterBody3D
const SPEED = 10.0
const MOUSE_SENSITIVITY = 0.0015
const PITCH_MIN = deg_to_rad(-40)
const PITCH_MAX = deg_to_rad(60)
const STAND_ARM_LENGTH = 3
const SEATED_ARM_LENGTH = 2.8
const FIRST_PERSON_ARM_LENGTH = 0.4
const FIRST_PERSON_HEIGHT_OFFSET = 0.15
const CURSOR_SIZE := 56
# Vị trí đầu mũi trỏ đo được trên ảnh gốc cursor.png (480x480), dùng để tính hotspot
const CURSOR_SOURCE_TIP := Vector2(149, 64)
const CURSOR_SOURCE_SIZE := 480.0
const SIT_ANIMATION_PATH := "res://character/Sitting Idle.fbx"
const SIT_ANIMATION_NAME := &"sit"
var gravity = ProjectSettings.get_setting("physics/3d/default_gravity")
var is_sitting = false
var is_first_person = false
var seat_index = -1
var camera_pitch: float = 0.0
@export var hand_display: HBoxContainer
@export var bot_seats: Array[Node3D] = []
@onready var anim_player: AnimationPlayer = $Idle/AnimationPlayer
@onready var camera_pivot: Node3D = $CameraPivot
@onready var spring_arm: SpringArm3D = $CameraPivot/SpringArm3D
var body_meshes: Array[MeshInstance3D] = []

func _ready() -> void:
	_apply_character_skin()
	_load_sit_animation()
	anim_player.play("mixamo_com")
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	_collect_body_meshes()
	is_first_person = false
	_toggle_first_person()
	_apply_custom_cursor()
	_apply_glasses()
	_spawn_pet()

# Kính/khẩu trang là phụ kiện cứng nên gắn vào 1 xương đầu duy nhất qua
# BoneAttachment3D — không cần rig theo cả khung xương như áo quần.
# GLASSES_OFFSET_* là số đoán tạm, gần như chắc chắn cần dò lại bằng mắt qua tab Remote.
const GLASSES_HEAD_BONE := "mixamorig_Head"
const GLASSES_OFFSET_POSITION := Vector3(0, 0.15, 0.06)
const GLASSES_OFFSET_SCALE := Vector3(0.4, 0.4, 0.4)

func _apply_glasses() -> void:
	var glasses_id: String = CurrencyManager.equipped_glasses_id
	if glasses_id.is_empty():
		return
	var item := ShopData.get_item(glasses_id)
	if item.is_empty() or not item.has("model_path"):
		return
	var scene: PackedScene = load(item.model_path)
	if not scene:
		push_warning("Không tải được model kính: " + str(item.model_path))
		return
	var skeleton: Skeleton3D = get_node_or_null("Idle/Skeleton3D")
	if not skeleton:
		return
	var attachment := BoneAttachment3D.new()
	attachment.bone_name = GLASSES_HEAD_BONE
	skeleton.add_child(attachment)
	var glasses: Node3D = scene.instantiate()
	glasses.position = GLASSES_OFFSET_POSITION
	glasses.scale = GLASSES_OFFSET_SCALE
	attachment.add_child(glasses)

# Pet đi theo nhân vật, tồn tại độc lập trong scene (không phải con của Player)
# để không bị xoay dính theo hướng quay của người chơi.
const PET_SCALE := Vector3(0.5, 0.5, 0.5)

func _spawn_pet() -> void:
	var pet_id: String = CurrencyManager.equipped_pet_id
	if pet_id.is_empty():
		return
	var item := ShopData.get_item(pet_id)
	if item.is_empty() or not item.has("model_path"):
		return
	var scene: PackedScene = load(item.model_path)
	if not scene:
		push_warning("Không tải được model pet: " + str(item.model_path))
		return
	var pet: Node3D = scene.instantiate()
	pet.scale = PET_SCALE
	var follower := PetFollower.new()
	follower.add_child(pet)
	get_parent().add_child(follower)
	follower.global_position = global_position
	follower.target = self

# Nếu người chơi đã mua + trang bị 1 nhân vật khác trong Shop, thay hẳn model "Idle"
# gốc bằng model đã chọn — vẫn giữ tên node "Idle" nên mọi $Idle/... trong code khác
# không cần đổi gì. Animation/khung xương dùng chung vì mọi nhân vật Mixamo đều gắn
# cùng 1 kiểu tên xương "mixamorig_...".
func _apply_character_skin() -> void:
	var skin_id: String = CurrencyManager.equipped_character_skin_id
	if skin_id.is_empty():
		return
	var skin := ShopData.get_item(skin_id)
	if skin.is_empty() or not skin.has("model_path"):
		return
	var scene: PackedScene = load(skin.model_path)
	if not scene:
		push_warning("Không tải được model trang phục: " + str(skin.model_path))
		return
	var old_idle: Node3D = get_node_or_null("Idle")
	if not old_idle:
		return
	var new_idle: Node3D = scene.instantiate()
	new_idle.name = "Idle"
	var old_height := _compute_model_height(old_idle)
	var new_height := _compute_model_height(new_idle)
	new_idle.transform = old_idle.transform
	if old_height > 0.01 and new_height > 0.01:
		# Giới hạn an toàn: nếu đo chiều cao bị sai lệch bất thường (mesh lỗi/thiếu),
		# hệ số scale tính ra có thể siêu to/siêu nhỏ khiến nhân vật vỡ hình hoàn toàn.
		var scale_factor: float = clamp(old_height / new_height, 0.3, 3.0)
		new_idle.scale = new_idle.scale * scale_factor
	remove_child(old_idle)
	old_idle.free()
	add_child(new_idle)
	move_child(new_idle, 0)
	var new_anim_player: AnimationPlayer = new_idle.find_child("AnimationPlayer", true, false)
	if new_anim_player:
		anim_player = new_anim_player
		if anim_player.has_animation_library(""):
			anim_player.remove_animation_library("")
		anim_player.add_animation_library("", load("res://animations/player_animations.tres"))

# Đo chiều cao thật của mesh nhân vật (không tính transform ngoài của "root") bằng
# cách gộp AABB của mọi MeshInstance3D bên trong — dùng để tự tính hệ số scale cho
# nhân vật thay thế khớp chiều cao nhân vật gốc, vì mỗi nhân vật Mixamo có thể được
# xuất ở tỉ lệ gốc khác nhau.
func _compute_model_height(root: Node3D) -> float:
	var combined_aabb := AABB()
	var has_aabb := false
	var root_inverse: Transform3D = root.global_transform.affine_inverse()
	for mesh in root.find_children("*", "MeshInstance3D", true, false):
		var mesh_instance: MeshInstance3D = mesh
		if not mesh_instance.mesh:
			continue
		var relative_transform: Transform3D = root_inverse * mesh_instance.global_transform
		var mesh_aabb: AABB = relative_transform * mesh_instance.mesh.get_aabb()
		if has_aabb:
			combined_aabb = combined_aabb.merge(mesh_aabb)
		else:
			combined_aabb = mesh_aabb
			has_aabb = true
	return combined_aabb.size.y

# Animation "Sitting Idle.fbx" tải từ Mixamo được import riêng (không nằm sẵn
# trong player_animations.tres), nên phải tự nạp và gộp vào thư viện animation
# dùng chung lúc chạy game — cách này không cần đụng tới Godot editor để "save to file".
func _load_sit_animation() -> void:
	var library := anim_player.get_animation_library("")
	if library == null or library.has_animation(SIT_ANIMATION_NAME):
		return
	var scene: PackedScene = load(SIT_ANIMATION_PATH)
	if not scene:
		push_warning("Không tải được " + SIT_ANIMATION_PATH)
		return
	var temp := scene.instantiate()
	var source_player: AnimationPlayer = temp.find_child("AnimationPlayer", true, false)
	if source_player:
		var source_library := source_player.get_animation_library("")
		if source_library:
			var names := source_library.get_animation_list()
			if names.size() > 0:
				library.add_animation(SIT_ANIMATION_NAME, source_library.get_animation(names[0]))
	temp.free()

func _apply_custom_cursor() -> void:
	var tex := _build_cursor_texture()
	if not tex:
		return
	var hotspot := (CURSOR_SOURCE_TIP / CURSOR_SOURCE_SIZE) * CURSOR_SIZE
	# Đăng ký cho cả 2 hình dạng con trỏ đang dùng trong game, không thì khi rê
	# chuột vào lá bài (đổi sang CURSOR_POINTING_HAND) sẽ tự rớt về icon mặc định của Windows.
	Input.set_custom_mouse_cursor(tex, Input.CURSOR_ARROW, hotspot)
	Input.set_custom_mouse_cursor(tex, Input.CURSOR_POINTING_HAND, hotspot)

func _exit_tree() -> void:
	Input.set_custom_mouse_cursor(null, Input.CURSOR_ARROW)
	Input.set_custom_mouse_cursor(null, Input.CURSOR_POINTING_HAND)

# cursor.png là ảnh nền trắng đục (không có kênh alpha), nên phải tự "tách nền trắng"
# thành trong suốt dựa theo độ trắng của từng pixel, rồi thu nhỏ về cỡ con trỏ thật.
func _build_cursor_texture() -> ImageTexture:
	var image := Image.new()
	if image.load("res://cursor.png") != OK:
		return null
	image.convert(Image.FORMAT_RGBA8)
	image.resize(CURSOR_SIZE, CURSOR_SIZE, Image.INTERPOLATE_LANCZOS)
	for y in range(image.get_height()):
		for x in range(image.get_width()):
			var c := image.get_pixel(x, y)
			var whiteness: float = min(c.r, min(c.g, c.b))
			var alpha: float = 1.0 - whiteness
			if alpha > 0.02:
				var inv_a := 1.0 / alpha
				image.set_pixel(x, y, Color(
					clamp((c.r - whiteness) * inv_a, 0.0, 1.0),
					clamp((c.g - whiteness) * inv_a, 0.0, 1.0),
					clamp((c.b - whiteness) * inv_a, 0.0, 1.0),
					alpha
				))
			else:
				image.set_pixel(x, y, Color(0, 0, 0, 0))
	return ImageTexture.create_from_image(image)

const FACE_MESH_KEYWORDS := ["mouth", "eye", "brow", "teeth", "tongue", "lash"]

# Ẩn mesh mặt lúc bật FPS — dò theo từ khoá trong tên thay vì tên cứng của 1 nhân
# vật cụ thể, để hoạt động được với bất kỳ model nào đổi vào từ Shop.
func _collect_body_meshes() -> void:
	body_meshes.clear()
	var idle := get_node_or_null("Idle")
	if not idle:
		return
	for mesh in idle.find_children("*", "MeshInstance3D", true, false):
		var lower_name := (mesh.name as String).to_lower()
		for keyword in FACE_MESH_KEYWORDS:
			if lower_name.contains(keyword):
				body_meshes.append(mesh)
				break

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and event.keycode == KEY_TAB:
		if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
			if hand_display:
				hand_display.set_cards_interactive(true)
		else:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
			if hand_display:
				hand_display.set_cards_interactive(false)
		return
	if event is InputEventKey and event.pressed and event.keycode == KEY_V:
		_toggle_first_person()
		return
	if is_sitting and event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_RIGHT:
		if event.pressed:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
			if hand_display:
				hand_display.set_cards_interactive(false)
		else:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
			if hand_display:
				hand_display.set_cards_interactive(true)
		return
	if is_sitting and event is InputEventKey and event.pressed:
		if event.keycode == KEY_1:
			_look_at_bot(0)
			return
		elif event.keycode == KEY_2:
			_look_at_bot(1)
			return
		elif event.keycode == KEY_3:
			_look_at_bot(2)
			return
		elif event.keycode == KEY_0:
			camera_pivot.rotation.y = 0.0
			camera_pitch = deg_to_rad(-10)
			camera_pivot.rotation.x = camera_pitch
			return
	if event is InputEventMouseButton and event.pressed and not is_sitting:
		if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		if is_sitting:
			camera_pivot.rotate_y(-event.relative.x * MOUSE_SENSITIVITY)
		else:
			rotate_y(-event.relative.x * MOUSE_SENSITIVITY)
		camera_pitch = clamp(camera_pitch - event.relative.y * MOUSE_SENSITIVITY, PITCH_MIN, PITCH_MAX)
		camera_pivot.rotation.x = camera_pitch

func _toggle_first_person() -> void:
	is_first_person = not is_first_person
	if is_first_person:
		camera_pivot.position.y += FIRST_PERSON_HEIGHT_OFFSET
	else:
		camera_pivot.position.y -= FIRST_PERSON_HEIGHT_OFFSET
	_apply_camera_distance()
	for mesh in body_meshes:
		mesh.visible = not is_first_person

func _apply_camera_distance() -> void:
	if is_first_person:
		spring_arm.spring_length = FIRST_PERSON_ARM_LENGTH
	elif is_sitting:
		spring_arm.spring_length = SEATED_ARM_LENGTH
	else:
		spring_arm.spring_length = STAND_ARM_LENGTH

func _physics_process(delta: float) -> void:
	if is_sitting:
		velocity = Vector3.ZERO
		return
	if not is_on_floor():
		velocity.y -= gravity * delta
	var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	if direction:
		velocity.x = direction.x * SPEED
		velocity.z = direction.z * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		velocity.z = move_toward(velocity.z, 0, SPEED)
	move_and_slide()
	_update_animation(input_dir)

func _update_animation(input_dir: Vector2) -> void:
	var target_anim := "mixamo_com"
	if input_dir != Vector2.ZERO:
		if input_dir.y < 0:
			target_anim = "walk"
		elif input_dir.y > 0:
			target_anim = "walk_backward"
		elif input_dir.x > 0:
			target_anim = "strafe_right"
		elif input_dir.x < 0:
			target_anim = "strafe_left"
	if anim_player.current_animation != target_anim:
		anim_player.play(target_anim, 0.2)

func sit_down(seat_position: Vector3, look_target: Vector3 = Vector3.ZERO) -> void:
	is_sitting = true
	global_position = seat_position
	var target := Vector3(look_target.x, global_position.y, look_target.z)
	if target.distance_to(global_position) > 0.1:
		look_at(target, Vector3.UP)
	if anim_player.has_animation(SIT_ANIMATION_NAME):
		anim_player.play(SIT_ANIMATION_NAME, 0.2)
	else:
		anim_player.play("mixamo_com", 0.2)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if hand_display:
		hand_display.set_cards_interactive(true)
	_apply_camera_distance()
	camera_pivot.rotation.y = 0.0
	camera_pitch = deg_to_rad(-10)
	camera_pivot.rotation.x = camera_pitch

func stand_up() -> void:
	is_sitting = false
	anim_player.play("mixamo_com", 0.2)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	_apply_camera_distance()
	camera_pivot.rotation.y = 0.0
	camera_pitch = 0.0
	camera_pivot.rotation.x = camera_pitch

func _look_at_bot(index: int) -> void:
	if index >= bot_seats.size() or not bot_seats[index]:
		return
	var seat := bot_seats[index]
	var target := Vector3(seat.global_position.x, camera_pivot.global_position.y, seat.global_position.z)
	if target.distance_to(camera_pivot.global_position) > 0.1:
		camera_pivot.look_at(target, Vector3.UP)
		camera_pitch = clamp(camera_pivot.rotation.x, PITCH_MIN, PITCH_MAX)
		camera_pivot.rotation.x = camera_pitch
		
func play_card_action() -> void:
	if not anim_player.has_animation("throw"):
		return
	anim_player.play("throw", 0.15)
	await anim_player.animation_finished
	if is_sitting and anim_player.has_animation(SIT_ANIMATION_NAME):
		anim_player.play(SIT_ANIMATION_NAME, 0.2)
	elif is_sitting:
		anim_player.play("mixamo_com", 0.2)
