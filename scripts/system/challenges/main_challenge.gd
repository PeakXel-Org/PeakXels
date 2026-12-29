
class_name MainChallenge
extends Node


# Main Challenge lifecycle
enum ChallengeState {
	NOT_STARTED,
	IN_PROGRESS,
	COMPLETED
}


# Signals
signal state_changed(new_state: ChallengeState)
signal challenge_started
signal challenge_completed
signal challenge_open_requested
signal sub_challenge_completed(sub_challenge_id: StringName)
signal sub_challenge_progress_changed(completed: int, required: int)


# Main Challenge identification
@export var challenge_id: StringName = &""
@export var challenge_name: String = "Unknown Challenge"


# Associated machine
var machine: MachineBase


# Required Sub-Challenges
@export var required_sub_challenges: Array[StringName] = []


# Current Main Challenge state
var current_state: ChallengeState = ChallengeState.NOT_STARTED


# Completed Sub-Challenges
var completed_sub_challenges: Array[StringName] = []


# Initializes the Main Challenge and connects its Sub-Challenges.
func _ready() -> void:
	machine = get_parent() as MachineBase

	if machine == null:
		push_error("%s must be a child of MachineBase." % challenge_id)
		return

	# Connect to machine opening signal.
	machine.main_challenge_opened.connect(
		_on_machine_main_challenge_opened
	)

	# Validate Sub-Challenge configuration.
	if not validate_required_sub_challenges():
		return

	# Connect required Sub-Challenge completion signals.
	for child in get_children():
		var sub_challenge := child as SubChallenge

		if sub_challenge == null:
			continue

		if required_sub_challenges.has(sub_challenge.sub_challenge_id):
			sub_challenge.challenge_completed.connect(
				_on_sub_challenge_completed.bind(
					sub_challenge.sub_challenge_id
				)
			)

	# Unlock immediately if no Sub-Challenges are required.
	if are_sub_challenges_complete():
		machine.unlock_machine()


# Validates required Sub-Challenge IDs and child nodes.
func validate_required_sub_challenges() -> bool:
	var is_valid := true

	# Check for duplicate required IDs.
	for i in range(required_sub_challenges.size()):
		var sub_challenge_id := required_sub_challenges[i]

		if sub_challenge_id == &"":
			push_error(
				"%s contains an empty required Sub-Challenge ID."
				% challenge_id
			)
			is_valid = false
			continue

		if required_sub_challenges.count(sub_challenge_id) > 1:
			push_error(
				"%s contains duplicate required Sub-Challenge ID: %s"
				% [challenge_id, sub_challenge_id]
			)
			is_valid = false

	# Check whether every required Sub-Challenge exists.
	for sub_challenge_id in required_sub_challenges:
		var found := false

		for child in get_children():
			var sub_challenge := child as SubChallenge

			if sub_challenge == null:
				continue

			if sub_challenge.sub_challenge_id == sub_challenge_id:
				found = true
				break

		if not found:
			push_error(
				"Required Sub-Challenge '%s' was not found in %s."
				% [sub_challenge_id, challenge_id]
			)
			is_valid = false

	# Check for duplicate child IDs among required Sub-Challenges.
	for child in get_children():
		var sub_challenge := child as SubChallenge

		if sub_challenge == null:
			continue

		if not required_sub_challenges.has(sub_challenge.sub_challenge_id):
			continue

		var matching_children := 0

		for other_child in get_children():
			var other_sub_challenge := other_child as SubChallenge

			if other_sub_challenge == null:
				continue

			if other_sub_challenge.sub_challenge_id == sub_challenge.sub_challenge_id:
				matching_children += 1

		if matching_children > 1:
			push_error(
				"Duplicate Sub-Challenge ID '%s' found in %s."
				% [sub_challenge.sub_challenge_id, challenge_id]
			)
			is_valid = false

	return is_valid


# Starts the Main Challenge.
func start_challenge() -> void:
	if current_state != ChallengeState.NOT_STARTED:
		return

	if machine == null:
		push_warning("%s has no associated machine." % challenge_id)
		return

	if not are_sub_challenges_complete():
		push_warning("Required Sub-Challenges are not yet completed.")
		return

	if machine.current_state != MachineBase.MachineState.CHALLENGE_ACTIVE:
		push_warning("The machine is not ready to start the Main Challenge.")
		return

	set_challenge_state(ChallengeState.IN_PROGRESS)

	challenge_started.emit()


# Receives completed Sub-Challenge signals.
func _on_sub_challenge_completed(sub_challenge_id: StringName) -> void:
	complete_sub_challenge(sub_challenge_id)


# Records completed Sub-Challenges.
func complete_sub_challenge(sub_challenge_id: StringName) -> void:
	if current_state != ChallengeState.NOT_STARTED:
		return

	if not required_sub_challenges.has(sub_challenge_id):
		push_warning("Unknown Sub-Challenge: %s" % sub_challenge_id)
		return

	if completed_sub_challenges.has(sub_challenge_id):
		return

	completed_sub_challenges.append(sub_challenge_id)

	sub_challenge_completed.emit(sub_challenge_id)

	sub_challenge_progress_changed.emit(
		completed_sub_challenges.size(),
		required_sub_challenges.size()
	)

	if are_sub_challenges_complete():
		if machine != null:
			machine.unlock_machine()


# Checks whether all required Sub-Challenges are completed.
func are_sub_challenges_complete() -> bool:
	for sub_challenge_id in required_sub_challenges:
		if not completed_sub_challenges.has(sub_challenge_id):
			return false

	return true


# Handles the machine's Main Challenge opening signal.
func _on_machine_main_challenge_opened(_machine: MachineBase) -> void:
	if current_state == ChallengeState.NOT_STARTED:
		start_challenge()

	if current_state == ChallengeState.IN_PROGRESS:
		challenge_open_requested.emit()


# Completes the Main Challenge.
func complete_challenge() -> void:
	if current_state != ChallengeState.IN_PROGRESS:
		return

	if machine == null:
		push_warning("%s has no associated machine." % challenge_id)
		return

	set_challenge_state(ChallengeState.COMPLETED)

	machine.restore_machine()

	challenge_completed.emit()


# Updates Main Challenge state.
func set_challenge_state(new_state: ChallengeState) -> void:
	if current_state == new_state:
		return

	var is_valid_transition := (
		(current_state == ChallengeState.NOT_STARTED
		and new_state == ChallengeState.IN_PROGRESS)
		or
		(current_state == ChallengeState.IN_PROGRESS
		and new_state == ChallengeState.COMPLETED)
	)

	if not is_valid_transition:
		push_warning(
			"Invalid Main Challenge state transition: %s -> %s"
			% [
				ChallengeState.keys()[current_state],
				ChallengeState.keys()[new_state]
			]
		)
		return

	current_state = new_state

	state_changed.emit(current_state)


# Returns Sub-Challenge progress as text.
func get_sub_challenge_progress_text() -> String:
	return "%d/%d" % [
		completed_sub_challenges.size(),
		required_sub_challenges.size()
	]


func get_completed_sub_challenge_count() -> int:
	return completed_sub_challenges.size()


func get_required_sub_challenge_count() -> int:
	return required_sub_challenges.size()
