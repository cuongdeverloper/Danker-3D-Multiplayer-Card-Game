extends Node

var socket := WebSocketPeer.new()

func _ready() -> void:
	var err = socket.connect_to_url("ws://localhost:8080")
	if err != OK:
		print("Lỗi kết nối: ", err)
	else:
		print("Đang thử kết nối tới server...")

func _process(delta: float) -> void:
	socket.poll()
	var state = socket.get_ready_state()

	if state == WebSocketPeer.STATE_OPEN:
		while socket.get_available_packet_count() > 0:
			var packet = socket.get_packet().get_string_from_utf8()
			print("Nhận từ server: ", packet)

	if Input.is_action_just_pressed("interact") and state == WebSocketPeer.STATE_OPEN:
		socket.send_text("Xin chào từ Godot!")
		print("Đã gửi tin nhắn tới server")
