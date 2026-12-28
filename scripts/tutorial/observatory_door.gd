extends Area2D

signal interacted

const TABLET_LOCK := preload("res://scenes/tutorial/tablet_lock.tscn")

@export var destination: PackedScene

@onready var threshold := $Threshold
@onready var hint: CanvasLayer = $Hint

var challenge: CanvasLayer
var actor: CharacterBody2D
var opening := false
var previous_disable_mode: CollisionObject2D.DisableMode


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	interacted.connect(_inspect_lock)
	$DoorButton.pressed.connect(_select_door)
	challenge = TABLET_LOCK.instantiate()
	add_child(challenge)
	challenge.cancelled.connect(_resume)
	challenge.solved.connect(_unlock)


func get_facing_position() -> Vector2:
	return $Threshold/DoorAnimations.global_position


func _select_door() -> void:
	if is_instance_valid(actor) and not opening and not challenge.visible:
		actor.get_node("InteractionController").interact_with(self)


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		var controller := body.get_node_or_null("InteractionController")
		if controller:
			actor = body
			hint.visible = not opening
			$DoorButton.visible = not opening
			controller.add_target(self)


func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		var controller := body.get_node_or_null("InteractionController")
		if controller:
			hint.hide()
			$DoorButton.hide()
			controller.remove_target(self)


func _inspect_lock() -> void:
	if opening or challenge.visible or not is_instance_valid(actor) or not overlaps_body(actor):
		return
	# Keep the interaction area active while the tablet pauses movement.
	previous_disable_mode = actor.disable_mode
	actor.disable_mode = CollisionObject2D.DISABLE_MODE_KEEP_ACTIVE
	actor.process_mode = Node.PROCESS_MODE_DISABLED
	hint.hide()
	$DoorButton.hide()
	actor.get_node("UI/TouchControls").hide()
	if threshold.is_door_open:
		_enter_observatory()
	else:
		challenge.begin()


func _resume() -> void:
	hint.visible = overlaps_body(actor)
	$DoorButton.visible = hint.visible
	actor.process_mode = Node.PROCESS_MODE_INHERIT
	actor.disable_mode = previous_disable_mode
	actor.get_node("UI/TouchControls").show()


func _unlock() -> void:
	opening = true
	var sprite: AnimatedSprite2D = actor.get_node("AnimatedSprite2D")
	sprite.process_mode = Node.PROCESS_MODE_PAUSABLE
	await _walk_to_threshold(sprite)
	threshold.opening()
	$Threshold/ArrowIndicator.hide()
	await $Threshold/DoorAnimations.animation_finished
	await _walk_inside(sprite)
	_enter_observatory()


func _walk_to_threshold(sprite: AnimatedSprite2D) -> void:
	sprite.play("walking_north")
	var approach := create_tween()
	approach.tween_property(actor, "global_position", to_global(Vector2(0, -34)), 0.65)
	await approach.finished
	sprite.play("idle_north")


func _walk_inside(sprite: AnimatedSprite2D) -> void:
	sprite.play("walking_north")
	var enter := create_tween()
	enter.tween_property(actor, "global_position", to_global(Vector2(0, -70)), 0.52)
	enter.parallel().tween_property(actor, "modulate:a", 0.0, 0.35).set_delay(0.17)
	await enter.finished


func _enter_observatory() -> void:
	var error := get_tree().change_scene_to_packed(destination)
	if error != OK:
		opening = false
		actor.modulate.a = 1
		actor.global_position = global_position
		actor.get_node("AnimatedSprite2D").process_mode = Node.PROCESS_MODE_INHERIT
		_resume()
		push_error("Could not enter the observatory: " + error_string(error))
