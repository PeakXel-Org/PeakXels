extends Area2D

signal interacted
signal travel_requested(player: CharacterBody2D)

@onready var hint: Button = $Hint
var actor: CharacterBody2D


func _ready() -> void:
	hint.hide()
	body_entered.connect(_approach)
	body_exited.connect(_leave)
	interacted.connect(_travel)
	hint.pressed.connect(_use_hint)


func _approach(body: Node2D) -> void:
	if body.is_in_group("player") and body.has_node("InteractionController"):
		actor = body
		actor.get_node("InteractionController").add_target(self)
		hint.show()


func _leave(body: Node2D) -> void:
	if body == actor:
		actor.get_node("InteractionController").remove_target(self)
		actor = null
		hint.hide()


func _use_hint() -> void:
	if is_instance_valid(actor):
		actor.get_node("InteractionController").interact_with(self)


func _travel() -> void:
	if is_instance_valid(actor) and overlaps_body(actor):
		hint.hide()
		travel_requested.emit(actor)
