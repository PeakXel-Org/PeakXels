#Door reusable component
# place "@export var target_door: StaticBody2D" at the top after 'extends' line
# add the line "target_door.opening()" in the challenge completion check of the machine script.

extends StaticBody2D

@export var IdleAnimation := "DoorIdleNS"
@export var OpenAnimation := "DoorOpeningNS"
@export var CloseAnimation := "DoorClosingNS"

@onready var DoorAnimation = $DoorAnimations2D
@onready var DoorClosedCollision = $EntryColliosion2D
@onready var ArrowIndicator = $ArrowIndicator

var is_door_open = false

func _ready():
	ArrowIndicator.hide()
	
func _process(delta):
	$ArrowIndicator.position.y = sin(Time.get_ticks_msec() * 0.005) * 5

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

func _on_disable_arrow(body: Node2D) -> void:
	if body.name == "Player":  #Update player name here if changed
		ArrowIndicator.hide()
