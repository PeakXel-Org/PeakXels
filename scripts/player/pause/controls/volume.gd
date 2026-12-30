extends Control

@onready var music: AudioStreamPlayer = get_node("/root/BackgroundMusic")
@onready var chime: AudioStreamPlayer = $"../../Chime"
@onready var sfx_bus := AudioServer.get_bus_index(&"SFX")


func _ready() -> void:
	for channel in ["Music", "SFX"]:
		var slider: HSlider = get_node(channel)
		slider.value_changed.connect(_volume.bind(channel))
		slider.drag_ended.connect(func(changed: bool):
			if changed:
				chime.play())
	get_node("Music").value = round(db_to_linear(music.volume_db + 8.0) * 100)
	$SFX.value = 0 if AudioServer.is_bus_mute(sfx_bus) else round(AudioServer.get_bus_volume_linear(sfx_bus) * 100)


func _volume(value: float, channel: String) -> void:
	get_node(channel + "Value").text = "%d%%" % value
	if channel == "Music":
		music.volume_db = -8.0 + linear_to_db(value / 100.0) if value > 0 else -80.0
	else:
		if value > 0:
			AudioServer.set_bus_volume_linear(sfx_bus, value / 100.0)
		AudioServer.set_bus_mute(sfx_bus, value == 0)
