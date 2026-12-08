extends CharacterBody2D

@export var Speed = 200

var placing_tablet := false
var idle_frame = "idle_south"


func _ready() -> void:
	$AnimatedSprite2D.play(idle_frame)

func _process(_delta: float) -> void:
	if placing_tablet:
		return
	move_and_slide()
	player_movement()


func player_movement() -> void:
	if Input.is_action_pressed("up"):
		velocity = Vector2.UP * Speed
		$AnimatedSprite2D.play("walking_north")
		idle_frame = "idle_north"

	elif Input.is_action_pressed("down"):
		velocity = Vector2.DOWN * Speed
		$AnimatedSprite2D.play("walking_south")
		idle_frame = "idle_south"

	elif Input.is_action_pressed("left"):
		velocity = Vector2.LEFT * Speed
		$AnimatedSprite2D.play("walking_west")
		idle_frame = "idle_west"

	elif Input.is_action_pressed("right"):
		velocity = Vector2.RIGHT * Speed
		$AnimatedSprite2D.play("walking_east")
		idle_frame = "idle_east"

	else:
		velocity = Vector2.ZERO
		$AnimatedSprite2D.play(idle_frame)


func place_tablet(target_position: Vector2) -> void:
	var offset := target_position - global_position
	var direction: String = idle_frame.trim_prefix("idle_")
	if absf(offset.x) > absf(offset.y):
		direction = "east" if offset.x > 0 else "west"
	elif not is_zero_approx(offset.y):
		direction = "south" if offset.y > 0 else "north"

	idle_frame = "idle_" + direction
	placing_tablet = true
	velocity = Vector2.ZERO
	$AnimatedSprite2D.play("placing_tablet_" + direction)
	await $AnimatedSprite2D.animation_finished
	$AnimatedSprite2D.play(idle_frame)
	placing_tablet = false
