extends RefCounted


static func center(overlay: Control, panel: Control) -> void:
	var zoom := minf(overlay.size.x / 1080.0, overlay.size.y / 720.0)
	panel.scale = Vector2.ONE * zoom
	panel.position = (overlay.size - panel.size * zoom) / 2
