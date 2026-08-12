extends Node3D
class_name PetFollower

const FOLLOW_DISTANCE := 1.4
const FOLLOW_SPEED := 4.0
const ROTATE_SPEED := 6.0

var target: Node3D

func _process(delta: float) -> void:
	if not target:
		return
	var behind_point: Vector3 = target.global_position + target.global_transform.basis.z * FOLLOW_DISTANCE
	global_position = global_position.lerp(behind_point, clamp(FOLLOW_SPEED * delta, 0.0, 1.0))
	var to_target := target.global_position - global_position
	to_target.y = 0
	if to_target.length() > 0.05:
		var target_rot := atan2(to_target.x, -to_target.z)
		rotation.y = lerp_angle(rotation.y, target_rot, clamp(ROTATE_SPEED * delta, 0.0, 1.0))
