extends Node2D

# F6 previews a shot on its own. The parent cinematic handles normal playback.
func _ready() -> void:
	if get_tree().current_scene == self:
		get_viewport().size_changed.connect(_fit_preview)
		_fit_preview()
		$AnimationPlayer.play(&"shot")


func _fit_preview() -> void:
	var screen := get_viewport_rect().size
	scale = Vector2.ONE * minf(screen.x / 1800.0, screen.y / 800.0)
	position = (screen - Vector2(1800, 800) * scale) * 0.5
