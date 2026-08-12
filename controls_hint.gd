extends Label

const AUTO_HIDE_SECONDS := 9.0

var hide_timer: Timer

func _ready() -> void:
	hide_timer = Timer.new()
	hide_timer.one_shot = true
	hide_timer.wait_time = AUTO_HIDE_SECONDS
	hide_timer.timeout.connect(func(): visible = false)
	add_child(hide_timer)
	visibility_changed.connect(_on_visibility_changed)
	if visible:
		hide_timer.start()

func _on_visibility_changed() -> void:
	if visible:
		hide_timer.start()
	else:
		hide_timer.stop()
