extends TextureButton

const Entrance = preload("pause/animations/entrance.gd")
const Stars = preload("pause/effects/stars.gd")
const Gears = preload("pause/effects/gears.gd")
const Layout = preload("pause/controls/layout.gd")
const Highlight = preload("pause/effects/highlight.gd")

@onready var controls: CanvasLayer = $"../TouchControls"
@onready var overlay: ColorRect = $"../SettingsPanel"
@onready var panel: Control = overlay.get_node("PanelContainer")
@onready var actions: Control = panel.get_node("Actions")
@onready var confirm = panel.get_node("Confirm")
@onready var music: AudioStreamPlayer = get_node("/root/BackgroundMusic")
@onready var chime: AudioStreamPlayer = overlay.get_node("Chime")

@onready var preview = panel.get_node("IdlePreview")

var motion: Tween
var starlight: Tween
var gear_motion: Tween
var previous_speed: float
var music_was_paused: bool
var controls_were_visible: bool


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	overlay.resized.connect(Layout.center.bind(overlay, panel))
	Layout.center(overlay, panel)
	actions.get_node("Resume").pressed.connect(_resume)
	preview.sprite_frames = $"../../AnimatedSprite2D".sprite_frames
	confirm.accepted.connect(_accept)
	for group in [actions, confirm]:
		for button in group.get_children():
			if button is Button and not button.disabled:
				button.button_down.connect(Highlight.play.bind(button, chime))



func _on_pause_pressed() -> void:
	if get_tree().paused:
		return
	previous_speed = Engine.time_scale
	music_was_paused = music.stream_paused
	controls_were_visible = controls.visible
	music.stream_paused = true
	get_tree().paused = true
	Engine.time_scale = 0.0
	hide()
	controls.hide()
	overlay.show()
	Layout.center(overlay, panel)
	preview.play_idle()
	motion = Entrance.play(panel, overlay)
	gear_motion = Gears.play(panel)
	starlight = Stars.play(panel)


func _resume() -> void:
	preview.stop_preview()
	motion.kill()
	starlight.kill()
	gear_motion.kill()
	overlay.hide()
	controls.visible = controls_were_visible
	show()
	Engine.time_scale = previous_speed
	get_tree().paused = false
	music.stream_paused = music_was_paused


func _accept() -> void:
	confirm.cancel()
	_resume()
	get_tree().quit()


func _input(event: InputEvent) -> void:
	if overlay.visible and not get_viewport().gui_get_focus_owner():
		for action in [&"ui_up", &"ui_down", &"ui_left", &"ui_right", &"ui_focus_next", &"ui_focus_prev", &"ui_accept"]:
			if event.is_action_pressed(action):
				var first = confirm.get_node("Cancel") if confirm.visible else actions.get_node("Resume")
				first.grab_focus()
				get_viewport().set_input_as_handled()
				return
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		if not overlay.visible:
			_on_pause_pressed()
		elif confirm.visible:
			confirm.cancel()
		else:
			_resume()
