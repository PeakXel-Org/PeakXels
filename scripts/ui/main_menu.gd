extends Control

const DISCOVERY = "res://scenes/ui/discovery.tscn"
const ALIGN_TIME = 1.35
const FADE_TIME = 0.32

var _time := 0.0
var _loading := false
var _load_time := 0.0
var _progress := 0.0
var _fade_time := 0.0
@onready var dial: Node2D = $Loading/Dial


func _ready() -> void:
	$Fade.show()
	for button in $Panel/Choices.get_children():
		button.mouse_entered.connect(button.grab_focus)
	$Panel/Choices/NewGame.grab_focus()
	for channel in ["Music", "SFX"]:
		var row := $Panel/Settings/Rows.get_node(channel)
		var slider: HSlider = row.get_node("Slider")
		slider.value = BackgroundMusic.get_level(channel)
		row.get_node("Percent").text = "%d%%" % slider.value
		slider.value_changed.connect(_volume_changed.bind(channel, row.get_node("Percent")))
	resized.connect(_layout_menu)
	_layout_menu()


func _layout_menu() -> void:
	var zoom := minf(size.x / 1500.0, size.y / 800.0)
	var view_scale := maxf(size.x / 1800, size.y / 800)
	var crop := Vector2(1800, 800) * view_scale - size
	$Landscape.scale = Vector2.ONE * view_scale
	$Landscape.position = -crop * Vector2(0.79, 0.35)
	dial.scale = Vector2.ONE * zoom
	dial.position = size * 0.5 - Vector2(0, 44) * zoom
	$Panel.scale = Vector2.ONE * zoom
	$Panel.position = size * Vector2(0.285, 0.5) - Vector2(360, 360) * zoom


func _credits() -> void:
	$Panel/Choices.hide()
	$Panel/Team.show()
	$Panel/Team/Back.grab_focus()


func _settings() -> void:
	$Panel/Choices.hide()
	$Panel/Settings.show()
	$Panel/Settings/Rows/Music/Slider.grab_focus()


func _back() -> void:
	var from_settings: bool = $Panel/Settings.visible
	$Preview.stop()
	$Panel/Settings.hide()
	$Panel/Team.hide()
	$Panel/Choices.show()
	if from_settings:
		$Panel/Choices/Settings.grab_focus()
	else:
		$Panel/Choices/Credits.grab_focus()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") and ($Panel/Team.visible or $Panel/Settings.visible):
		_back()
		get_viewport().set_input_as_handled()


func _volume_changed(value: float, channel: String, label: Label) -> void:
	label.text = "%d%%" % value
	BackgroundMusic.set_level(channel, int(value))
	if channel == "SFX" and value > 0 and not $Preview.playing:
		# Play just the last bell so the new level is audible while adjusting it.
		$Preview.play(8.1)


func _quit() -> void:
	get_tree().quit()


func _start() -> void:
	if _loading:
		return
	$Panel/Error.hide()
	$Loading.show()
	$Landscape.hide()
	_load_time = 0.0
	_progress = 0.0
	_fade_time = 0.0
	_loading = true
	$Panel.hide()
	if ResourceLoader.load_threaded_request(DISCOVERY, "PackedScene") != OK:
		_load_failed()


func _load_failed() -> void:
	_loading = false
	$Panel/Error.show()
	$Loading.hide()
	$Landscape.show()
	$Panel.show()
	$Panel/Choices/NewGame.text = "Retry"
	$Panel/Choices/NewGame.grab_focus()
	push_error("Could not load " + DISCOVERY)


func _process(delta: float) -> void:
	_time += delta
	if not _loading:
		$Panel/Logo.position.y = 4 * sin(_time * 1.45)
		$Panel/Logo/Star.scale = Vector2.ONE * (0.4 + 0.14 * sin(_time * 2.3))
		$Fade.modulate.a = 1.0 - smoothstep(0.0, 0.56, _time)
		return
	_load_time += delta
	_poll_discovery_scene(delta)
	_update_loading_art()


func _poll_discovery_scene(delta: float) -> void:
	var report := []
	var status := ResourceLoader.load_threaded_get_status(DISCOVERY, report)
	# Ease the display toward measured progress, even when the scene is cached.
	var target := 1.0
	if status != ResourceLoader.THREAD_LOAD_LOADED:
		target = 0.0 if report.is_empty() else minf(report[0], 0.95)
	_progress = move_toward(_progress, maxf(_progress, target), delta / ALIGN_TIME)
	match status:
		ResourceLoader.THREAD_LOAD_LOADED:
			if _progress < 1.0:
				return
			_fade_time += delta
			if _fade_time < FADE_TIME:
				return
			var scene := ResourceLoader.load_threaded_get(DISCOVERY) as PackedScene
			if scene == null or get_tree().change_scene_to_packed(scene) != OK:
				_load_failed()
		ResourceLoader.THREAD_LOAD_FAILED, ResourceLoader.THREAD_LOAD_INVALID_RESOURCE:
			_load_failed()


func _update_loading_art() -> void:
	$Loading.set_drift(0.5 - 0.5 * cos(_load_time * 0.3))
	dial.get_node("Progress").value = _progress
	dial.get_node("Compass").rotation = lerpf(-PI / 2, 0.0, smoothstep(0, 1, _progress))
	dial.get_node("CenterStar").scale = Vector2.ONE * (0.5 + 0.2 * sin(_load_time * 7))
	for star: Sprite2D in dial.get_node("Stars").get_children():
		var index := star.get_index()
		var lit := smoothstep(index, index + 0.65, _progress * 6)
		star.modulate.a = 0.22 + 0.78 * lit
		star.scale = Vector2.ONE * (0.23 + 0.43 * lit)
	$Fade.modulate.a = maxf(1 - smoothstep(0, 0.22, _load_time), smoothstep(0, FADE_TIME, _fade_time))
