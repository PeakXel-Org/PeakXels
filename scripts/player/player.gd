extends CharacterBody2D

@export var Speed = 400

var idle_frame = "idle_north"

var last_walk_frame := -1

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var walking_sound: AudioStreamPlayer = $WalkingSound

func _ready() -> void:
	sprite.play(idle_frame)
	$UI/SettingsPanel.hide()

func _process(_delta: float) -> void:
	move_and_slide()
	_update_footsteps()
	player_movement()

func _update_footsteps() -> void:
	if get_position_delta().is_zero_approx() or not sprite.animation.begins_with("walking_"):
		last_walk_frame = -1
		return

	# Start on a planted foot, then follow the two contacts in the walk cycle.
	if last_walk_frame == -1:
		sprite.set_frame_and_progress(2, 0.0)
	if sprite.frame == last_walk_frame:
		return
	last_walk_frame = sprite.frame
	if sprite.frame in [2, 6] and not walking_sound.playing:
		walking_sound.play()

func _play_walk(animation: StringName) -> void:
	if sprite.animation == animation:
		return
	# Turning mid-stride should keep the same foot and timing.
	var frame := sprite.frame
	var progress := sprite.frame_progress
	sprite.play(animation)
	if last_walk_frame != -1:
		sprite.set_frame_and_progress(frame, progress)

# player directions 
func player_movement() -> void:
	if Input.is_action_pressed("up"):
		velocity = Vector2.UP * Speed
		_play_walk("walking_north")
		idle_frame = "idle_north"

	elif Input.is_action_pressed("down"):
		velocity = Vector2.DOWN * Speed
		_play_walk("walking_south")
		idle_frame = "idle_south"

	elif Input.is_action_pressed("left"):
		velocity = Vector2.LEFT * Speed
		_play_walk("walking_west")
		idle_frame = "idle_west"

	elif Input.is_action_pressed("right"):
		velocity = Vector2.RIGHT * Speed
		_play_walk("walking_east")
		idle_frame = "idle_east"

	else:
		velocity = Vector2.ZERO
		sprite.play(idle_frame)
