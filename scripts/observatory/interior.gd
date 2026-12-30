extends Node2D

@onready var lower_ladder := $Environment/CellarLadder
@onready var upper_ladder := $UpperCellar/ReturnLadder
@onready var curtain: ColorRect = $Transition/Curtain
var traveling := false


func _ready() -> void:
	lower_ladder.travel_requested.connect(_travel.bind(lower_ladder, upper_ladder, "north"))
	upper_ladder.travel_requested.connect(_travel.bind(upper_ladder, lower_ladder, "south"))


# Keep both rooms loaded so leaving the floor preserves its challenge state.
func _travel(player: CharacterBody2D, origin: Area2D, destination: Area2D, direction: String) -> void:
	if traveling:
		return
	traveling = true
	player.set_physics_process(false)
	player.velocity = Vector2.ZERO
	player.get_node("UI/TouchControls").hide()
	var sprite: AnimatedSprite2D = player.get_node("AnimatedSprite2D")
	# Align with the rails before climbing, even when approaching from the side.
	var rung: Vector2 = origin.get_node("Rung").global_position
	var alignment := Vector2(rung.x, player.global_position.y)
	sprite.play("walking_" + direction)
	var departure := create_tween()
	departure.tween_property(player, "global_position", alignment, 0.12)
	departure.tween_property(player, "global_position", rung, 0.45)
	departure.parallel().tween_property(curtain, "color:a", 1.0, 0.28).set_delay(0.17)
	await departure.finished

	player.global_position = destination.get_node("Landing").global_position
	player.get_node("FollowCamera").reset_smoothing()
	player.get_node("FollowCamera").force_update_scroll()
	player.set("idle_frame", "idle_" + direction)
	sprite.play("idle_" + direction)
	await create_tween().tween_property(curtain, "color:a", 0.0, 0.32).finished
	player.get_node("UI/TouchControls").show()
	player.set_physics_process(true)
	traveling = false
