extends Area3D

@export var main_camera: Camera3D
@export var table_camera: Camera3D
@export var seat: Node3D

var player_in_zone = false
var current_player: Node3D = null

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _on_body_entered(body: Node3D) -> void:
	if body.name == "Player":
		player_in_zone = true
		current_player = body

func _on_body_exited(body: Node3D) -> void:
	if body.name == "Player" and not current_player.is_sitting:
		player_in_zone = false
		current_player = null

func _process(delta: float) -> void:
	if player_in_zone and current_player and Input.is_action_just_pressed("interact"):
		if not current_player.is_sitting:
			current_player.sit_down(seat.global_position)
			main_camera.current = false
			table_camera.current = true
		else:
			current_player.stand_up()
			table_camera.current = false
			main_camera.current = true
			player_in_zone = false
