extends Area2D

signal interacted

## Optional point to face when the interaction zone extends away from the object.
@export var facing_point: Node2D


func get_facing_position() -> Vector2:
	return facing_point.global_position if facing_point else global_position


func _ready() -> void:
	body_entered.connect(_register_player)
	body_exited.connect(_unregister_player)


func _register_player(body: Node2D) -> void:
	if body.is_in_group("player"):
		body.get_node("InteractionController").add_target(self)


func _unregister_player(body: Node2D) -> void:
	if body.is_in_group("player") and body.has_node("InteractionController"):
		body.get_node("InteractionController").remove_target(self)
