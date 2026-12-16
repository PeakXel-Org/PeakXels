extends "res://scripts/ui/observatory_sky.gd"

const DISCOVERY = "res://scenes/ui/discovery.tscn"
const MIN_LOAD_TIME = 1.35

var _time := 0.0
var _loading := false
var _load_time := 0.0
var _failed := false


func _ready() -> void:
	super()
	for button in $Panel/Choices.get_children():
		button.mouse_entered.connect(button.grab_focus)
	$Panel/Choices/NewGame.grab_focus()
	_update_music_label()
	resized.connect(_layout_menu)
	_layout_menu()


func _layout_menu() -> void:
	var zoom := minf(size.x / 1480.0, size.y / 800.0)
	$Panel.scale = Vector2.ONE * zoom
	$Panel.position = size * 0.5 - Vector2(668, 320) * zoom


func _credits(show_team: bool) -> void:
	$Panel/Team.visible = show_team
	$Panel/Choices.visible = not show_team
	if show_team:
		$Panel/Team/Back.grab_focus()
	else:
		$Panel/Choices/Credits.grab_focus()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") and $Panel/Team.visible:
		_credits(false)
		get_viewport().set_input_as_handled()


func _toggle_music() -> void:
	var music := get_node("/root/BackgroundMusic") as AudioStreamPlayer
	music.stream_paused = not music.stream_paused
	_update_music_label()


func _update_music_label() -> void:
	$Panel/Choices/Music.text = "Music Off" if get_node("/root/BackgroundMusic").stream_paused else "Music On"


func _quit() -> void:
	get_tree().quit()


func _start() -> void:
	if _loading:
		return
	_failed = false
	_load_time = 0.0
	_loading = true
	$Panel.hide()
	if ResourceLoader.load_threaded_request(DISCOVERY, "PackedScene") != OK:
		_load_failed()


func _load_failed() -> void:
	_loading = false
	_failed = true
	$Panel.show()
	$Panel/Choices/NewGame.text = "Retry"
	$Panel/Choices/NewGame.grab_focus()
	push_error("Could not load " + DISCOVERY)


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()
	if not _loading:
		$Panel.modulate.a = smoothstep(0.0, 0.56, _time)
		return
	_load_time += delta
	if _load_time < MIN_LOAD_TIME:
		return
	match ResourceLoader.load_threaded_get_status(DISCOVERY):
		ResourceLoader.THREAD_LOAD_LOADED:
			var scene := ResourceLoader.load_threaded_get(DISCOVERY) as PackedScene
			if scene == null or get_tree().change_scene_to_packed(scene) != OK:
				_load_failed()
		ResourceLoader.THREAD_LOAD_FAILED, ResourceLoader.THREAD_LOAD_INVALID_RESOURCE:
			_load_failed()


func _draw() -> void:
	_draw_sky(_time, 0.5 - 0.5 * cos(_time * 0.12))
	var zoom: float = $Panel.scale.x
	var center := size * 0.5
	var view_width := size.x / zoom
	var shift := maxf(0, (1800 - view_width) * 0.36)
	var world := Transform2D(0, Vector2.ONE * zoom, 0, center - Vector2(900 + shift, 400) * zoom)
	draw_set_transform_matrix(world)
	_draw_clock()
	_draw_skyline(view_width, Color("#b6b7db"))
	_spark(LENS, 12 + 4 * sin(_time * 1.7), ICE)
	for point in [Vector2(1305, 560), Vector2(1522, 560), Vector2(1180, 600)]:
		_light(point, Vector2(140, 180), Color(BRASS, 0.38 + 0.07 * sin(_time * 3)))
	draw_set_transform(Vector2.ZERO)
	if _loading:
		_draw_loading(center, zoom)
		return
	draw_set_transform($Panel.position, 0, $Panel.scale)
	_light(Vector2(360, 330), Vector2(1180, 1120), Color(DARK, 0.9))
	var bob := 5 * sin(_time * 1.6)
	draw_texture(TITLE, Vector2(6, bob))
	_spark(Vector2(360, 148 + bob), 12 + 3 * sin(_time * 3), ICE)
	if _failed:
		draw_string(ThemeDB.fallback_font, Vector2(0, 658), "Could not start the game.", HORIZONTAL_ALIGNMENT_CENTER, 720, 27, BRASS)
	draw_set_transform(Vector2.ZERO)
	draw_rect(Rect2(Vector2.ZERO, size), Color(DARK, 1.0 - smoothstep(0, 0.56, _time)))


func _draw_clock() -> void:
	var hub := Vector2(1410, 402)
	_light(hub, Vector2(1100, 900), Color(0.24, 0.55, 0.89, 0.7))
	for radius in [282, 303, 312]:
		draw_arc(hub, radius, 0, TAU, 160, Color(BRASS, 0.4), 1.6, true)
	for index in range(96):
		var axis := Vector2.from_angle(index * TAU / 96 + _time * 0.027)
		var length := 22 if index % 4 == 0 else 8
		draw_line(hub + axis * (303 - length), hub + axis * 303, Color(BRASS, 0.7), 2)
		if index % 16 == 0:
			_spark(hub + axis * 312, 14, BRASS)


func _draw_loading(center: Vector2, zoom: float) -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(DARK, 0.94))
	draw_set_transform(center, _load_time * 1.8, Vector2.ONE * zoom)
	draw_texture_rect(GEAR, Rect2(-60, -60, 120, 120), false)
	draw_set_transform(center, 0, Vector2.ONE * zoom)
	for index in range(6):
		var phase := index * TAU / 6
		var pulse := 0.5 + 0.5 * cos(_load_time * TAU - phase)
		_spark(Vector2.from_angle(phase) * 95, 9 + 9 * pulse, Color(ICE, 0.3 + 0.7 * pulse))
	draw_string(get_theme_default_font(), Vector2(-300, 173), "Loading…", HORIZONTAL_ALIGNMENT_CENTER, 600, 34, BRASS)
