
class_name ContextClueManager
extends Node


# Stores discovered context clues using their unique IDs as keys.
var discovered_clues: Dictionary = {}


# Emitted when a context clue is successfully registered.
signal clue_registered(clue_id: StringName)

# Emitted when the total number of discovered clues changes.
signal discovered_clues_changed(total: int)


func _ready() -> void:
	print("ContextClueManager initialized.")


# Registers a context clue after it has been discovered.
func register_clue(clue: ContextClue) -> bool:
	if not is_instance_valid(clue):
		push_warning("ContextClueManager: Cannot register an invalid clue.")
		return false

	if not clue.is_discovered():
		push_warning(
			"ContextClueManager: Clue '%s' has not been discovered."
			% clue.clue_id
		)
		return false

	if not clue.validate_clue_data():
		push_warning(
			"ContextClueManager: Clue data is invalid and cannot be registered."
		)
		return false

	if discovered_clues.has(clue.clue_id):
		push_warning(
			"ContextClueManager: Clue '%s' is already registered."
			% clue.clue_id
		)
		return false

	discovered_clues[clue.clue_id] = clue

	clue_registered.emit(clue.clue_id)
	discovered_clues_changed.emit(discovered_clues.size())

	print("Context clue registered: ", clue.clue_id)

	return true


# Checks whether a clue has already been registered.
func has_discovered_clue(clue_id: StringName) -> bool:
	return discovered_clues.has(clue_id)


# Retrieves a discovered clue using its unique ID.
func get_discovered_clue(clue_id: StringName) -> ContextClue:
	if not discovered_clues.has(clue_id):
		return null

	return discovered_clues[clue_id]


# Retrieves the information of a discovered clue.
func get_discovered_clue_info(clue_id: StringName) -> Dictionary:
	var clue := get_discovered_clue(clue_id)

	if clue == null:
		return {}

	return clue.get_clue_info()


# Retrieves all discovered clues.
func get_all_discovered_clues() -> Array[ContextClue]:
	var clues: Array[ContextClue] = []

	for clue in discovered_clues.values():
		if is_instance_valid(clue):
			clues.append(clue)

	return clues


# Retrieves all discovered clue information as Dictionaries.
func get_all_discovered_clue_info() -> Array[Dictionary]:
	var clue_information: Array[Dictionary] = []

	for clue in discovered_clues.values():
		if is_instance_valid(clue):
			clue_information.append(clue.get_clue_info())

	return clue_information


# Returns the total number of registered clues.
func get_discovered_clue_count() -> int:
	return discovered_clues.size()


# Clears all registered clues.
func clear_discovered_clues() -> void:
	if discovered_clues.is_empty():
		return

	discovered_clues.clear()
	discovered_clues_changed.emit(0)
