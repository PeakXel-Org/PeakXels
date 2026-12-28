extends CharacterBody2D

@export var Speed = 200

var placing_tablet := false
var idle_frame := "idle_south"

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D


func _ready() -> void:
	sprite.play(idle_frame)


func _physics_process(_delta: float) -> void:
	if placing_tablet:
		return
	velocity = _movement_direction() * Speed
	move_and_slide()
	if velocity.is_zero_approx():
		sprite.play(idle_frame)
	else:
		var facing := _facing_direction(velocity)
		idle_frame = "idle_" + facing
		sprite.play("walking_" + facing)


# Keep the existing four-way input priority when two directions are held.
func _movement_direction() -> Vector2:
	if Input.is_action_pressed("up"):
		return Vector2.UP
	if Input.is_action_pressed("down"):
		return Vector2.DOWN
	if Input.is_action_pressed("left"):
		return Vector2.LEFT
	if Input.is_action_pressed("right"):
		return Vector2.RIGHT
	return Vector2.ZERO


func _facing_direction(offset: Vector2) -> String:
	if absf(offset.x) > absf(offset.y):
		return "east" if offset.x > 0 else "west"
	if not is_zero_approx(offset.y):
		return "south" if offset.y > 0 else "north"
	return idle_frame.trim_prefix("idle_")


func place_tablet(target_position: Vector2) -> void:
	var direction := _facing_direction(target_position - global_position)
	idle_frame = "idle_" + direction
	placing_tablet = true
	velocity = Vector2.ZERO
	var animation := "placing_tablet_" + direction
	# A missing, interrupted or looping clip must never block the interaction.
	if sprite.sprite_frames.has_animation(animation):
		sprite.play(animation)
		var remaining := 1.3
		while sprite.is_playing() and sprite.animation == animation and remaining > 0:
			await get_tree().process_frame
			remaining -= get_process_delta_time()
	sprite.play(idle_frame)
	placing_tablet = false
