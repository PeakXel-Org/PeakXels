extends CanvasLayer

signal interaction_pressed
signal interaction_released


func _ready() -> void:
	for button: TouchScreenButton in [$Up, $Down, $Left, $Right]:
		button.action = button.name.to_lower()
		button.pressed.connect(_set_pressed.bind(button, true))
		button.released.connect(_set_pressed.bind(button, false))


func _set_pressed(button: TouchScreenButton, pressed: bool) -> void:
	button.modulate.a = 0.5 if pressed else 1.0


func set_interaction_available(available: bool) -> void:
	$ActionAnchor/Unavailable.visible = not available
	$ActionAnchor/Interact.visible = available
