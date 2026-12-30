extends Control

@export_file("*.tscn") var next_scene: String
@export_range(0.1, 0.8, 0.01) var dissolve_seconds := 0.48

var completed := false
var _finishing := false
var _index := 0
var _timeline: AnimationPlayer
var _current: Node2D
var _previous: Node2D


func _ready() -> void:
	if not has_node("Shots"):
		set_process(false)
		return
	$Skip.z_index = 10
	$Skip.modulate.a = 0.0
	resized.connect(_fit_stage)
	_fit_stage()
	for shot in $Shots.get_children():
		shot.hide()
	_play_next()


func _fit_stage() -> void:
	# Keep every shot in the same 1800 x 800 composition on different screens.
	var factor := minf(size.x / 1800.0, size.y / 800.0)
	$Shots.scale = Vector2.ONE * factor
	$Shots.position = (size - Vector2(1800, 800) * factor) * 0.5


func _play_next() -> void:
	_previous = _current
	_current = $Shots.get_child(_index)
	_index += 1
	_current.modulate.a = 0.0 if _previous else 1.0
	_current.show()
	_timeline = _current.get_node("AnimationPlayer")
	_timeline.play(&"shot")
	_timeline.advance(0)
	_current.get_node("Fade").visible = _index == 1
	_on_shot_started(_current)


func _on_shot_started(_shot: Node2D) -> void:
	pass


func _fade_captions(shot: Node2D, opacity: float) -> void:
	# Keep each label's animated modulate track independent of the dissolve.
	for child in shot.get_children():
		if child is Label:
			child.self_modulate.a = opacity


func _process(_delta: float) -> void:
	if _finishing or not _timeline:
		return
	var time := _timeline.current_animation_position
	var remaining := _timeline.current_animation_length - time
	var last := _index == $Shots.get_child_count()
	# Keep the individual fades for F6 previews, but only fade to black
	# at the outer ends of a sequence. Both shots move during a dissolve.
	_current.get_node("Fade").visible = (_index == 1 and time < 1.0) or (last and remaining < 1.0)
	if _previous:
		var midpoint := dissolve_seconds * 0.5
		_fade_captions(_previous, 1.0 - smoothstep(0.0, midpoint, time))
		_fade_captions(_current, smoothstep(midpoint, dissolve_seconds, time))
		_current.modulate.a = smoothstep(0.0, dissolve_seconds, time)
		if time >= dissolve_seconds:
			_previous.hide()
			_previous = null
	var fade_in := smoothstep(0, 0.5, time) if _index == 1 else 1.0
	var fade_out := smoothstep(0, 0.5, remaining) if last else 1.0
	$Skip.modulate.a = 0.7 * fade_in * fade_out
	if last and not _timeline.is_playing():
		completed = true
		_finish()
	elif not last and remaining <= dissolve_seconds:
		_play_next()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") or event.is_action_pressed("ui_accept"):
		get_viewport().set_input_as_handled()
		_finish()


func _finish() -> void:
	if _finishing:
		return
	_finishing = true
	var result := _change_scene()
	if result != OK:
		push_error("Could not leave the cutscene: " + error_string(result))
		set_process(false)
		_finishing = false
		$Skip.modulate.a = 1.0


func _change_scene() -> Error:
	return get_tree().change_scene_to_file(next_scene)
