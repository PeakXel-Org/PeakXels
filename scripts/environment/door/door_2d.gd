#Door reusable component
# place "@export var target_door: StaticBody2D" at the top after 'extends' line
# add the line "target_door.opening()" in the challenge completion check of the machine script.

extends StaticBody2D

@export var IdleAnimation := "DoorIdleNS"
@export var OpenAnimation := "DoorOpeningNS"
@export var CloseAnimation := "DoorClosingNS"

@export var is_left_door := false
@export var is_right_door := false

@onready var DoorAnimation = $DoorAnimations
@onready var DoorClosedCollision = $EntryColliosion
@onready var ArrowIndicator = $ArrowIndicator

var is_door_open = false
var right_arrow_offset = -75

func _ready():
	ArrowIndicator.hide()
	
func _process(_delta):
	var ArrowAnimation = sin(Time.get_ticks_msec() * 0.005) * 5
	
	if is_left_door:
		ArrowIndicator.position.x = ArrowAnimation
	elif is_right_door:
		ArrowIndicator.position.x = right_arrow_offset + ArrowAnimation
	else:
		ArrowIndicator.position.y = ArrowAnimation

func doortoggle():   #this for doors that on be opened and closed anytime
	is_door_open = !is_door_open
	if is_door_open:
			opening()
	else:
			closing()
		
func idle():
	DoorAnimation.play(IdleAnimation)
	
func opening():
	if is_door_open:
		return
	is_door_open = true
	ArrowIndicator.visible = true
	DoorAnimation.play(OpenAnimation)
	DoorClosedCollision.set_deferred("disabled", true)
	
func closing():
	if !is_door_open:
		return
	is_door_open = false
	DoorAnimation.play(CloseAnimation)
	DoorClosedCollision.set_deferred("disabled", false)
	await DoorAnimation.animation_finished
	if DoorAnimation.animation == CloseAnimation:
		DoorAnimation.play(IdleAnimation)

func _on_disable_arrow(body):
	print("hide arrow")
	if body.name == "CharacterBody2D":  #Update player name here if changed
		ArrowIndicator.hide()
