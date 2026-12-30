extends Control

const DISCOVERY = "res://scenes/ui/discovery.tscn"

var _time := 0.0


func _ready() -> void:
	$Loading.load_failed.connect(_load_failed)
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
	if $Loading.visible:
		return
	$Panel/Error.hide()
	$Landscape.hide()
	$Panel.hide()
	$Loading.load_scene(DISCOVERY)


func _load_failed(_path: String) -> void:
	$Panel/Error.show()
	$Landscape.show()
	$Panel.show()
	$Panel/Choices/NewGame.text = "Retry"
	$Panel/Choices/NewGame.grab_focus()


func _process(delta: float) -> void:
	_time += delta
	$Panel/Logo.position.y = 4 * sin(_time * 1.45)
	$Panel/Logo/Star.scale = Vector2.ONE * (0.4 + 0.14 * sin(_time * 2.3))
	$Fade.modulate.a = 1.0 - smoothstep(0.0, 0.56, _time)
