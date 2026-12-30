
class_name SubChallenge
extends Node2D


# Sub-Challenge lifecycle
enum SubChallengeState {
	NOT_STARTED,
	IN_PROGRESS,
	COMPLETED
}


# Signals
signal state_changed(new_state: SubChallengeState)
signal challenge_started
signal challenge_completed


# Sub-Challenge identification
@export var sub_challenge_id: StringName = &""
@export var sub_challenge_name: String = "Unknown Sub-Challenge"


# Current Sub-Challenge state
var current_state: SubChallengeState = SubChallengeState.NOT_STARTED


# Reference to the parent Main Challenge
var main_challenge: MainChallenge


# Initializes the parent Main Challenge reference.
func _ready() -> void:
	main_challenge = get_parent() as MainChallenge

	if main_challenge == null:
		push_error(
			"SubChallenge must be a child of a MainChallenge node."
		)
		return

	if sub_challenge_id == &"":
		push_warning(
			"SubChallenge '%s' has no assigned ID."
			% name
		)


# Starts the Sub-Challenge.
func start_challenge() -> void:
	if main_challenge == null:
		return

	if current_state != SubChallengeState.NOT_STARTED:
		return

	set_challenge_state(SubChallengeState.IN_PROGRESS)


# Completes the Sub-Challenge.
func complete_challenge() -> void:
	if main_challenge == null:
		return

	if current_state != SubChallengeState.IN_PROGRESS:
		return

	set_challenge_state(SubChallengeState.COMPLETED)


# Updates the Sub-Challenge state and emits corresponding signals.
func set_challenge_state(new_state: SubChallengeState) -> void:
	if current_state == new_state:
		return

	var is_valid_transition := (
		(current_state == SubChallengeState.NOT_STARTED
		and new_state == SubChallengeState.IN_PROGRESS)
		or
		(current_state == SubChallengeState.IN_PROGRESS
		and new_state == SubChallengeState.COMPLETED)
	)

	if not is_valid_transition:
		push_warning(
			"Invalid Sub-Challenge state transition: %s -> %s"
			% [
				SubChallengeState.keys()[current_state],
				SubChallengeState.keys()[new_state]
			]
		)
		return

	current_state = new_state

	state_changed.emit(current_state)

	match current_state:

		SubChallengeState.IN_PROGRESS:
			challenge_started.emit()

		SubChallengeState.COMPLETED:
			challenge_completed.emit()
