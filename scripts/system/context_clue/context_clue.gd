
class_name ContextClue
extends Node2D


# Context clue lifecycle states.
enum ContextClueState {
	UNDISCOVERED,
	DISCOVERED
}


# Emitted when the clue's discovery state changes.
signal state_changed(new_state: ContextClueState)

# Emitted when this clue is successfully discovered.
signal clue_discovered


# Unique identifier for this context clue.
@export var clue_id: StringName

# Basic clue information.
@export var clue_name: String = ""
@export_multiline var clue_description: String = ""

# Level and physics topic associated with the clue.
@export var level_id: StringName
@export var physics_topic: String = ""


# Current lifecycle state.
var current_state: ContextClueState = ContextClueState.UNDISCOVERED


func _ready() -> void:
	validate_clue_data()


# Checks whether the clue has the required identifying information.
func validate_clue_data() -> bool:
	var is_valid := true

	if clue_id.is_empty():
		push_warning("ContextClue: Clue ID is missing.")
		is_valid = false

	if clue_name.is_empty():
		push_warning("ContextClue [%s]: Clue name is missing." % clue_id)
		is_valid = false

	if level_id.is_empty():
		push_warning("ContextClue [%s]: Level ID is missing." % clue_id)
		is_valid = false

	return is_valid


# Marks this clue as discovered.
func discover() -> bool:
	if current_state == ContextClueState.DISCOVERED:
		return false

	set_clue_state(ContextClueState.DISCOVERED)
	return true


# Updates the clue lifecycle state.
func set_clue_state(new_state: ContextClueState) -> void:
	if current_state == new_state:
		return

	current_state = new_state
	state_changed.emit(current_state)

	if current_state == ContextClueState.DISCOVERED:
		clue_discovered.emit()


# Returns whether this clue has already been discovered.
func is_discovered() -> bool:
	return current_state == ContextClueState.DISCOVERED


# Returns the clue's information as a Dictionary.
func get_clue_info() -> Dictionary:
	return {
		"id": clue_id,
		"name": clue_name,
		"description": clue_description,
		"level_id": level_id,
		"physics_topic": physics_topic,
		"state": current_state
	}
