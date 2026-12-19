
class_name MainChallenge
extends Node

# This is the cycle of main challenge
enum ChallengeState {
	NOT_STARTED,
	IN_PROGRESS,
	COMPLETED
}

signal state_changed(new_state: ChallengeState)
signal challenge_started
signal challenge_completed
signal challenge_open_requested
signal sub_challenge_completed(sub_challenge_id: StringName)
signal sub_challenge_progress_changed(completed: int, required: int)

# This is the main challenge identification
@export var challenge_id: StringName = &""
@export var challenge_name: String = "Unknown Challenge"

# This is for the machine associated with this main challenge
var machine: MachineBase

# This is for the required challenges before the main challenge will be available
@export var required_sub_challenges: Array[StringName] = []

# This is initializing the current or starting state first
var current_state: ChallengeState = ChallengeState.NOT_STARTED
# This is for initializing the completed sub-challenges into an empty array first
var completed_sub_challenges: Array[StringName] = []


func _ready() -> void:
	machine = get_parent() as MachineBase

	if machine == null:
		push_error("%s must be a child of MachineBase." % challenge_id)
		return

	machine.main_challenge_opened.connect(_on_machine_main_challenge_opened)

	# Unlock immediately if no sub-challenges are required.
	if are_sub_challenges_complete():
		machine.unlock_machine()


# This is for starting the main challenge
func start_challenge() -> void:
	if current_state != ChallengeState.NOT_STARTED:
		return

	if machine == null:
		push_warning("%s has no associated machine." % challenge_id)
		return

	if machine.current_state != MachineBase.MachineState.CHALLENGE_ACTIVE:
		push_warning("The machine is not ready to start the Main Challenge.")
		return

	set_challenge_state(ChallengeState.IN_PROGRESS)
	challenge_started.emit()


# This is to record the completed sub-challenges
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


# This is to check if all the sub-challenges are completed
func are_sub_challenges_complete() -> bool:
	for sub_challenge_id in required_sub_challenges:
		if not completed_sub_challenges.has(sub_challenge_id):
			return false

	return true


# Handle the machine's Main Challenge opening signal.
func _on_machine_main_challenge_opened(_machine: MachineBase) -> void:
	if current_state == ChallengeState.NOT_STARTED:
		start_challenge()

	if current_state == ChallengeState.IN_PROGRESS:
		challenge_open_requested.emit()


# This is how to complete the main challenge
func complete_challenge() -> void:
	if current_state != ChallengeState.IN_PROGRESS:
		return

	if machine == null:
		push_warning("%s has no associated machine." % challenge_id)
		return

	set_challenge_state(ChallengeState.COMPLETED)
	machine.restore_machine()
	challenge_completed.emit()


# This is for updating the main challenge state
func set_challenge_state(new_state: ChallengeState) -> void:
	if current_state == new_state:
		return

	current_state = new_state
	state_changed.emit(current_state)


# This is to get the main challenge progress
func get_sub_challenge_progress_text() -> String:
	return "%d/%d" % [
		completed_sub_challenges.size(),
		required_sub_challenges.size()
	]


func get_completed_sub_challenge_count() -> int:
	return completed_sub_challenges.size()


func get_required_sub_challenge_count() -> int:
	return required_sub_challenges.size()
