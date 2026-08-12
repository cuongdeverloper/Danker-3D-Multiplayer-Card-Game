extends Button

@export var hint_label: Control

func _ready() -> void:
	pressed.connect(_on_pressed)

func _on_pressed() -> void:
	if hint_label:
		hint_label.visible = not hint_label.visible
