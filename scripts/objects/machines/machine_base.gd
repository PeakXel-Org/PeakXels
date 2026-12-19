class_name MachineBase
extends StaticBody2D
 
# One machine per room. It holds the room's main challenge.
#
# Flow:
#   Room entry  -> the room calls play_intro_dialogue() so the narration points the player here.
#   LOCKED      -> 1st interact: the tablet inspects the machine and shows what is wrong (problem_dialogue).
#                  Later interacts: still locked, shows what to do (locked_dialogue + sub-challenge progress).
#   AVAILABLE   -> all sub-challenges done. Interact opens the main challenge.
#   CHALLENGE_ACTIVE -> the main challenge is open. Interact re-opens it if the player closed it.
#   RESTORED    -> the main challenge scene called restore_machine().
#
# Animation: the AnimatedSprite2D plays "broken" until the machine is RESTORED, then "activated".
 
enum MachineState {
	LOCKED,
	AVAILABLE,
	CHALLENGE_ACTIVE,
	RESTORED
}
 
signal state_changed(new_state: MachineState)
# The dialogue system listens to this and shows the lines one by one.
signal dialogue_requested(lines: Array[String])
# Emitted on the first tablet inspection. The tablet UI can show get_inspection_info().
signal inspected(machine: MachineBase)
signal sub_challenge_completed(sub_challenge_id: StringName)
# The main challenge UI listens to this and opens the puzzle.
signal main_challenge_opened(machine: MachineBase)
signal main_challenge_completed(machine: MachineBase)
 
# Set these per machine in machine_01.tscn ... machine_06.tscn (Inspector panel).
@export var machine_id: StringName = &"machine"
@export var machine_name: String = "Unknown Machine"
# Narration when the player enters the room, pointing them to this machine.
@export var intro_dialogue: Array[String] = []
# Shown on the first tablet inspection: what is wrong with the machine.
@export var problem_dialogue: Array[String] = []
# Shown on every later interact while LOCKED: what to do before it opens.
@export var locked_dialogue: Array[String] = []
# Shown when the machine is restored and the player interacts again.
@export var restored_dialogue: Array[String] = []
# IDs of this room's sub-challenges that must be cleared to unlock the main challenge.
@export var required_sub_challenges: Array[StringName] = []
# Animation names inside the AnimatedSprite2D's SpriteFrames.
@export var broken_animation: StringName = &"broken"
@export var activated_animation: StringName = &"activated"
 
var current_state: MachineState = MachineState.LOCKED
var completed_sub_challenges: Array[StringName] = []
var has_been_inspected := false
var is_player_in_range := false
 
@onready var interaction_area: Area2D = $InteractionArea
@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
 
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	interaction_area.player_entered.connect(_on_player_entered)
	interaction_area.player_exited.connect(_on_player_exited)
 
	state_changed.connect(_on_state_change)
 
	# Start with the broken animation (the machine starts LOCKED).
	update_animation()
 
# The player presses the "interact" action while inside the InteractionArea.
func _unhandled_input(event: InputEvent) -> void:
	if is_player_in_range and event.is_action_pressed("interact"):
		interact()
		get_viewport().set_input_as_handled()
 
# This is giving notification or message that player enters and exits the range around the machine
func _on_player_entered() -> void:
	is_player_in_range = true
	print("Player entered the machine interaction range.")
 
func _on_player_exited() -> void:
	is_player_in_range = false
	print("Player exited the machine interaction range.")
 
# This needs adjustment in the future regarding actual response
func _on_state_change(new_state: MachineState) -> void:
	print("Signal received. New machine state:", MachineState.keys()[new_state])
	update_animation()
 
# Broken while LOCKED, AVAILABLE or CHALLENGE_ACTIVE; activated once RESTORED.
func update_animation() -> void:
	var animation_name := activated_animation if current_state == MachineState.RESTORED else broken_animation
	if animated_sprite.sprite_frames == null or not animated_sprite.sprite_frames.has_animation(animation_name):
		push_warning("%s has no '%s' animation in its SpriteFrames." % [machine_id, animation_name])
		return
	if animated_sprite.animation != animation_name or not animated_sprite.is_playing():
		animated_sprite.play(animation_name)
 
# The room calls this when the player enters, so the narration points to the machine.
func play_intro_dialogue() -> void:
	if current_state == MachineState.LOCKED and not intro_dialogue.is_empty():
		dialogue_requested.emit(intro_dialogue)
 
# What happens when the player toggles the machine.
func interact() -> void:
	match current_state:
		MachineState.LOCKED:
			if not has_been_inspected:
				# First visit: the tablet scans the machine and tells the player what is wrong.
				has_been_inspected = true
				inspected.emit(self)
				dialogue_requested.emit(problem_dialogue)
			else:
				# Still locked: remind the player what to do, with their progress.
				var lines: Array[String] = locked_dialogue.duplicate()
				lines.append("Sub-challenges cleared: %s" % get_sub_challenge_progress_text())
				dialogue_requested.emit(lines)
		MachineState.AVAILABLE:
			start_challenge()
		MachineState.CHALLENGE_ACTIVE:
			# The player closed the challenge earlier, so let them resume it.
			main_challenge_opened.emit(self)
		MachineState.RESTORED:
			if not restored_dialogue.is_empty():
				dialogue_requested.emit(restored_dialogue)
 
# This for the state management of the machine when player interacts
func set_machine_state(new_state: MachineState) -> void:
	var is_valid_transition := false
 
	# This is for proper transition of machine states.
	# Proper flow like: Locked first then when sub challenges are finished, the machine will be available then challenge is active, then after finishing, it will be restored.
	match current_state:
		MachineState.LOCKED:
			is_valid_transition = new_state == MachineState.AVAILABLE
 
		MachineState.AVAILABLE:
			is_valid_transition = new_state == MachineState.CHALLENGE_ACTIVE
 
		MachineState.CHALLENGE_ACTIVE:
			is_valid_transition = new_state == MachineState.RESTORED
 
	if is_valid_transition:
		current_state = new_state
		state_changed.emit(current_state)
		print("Machine change state to: ", MachineState.keys()[current_state])
	else:
		push_warning("Invalid machine state transition: %s -> %s" % [
			MachineState.keys()[current_state], MachineState.keys()[new_state]])
 
# A sub-challenge (or the progression system) calls this when the player clears it.
# When the last one is cleared, the machine unlocks.
func complete_sub_challenge(sub_challenge_id: StringName) -> void:
	if not required_sub_challenges.has(sub_challenge_id):
		push_warning("%s does not need sub-challenge '%s'." % [machine_id, sub_challenge_id])
		return
	if completed_sub_challenges.has(sub_challenge_id):
		return
 
	completed_sub_challenges.append(sub_challenge_id)
	sub_challenge_completed.emit(sub_challenge_id)
 
	if are_sub_challenges_complete():
		unlock_machine()
 
func are_sub_challenges_complete() -> bool:
	for sub_challenge_id in required_sub_challenges:
		if not completed_sub_challenges.has(sub_challenge_id):
			return false
	return true
 
func start_challenge() -> void:
	if current_state == MachineState.AVAILABLE:
		set_machine_state(MachineState.CHALLENGE_ACTIVE)
		main_challenge_opened.emit(self)
 
# The main challenge scene calls this when the player solves it.
func restore_machine() -> void:
	if current_state == MachineState.CHALLENGE_ACTIVE:
		set_machine_state(MachineState.RESTORED)
		main_challenge_completed.emit(self)
 
# This is for how the machine will be unlocked from locked state
func unlock_machine() -> void:
	if current_state == MachineState.LOCKED:
		set_machine_state(MachineState.AVAILABLE)
 
func get_sub_challenge_progress_text() -> String:
	return "%d/%d" % [completed_sub_challenges.size(), required_sub_challenges.size()]
 
# The data the tablet shows when the player inspects this machine.
func get_inspection_info() -> Dictionary:
	return {
		"machine_id": machine_id,
		"machine_name": machine_name,
		"state": MachineState.keys()[current_state],
		"sub_challenges_completed": completed_sub_challenges.size(),
		"sub_challenges_required": required_sub_challenges.size(),
	}
 
