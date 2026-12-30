extends Area2D

signal interacted
signal travel_requested(player: CharacterBody2D)

@onready var ladder_button: TextureButton = $LadderButton
var actor: CharacterBody2D


func _ready() -> void:
	ladder_button.hide()
	body_entered.connect(_approach)
	body_exited.connect(_leave)
	interacted.connect(_travel)
	ladder_button.pressed.connect(_select_ladder)


func _approach(body: Node2D) -> void:
	if body.is_in_group("player") and body.has_node("InteractionController"):
		actor = body
		actor.get_node("InteractionController").add_target(self)
		ladder_button.show()


func _leave(body: Node2D) -> void:
	if body == actor:
		actor.get_node("InteractionController").remove_target(self)
		actor = null
		ladder_button.hide()


func _select_ladder() -> void:
	if is_instance_valid(actor):
		actor.get_node("InteractionController").interact_with(self)


func _travel() -> void:
	if is_instance_valid(actor) and overlaps_body(actor):
		ladder_button.hide()
		travel_requested.emit(actor)
