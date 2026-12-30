extends Camera2D

## Ease the view upward as the player climbs the steps so the arch stays in frame.
@export var entrance: Node2D
@export var entrance_zoom := 1.85
@export var look_ahead := 92.0

@onready var walking_zoom := zoom


func _process(_delta: float) -> void:
	if not is_current() or not entrance:
		return
	var distance := global_position.distance_to(entrance.global_position)
	var approach := 1.0 - smoothstep(100.0, 310.0, distance)
	zoom = walking_zoom.lerp(Vector2.ONE * entrance_zoom, approach)
	offset.y = -look_ahead * approach
