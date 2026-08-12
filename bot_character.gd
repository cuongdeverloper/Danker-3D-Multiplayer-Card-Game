extends CharacterBody3D

const SIT_ANIMATION_PATH := "res://character/Sitting Idle.fbx"
const SIT_ANIMATION_NAME := &"sit"

@onready var anim_player: AnimationPlayer = $Idle/AnimationPlayer

func _ready() -> void:
	_load_sit_animation()
	if anim_player.has_animation(SIT_ANIMATION_NAME):
		anim_player.play(SIT_ANIMATION_NAME)
	else:
		anim_player.play("mixamo_com")

# Bot lúc nào cũng ngồi sẵn ở bàn nên chỉ cần nạp animation ngồi 1 lần rồi phát luôn,
# không cần chuyển qua lại như player. Xem player.gd để biết vì sao phải tự nạp kiểu này.
func _load_sit_animation() -> void:
	var library := anim_player.get_animation_library("")
	if library == null or library.has_animation(SIT_ANIMATION_NAME):
		return
	var scene: PackedScene = load(SIT_ANIMATION_PATH)
	if not scene:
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
