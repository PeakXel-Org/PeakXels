extends CharacterBody2D

@export var Speed = 400

var idle_frame = "idle_south"

func _ready() -> void:
	$AnimatedSprite2D.play(idle_frame)
	$UI/SettingsPannel.hide()
	
func _process(_delta: float) -> void:
	move_and_slide()
	player_movement()

func _on_pause_pressed() -> void:
	$UI/Pause.hide()
	$UI/TouchControls.hide()
	$UI/SettingsPannel.show()

	$UI/SettingsPannel/PanelContainer/SettingsPannelAnimation.play(
        "SettingsPannelAnimation"
	)

	get_tree().paused = true

func _on_resume_button_pressed():
	$UI/Pause.show()
	$UI/TouchControls.show()
	$UI/SettingsPannel.hide()
	get_tree().paused = false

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


	
