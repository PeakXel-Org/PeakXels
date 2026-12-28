extends "res://scripts/ui/cinematic.gd"

const ARRIVAL = "res://scenes/cutscenes/arrival.tscn"


func _change_scene() -> Error:
	# The arrival scene inherits the playable tutorial. Skip loads the bare map.
	if completed:
		return get_tree().change_scene_to_file(ARRIVAL)
	return super()
