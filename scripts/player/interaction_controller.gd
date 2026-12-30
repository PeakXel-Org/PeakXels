extends Node

signal availability_changed(available: bool)

var targets: Array[Area2D] = []
var interacting := false
var held_target: Area2D


func add_target(area: Area2D) -> void:
	if area in targets:
		return
	targets.append(area)
	area.tree_exiting.connect(remove_target.bind(area), CONNECT_ONE_SHOT)
	if targets.size() == 1 and not interacting:
		availability_changed.emit(true)


func remove_target(area: Area2D) -> void:
	if not targets.has(area):
		return
	targets.erase(area)
	var cleanup := remove_target.bind(area)
	if area.tree_exiting.is_connected(cleanup):
		area.tree_exiting.disconnect(cleanup)
	if held_target == area:
		held_target = null
	if targets.is_empty():
		availability_changed.emit(false)


func nearest_target() -> Area2D:
	var nearest: Area2D
	var shortest := INF
	var actor: Node2D = get_parent()
	for area in targets:
		if area.is_queued_for_deletion():
			continue
		var distance := actor.global_position.distance_squared_to(area.global_position)
		if distance < shortest:
			shortest = distance
			nearest = area
	return nearest


func begin_touch() -> void:
	held_target = nearest_target()


func finish_touch() -> void:
	var target := held_target
	held_target = null
	if is_instance_valid(target) and target == nearest_target():
		interact_with(target)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interact"):
		var target := nearest_target()
		if target:
			get_viewport().set_input_as_handled()
			interact_with(target)


func interact_with(target: Area2D) -> void:
	if interacting or not can_process() or target not in targets:
		return
	interacting = true
	held_target = null
	availability_changed.emit(false)
	# Only devices need the tablet animation. Ladders handle their own travel.
	if target.has_method("get_facing_position"):
		await get_parent().place_tablet(target.get_facing_position())
	if is_instance_valid(target) and target in targets and not target.is_queued_for_deletion():
		target.emit_signal("interacted")
	interacting = false
	if is_inside_tree():
		availability_changed.emit(not targets.is_empty())
