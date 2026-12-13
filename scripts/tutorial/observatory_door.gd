extends Area2D

signal interacted

@export var destination: PackedScene


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	interacted.connect(_enter_observatory)


func get_facing_position() -> Vector2:
	return $Threshold.global_position


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		var controller := body.get_node_or_null("InteractionController")
		if controller:
			controller.add_target(self)


func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		var controller := body.get_node_or_null("InteractionController")
		if controller:
			controller.remove_target(self)


func _enter_observatory() -> void:
	var error := get_tree().change_scene_to_packed(destination)
	if error != OK:
		push_error("Could not enter the observatory: " + error_string(error))
