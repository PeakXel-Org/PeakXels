extends Camera2D

func _ready() -> void:
	get_viewport().size_changed.connect(_fit_map)
	_fit_map()

func _fit_map() -> void:
	var ratio := get_viewport_rect().size / Vector2(1536, 864)
	zoom = Vector2.ONE * minf(ratio.x, ratio.y)
