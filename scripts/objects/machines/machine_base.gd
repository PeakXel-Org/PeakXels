class_name MachineBase
extends StaticBody2D


# Machine lifecycle
enum MachineState {
	LOCKED,
	AVAILABLE,
	CHALLENGE_ACTIVE,
	RESTORED
}


# Signals
signal state_changed(new_state: MachineState)
signal dialogue_requested(lines: Array[String])
signal inspected(machine: MachineBase)
signal main_challenge_opened(machine: MachineBase)
signal main_challenge_completed(machine: MachineBase)


# Machine identification
@export var machine_id: StringName = &"machine"
@export var machine_name: String = "Unknown Machine"


# Machine dialogue
@export var intro_dialogue: Array[String] = []
@export var problem_dialogue: Array[String] = []
@export var locked_dialogue: Array[String] = []
@export var restored_dialogue: Array[String] = []


# Animation names
@export var broken_animation: StringName = &"broken"
@export var activated_animation: StringName = &"activated"


# Current machine state
var current_state: MachineState = MachineState.LOCKED

var has_been_inspected := false
var is_player_in_range := false


# Machine child nodes
@onready var interaction_area: Area2D = get_node_or_null("InteractionArea") as Area2D
@onready var animated_sprite: AnimatedSprite2D = get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D
@onready var main_challenge: MainChallenge = get_node_or_null("MainChallenge") as MainChallenge


# Initializes machine connections and animation.
func _ready() -> void:
	if interaction_area == null:
		push_error("%s is missing InteractionArea." % machine_id)
		return

	if animated_sprite == null:
		push_error("%s is missing AnimatedSprite2D." % machine_id)
		return

	if main_challenge == null:
		push_error("%s is missing MainChallenge." % machine_id)
		return

	interaction_area.player_entered.connect(_on_player_entered)
	interaction_area.player_exited.connect(_on_player_exited)
 
	state_changed.connect(_on_state_change)
 
	# Start with the broken animation (the machine starts LOCKED).
	update_animation()


# Handles player interaction input.
func _unhandled_input(event: InputEvent) -> void:
	if is_player_in_range and event.is_action_pressed("interact"):
		interact()
		get_viewport().set_input_as_handled()


# Updates player interaction range.
func _on_player_entered() -> void:
	is_player_in_range = true
	print("Player entered the machine interaction range.")


func _on_player_exited() -> void:
	is_player_in_range = false
	print("Player exited the machine interaction range.")


# Handles machine state changes.
func _on_state_change(new_state: MachineState) -> void:
	print("Machine state changed to: ", MachineState.keys()[new_state])
	update_animation()


# Updates the machine animation.
func update_animation() -> void:
	if animated_sprite == null:
		return

	var animation_name: StringName = (
		activated_animation
		if current_state == MachineState.RESTORED
		else broken_animation
	)

	if animated_sprite.sprite_frames == null:
		push_warning("%s has no SpriteFrames resource." % machine_id)
		return

	if not animated_sprite.sprite_frames.has_animation(animation_name):
		push_warning(
			"%s has no '%s' animation in its SpriteFrames."
			% [machine_id, animation_name]
		)
		return

	if animated_sprite.animation != animation_name or not animated_sprite.is_playing():
		animated_sprite.play(animation_name)


# Shows introductory dialogue while the machine is locked.
func play_intro_dialogue() -> void:
	if current_state == MachineState.LOCKED and not intro_dialogue.is_empty():
		dialogue_requested.emit(intro_dialogue)


# Handles interactions based on machine state.
func interact() -> void:
	match current_state:

		MachineState.LOCKED:
			if not has_been_inspected:
				has_been_inspected = true

				inspected.emit(self)
				dialogue_requested.emit(problem_dialogue)

			else:
				var lines: Array[String] = locked_dialogue.duplicate()

				lines.append(
					"Sub-challenges cleared: %s"
					% get_sub_challenge_progress_text()
				)

				dialogue_requested.emit(lines)


		MachineState.AVAILABLE:
			start_challenge()


		MachineState.CHALLENGE_ACTIVE:
			# Allows the player to reopen the Main Challenge.
			main_challenge_opened.emit(self)


		MachineState.RESTORED:
			if not restored_dialogue.is_empty():
				dialogue_requested.emit(restored_dialogue)


# Controls valid machine state transitions.
func set_machine_state(new_state: MachineState) -> void:
	var is_valid_transition := false

	match current_state:

		MachineState.LOCKED:
			is_valid_transition = (
				new_state == MachineState.AVAILABLE
			)

		MachineState.AVAILABLE:
			is_valid_transition = (
				new_state == MachineState.CHALLENGE_ACTIVE
			)

		MachineState.CHALLENGE_ACTIVE:
			is_valid_transition = (
				new_state == MachineState.RESTORED
			)

		MachineState.RESTORED:
			is_valid_transition = false


	if not is_valid_transition:
		push_warning(
			"Invalid machine state transition: %s -> %s"
			% [
				MachineState.keys()[current_state],
				MachineState.keys()[new_state]
			]
		)
		return

	current_state = new_state

	state_changed.emit(current_state)

	print(
		"Machine state changed to: ",
		MachineState.keys()[current_state]
	)


# Unlocks the machine after all required Sub-Challenges are completed.
func unlock_machine() -> void:
	if current_state == MachineState.LOCKED:
		set_machine_state(MachineState.AVAILABLE)


# Starts or opens the Main Challenge.
func start_challenge() -> void:
	if current_state != MachineState.AVAILABLE:
		return

	set_machine_state(MachineState.CHALLENGE_ACTIVE)

	main_challenge_opened.emit(self)


# Restores the machine after completing its Main Challenge.
func restore_machine() -> void:
	if current_state != MachineState.CHALLENGE_ACTIVE:
		return

	set_machine_state(MachineState.RESTORED)

	main_challenge_completed.emit(self)


# Returns Sub-Challenge completion progress.
func get_sub_challenge_progress_text() -> String:
	if main_challenge == null:
		return "0/0"

	return main_challenge.get_sub_challenge_progress_text()


# Returns machine information for the tablet.
func get_inspection_info() -> Dictionary:
	var completed := 0
	var required := 0

	if main_challenge != null:
		completed = main_challenge.get_completed_sub_challenge_count()
		required = main_challenge.get_required_sub_challenge_count()

	return {
		"machine_id": machine_id,
		"machine_name": machine_name,
		"state": MachineState.keys()[current_state],
		"sub_challenges_completed": completed,
		"sub_challenges_required": required,
	}
 
