
class_name MachineBase
extends StaticBody2D

# Manages the machine, its interactions, and its main challenge.
#
# Machine flow:
#   LOCKED           -> Sub-Challenges are still incomplete.
#   AVAILABLE        -> All required Sub-Challenges are completed.
#   CHALLENGE_ACTIVE -> The Main Challenge is open or can be reopened.
#   RESTORED         -> The Main Challenge is completed.
#
# The machine plays the "broken" animation until it is RESTORED.

enum MachineState {
	LOCKED,
	AVAILABLE,
	CHALLENGE_ACTIVE,
	RESTORED
}

signal state_changed(new_state: MachineState)
# Requests dialogue lines from the dialogue system.
signal dialogue_requested(lines: Array[String])
# Notifies the tablet UI when the machine is first inspected.
signal inspected(machine: MachineBase)
# Notifies the Main Challenge UI to open the challenge.
signal main_challenge_opened(machine: MachineBase)
signal main_challenge_completed(machine: MachineBase)

# Machine details configured in each inherited machine scene.
@export var machine_id: StringName = &"machine"
@export var machine_name: String = "Unknown Machine"
# Dialogue shown when the player enters the room.
@export var intro_dialogue: Array[String] = []
# Dialogue shown during the first machine inspection.
@export var problem_dialogue: Array[String] = []
# Dialogue shown while the machine is still locked.
@export var locked_dialogue: Array[String] = []
# Dialogue shown after the machine is restored.
@export var restored_dialogue: Array[String] = []
# Animation names in the AnimatedSprite2D's SpriteFrames.
@export var broken_animation: StringName = &"broken"
@export var activated_animation: StringName = &"activated"

var current_state: MachineState = MachineState.LOCKED
var has_been_inspected := false
var is_player_in_range := false

@onready var interaction_area: Area2D = $InteractionArea
@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var main_challenge: MainChallenge = $MainChallenge

# Connects signals and sets the initial machine animation.
func _ready() -> void:
	interaction_area.interacted.connect(interact)
	interaction_area.player_entered.connect(_on_player_entered)
	interaction_area.player_exited.connect(_on_player_exited)

	state_changed.connect(_on_state_change)

	update_animation()

# Handles the player's interaction input.
func _unhandled_input(event: InputEvent) -> void:
	if is_player_in_range and event.is_action_pressed("interact"):
		interact()
		get_viewport().set_input_as_handled()

# Updates the player's interaction range status.
func _on_player_entered() -> void:
	is_player_in_range = true
	print("Player entered the machine interaction range.")

func _on_player_exited() -> void:
	is_player_in_range = false
	print("Player exited the machine interaction range.")

# Handles machine state changes and updates its animation.
func _on_state_change(new_state: MachineState) -> void:
	print("Signal received. New machine state:", MachineState.keys()[new_state])
	update_animation()

# Plays the broken or activated animation based on the machine state.
func update_animation() -> void:
	var animation_name := activated_animation if current_state == MachineState.RESTORED else broken_animation
	if animated_sprite.sprite_frames == null or not animated_sprite.sprite_frames.has_animation(animation_name):
		push_warning("%s has no '%s' animation in its SpriteFrames." % [machine_id, animation_name])
		return
	if animated_sprite.animation != animation_name or not animated_sprite.is_playing():
		animated_sprite.play(animation_name)

# Shows the room's introductory dialogue while the machine is locked.
func play_intro_dialogue() -> void:
	if current_state == MachineState.LOCKED and not intro_dialogue.is_empty():
		dialogue_requested.emit(intro_dialogue)

# Handles interactions based on the current machine state.
func interact() -> void:
	match current_state:
		MachineState.LOCKED:
			if not has_been_inspected:
				# Shows the machine's problem during the first inspection.
				has_been_inspected = true
				inspected.emit(self)
				dialogue_requested.emit(problem_dialogue)
			else:
				# Shows the remaining requirements and challenge progress.
				var lines: Array[String] = locked_dialogue.duplicate()
				lines.append("Sub-challenges cleared: %s" % get_sub_challenge_progress_text())
				dialogue_requested.emit(lines)

		MachineState.AVAILABLE:
			start_challenge()

		MachineState.CHALLENGE_ACTIVE:
			# Reopens the Main Challenge if the player closed it.
			main_challenge_opened.emit(self)

		MachineState.RESTORED:
			if not restored_dialogue.is_empty():
				dialogue_requested.emit(restored_dialogue)

# Controls valid transitions between machine states.
func set_machine_state(new_state: MachineState) -> void:
	var is_valid_transition := false

	# Allows only the expected machine state progression.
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
			MachineState.keys()[current_state], MachineState.keys()[new_state]
		])

# Unlocks the machine when all required Sub-Challenges are completed.
func unlock_machine() -> void:
	if current_state == MachineState.LOCKED:
		set_machine_state(MachineState.AVAILABLE)

# Opens the Main Challenge when the machine is available.
func start_challenge() -> void:
	if current_state == MachineState.AVAILABLE:
		set_machine_state(MachineState.CHALLENGE_ACTIVE)
		main_challenge_opened.emit(self)

# Restores the machine after the Main Challenge is completed.
func restore_machine() -> void:
	if current_state == MachineState.CHALLENGE_ACTIVE:
		set_machine_state(MachineState.RESTORED)
		main_challenge_completed.emit(self)

# Returns the current Sub-Challenge completion progress.
func get_sub_challenge_progress_text() -> String:
	return main_challenge.get_sub_challenge_progress_text()

# Returns the machine information displayed by the tablet.
func get_inspection_info() -> Dictionary:
	return {
		"machine_id": machine_id,
		"machine_name": machine_name,
		"state": MachineState.keys()[current_state],
		"sub_challenges_completed": main_challenge.get_completed_sub_challenge_count(),
		"sub_challenges_required": main_challenge.get_required_sub_challenge_count(),
	}
