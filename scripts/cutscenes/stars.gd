extends "res://scripts/ui/observatory_sky.gd"

var elapsed := 0.0


func _process(delta: float) -> void:
	if is_visible_in_tree():
		elapsed += delta
		set_drift(smoothstep(0, 10, elapsed))
