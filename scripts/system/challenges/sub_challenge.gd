
class_name SubChallenge
extends Node

enum SubChallengeState {
	NOT_STARTED,
	IN_PROGRESS,
	COMPLETED
}

signal state_changed(new_state: SubChallengeState)
signal challenge_started
signal challenge_completed

@export var sub_challenge_id: StringName = &""
@export var sub_challenge_name: String = "Unknown Sub-Challenge"

var current_state: SubChallengeState = SubChallengeState.NOT_STARTED
var main_challenge: MainChallenge


func _ready() -> void:
	main_challenge = get_parent() as MainChallenge

	if main_challenge == null:
		push_error(
			"SubChallenge must be a child of a MainChallenge node."
		)


func start_challenge() -> void:
	if current_state != SubChallengeState.NOT_STARTED:
		return

	set_challenge_state(SubChallengeState.IN_PROGRESS)


func complete_challenge() -> void:
	if current_state == SubChallengeState.COMPLETED:
		return

	set_challenge_state(SubChallengeState.COMPLETED)


func set_challenge_state(new_state: SubChallengeState) -> void:
	if current_state == new_state:
		return

	current_state = new_state
	state_changed.emit(current_state)

	match current_state:
		SubChallengeState.IN_PROGRESS:
			challenge_started.emit()

		SubChallengeState.COMPLETED:
			challenge_completed.emit()
