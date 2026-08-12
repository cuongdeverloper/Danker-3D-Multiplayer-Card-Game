extends Label

var hide_timer: Timer

func _ready() -> void:
	visible = false
	hide_timer = Timer.new()
	hide_timer.one_shot = true
	hide_timer.wait_time = 3.0
	hide_timer.timeout.connect(func(): visible = false)
	add_child(hide_timer)

func show_message(text: String, auto_hide: bool = true) -> void:
	self.text = text
	visible = not text.is_empty()
	if visible and auto_hide:
		hide_timer.start()
	elif visible:
		hide_timer.stop()
