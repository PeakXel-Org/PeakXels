extends AudioStreamPlayer

const SETTINGS_PATH = "user://audio.cfg"
const DEFAULTS = {"Music": 60, "SFX": 45}

var _config := ConfigFile.new()


func _ready() -> void:
	var error := _config.load(SETTINGS_PATH)
	if error != OK and error != ERR_FILE_NOT_FOUND:
		push_warning("Could not read audio settings: " + error_string(error))
	for channel in DEFAULTS:
		_apply(channel, get_level(channel))


func get_level(channel: String) -> int:
	var value: Variant = _config.get_value("audio", channel, DEFAULTS[channel])
	if value is int or value is float:
		return clampi(roundi(value), 0, 100)
	return DEFAULTS[channel]


func set_level(channel: String, percent: int) -> void:
	percent = clampi(percent, 0, 100)
	_config.set_value("audio", channel, percent)
	_apply(channel, percent)
	$SaveDelay.start()


func _apply(channel: String, percent: int) -> void:
	var index := AudioServer.get_bus_index(channel)
	if index < 0:
		push_error("Missing audio bus: " + channel)
		return
	AudioServer.set_bus_mute(index, percent == 0)
	if percent > 0:
		AudioServer.set_bus_volume_db(index, linear_to_db(percent / 100.0))


func _save() -> void:
	var error := _config.save(SETTINGS_PATH)
	if error != OK:
		push_warning("Could not save audio settings: " + error_string(error))


func _exit_tree() -> void:
	if not $SaveDelay.is_stopped():
		_save()
