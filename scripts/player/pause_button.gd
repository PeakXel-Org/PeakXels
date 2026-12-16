extends TextureButton

@onready var touch_controls = $"../TouchControls"
@onready var settings_panel = $"../SettingsPanel"
@onready var settings_animation = $"../SettingsPanel/PanelContainer/SettingsPanelAnimation"

func _ready() -> void:
	settings_panel.hide()
	settings_panel.process_mode = Node.PROCESS_MODE_WHEN_PAUSED
	settings_animation.process_mode = Node.PROCESS_MODE_WHEN_PAUSED
	
func _on_pause_pressed() -> void:
	hide()
	touch_controls.hide()
	settings_panel.show()

	get_tree().paused = true
	
	settings_animation.stop()
	settings_animation.play("SettingsPanelAnimation")

func _on_resume_button_pressed() -> void:
	show()
	touch_controls.show()
	settings_panel.hide()
	get_tree().paused = false
