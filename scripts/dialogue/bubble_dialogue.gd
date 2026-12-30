# Reusable bubble dialogue
# IMPORTANT: The dialogue should be under the player node and the player should be assigned to the dialogue via the inspector
# How it works: Player interacts with the machine -> dialogue reads the machine state -> outputs proper dialogue
# To connect: add a @export to the machine and target the "Bubble Dialogue" node
#			add "dialogue_bubble.show_[type of dialogue]_dialogue(current_machine)" 
# Types (currently available): "machine_state" -> for machine interactions
#							"player_thoughts" -> for player's own thoughts

extends Node2D

@export var player: CharacterBody2D

@onready var body:= $BoxBody
@onready var label:= $BoxBody/ScriptText
@onready var arrow:= $BoxArrow
@onready var left:= $BoxBody/Left
@onready var right:= $BoxBody/Right
@onready var center:= $BoxBody/Center

var body_offset = Vector2(4, -50)
var padding = 50
var display_time = 5
var message_id = 0
var center_array = []
var body_width = 0

# this is so the idle dialogue plays automatically
var idle_time = 0
var idle_delay = randf_range(15, 30) #15-30 seconds

# this defines the path for the scripts
var dialogue_path = "res://scripts/dialogue/"

var locked_dlg = "machine_locked_dialogue"
var restored_dlg = "machine_restored_dialogue"
var inspection_dlg = "machine_inspection_dialogue" #this dialogue appears if the machine is in available state
var player_idle_dlg = "player_idle_thoughts_dialogue"

#temporary input triggers =======================================================
func _unhandled_input(event):
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_1:
				show_random_text(inspection_dlg)
			KEY_2:
				show_random_text(locked_dlg)
			KEY_3:
				show_random_text(restored_dlg)
			KEY_4:
				show_random_text(player_idle_dlg)
#temporary input triggers =======================================================

func _ready() -> void:
	body.hide()
	arrow.hide()
	center.hide()
	
	for sprite in [left, center, right]:
		sprite.centered = false

func _process(delta):
	update_position()
	
	if player.velocity.length() < 1:
		idle_time += delta
		print("Idle time: ", idle_time)
		
		if idle_time >= idle_delay:
			show_player_thoughts_dialogue()
			idle_time = 0
	else:
		idle_time = 0
		
func update_position():
	global_position = player.global_position + body_offset

	body.position = Vector2(-body_width / 2, 0)
	arrow.position = Vector2(0, center.texture.get_height())

func show_random_text(type: String):
	var path = dialogue_path + type + ".txt"
	if not FileAccess.file_exists(path):
		return
	var phrases = FileAccess.get_file_as_string(path).split("\n",false)
	if not phrases.is_empty():
			show_thought(phrases[randi_range(0, phrases.size() - 1)].strip_edges())

# this takes the current machine state so it will trigger the correct response dialogue
func show_machine_state_dialogue(current_machine: Node2D):
	if not is_instance_valid(current_machine):
		return
	match current_machine.current_state:
		current_machine.MachineState.LOCKED:
			show_random_text(locked_dlg)
		current_machine.MachineState.RESTORED:
			show_random_text(restored_dlg)
		current_machine.MachineState.AVAILABLE	:
			show_random_text(inspection_dlg)

# this shows random player thoughts if the player is not moving
func show_player_thoughts_dialogue():
	show_random_text(player_idle_dlg)
	
# this arranges the bubble and text above the player, also handles the bubble expanding function
func show_thought(text: String):
	message_id += 1
	var current_id = message_id
	label.text = text
	
	var font = label.get_theme_font("font")
	var font_size = label.get_theme_font_size("font_size")
	var text_width = font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	
	var size = center.texture.get_size()
	var count = maxi(1, ceili((text_width + padding) / size.x) - 2)
	body_width = (count + 2) * size.x

	for part in center_array:
		body.remove_child(part)
		part.queue_free()
	center_array.clear()

	left.position = Vector2.ZERO
	
	# this doubles the center tile so the bubble can expand based on word length	
	for i in range(count):
		var tile = center.duplicate()
		body.add_child(tile)
		tile.position = Vector2((i + 1) * size.x, 0)
		tile.show()
		center_array.append(tile)

	right.position = Vector2((count + 1) * size.x, 0)


	label.position = Vector2.ZERO
	label.size = Vector2(body_width, size.y)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.z_index = 1

	update_position()

	body.show()
	arrow.show()

	await get_tree().create_timer(display_time).timeout

	if current_id == message_id:
		body.hide()
		arrow.hide()
