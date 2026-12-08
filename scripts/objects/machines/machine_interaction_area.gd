extends "res://scripts/objects/interaction_area.gd"
 
signal player_entered
signal player_exited
 
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	super()
	# Listen to Area2D's built-in signals
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
 
func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_entered.emit()
 
func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_exited.emit()
 
