extends CanvasLayer

signal load_failed(path: String)

const ALIGN_TIME := 1.35
const FADE_TIME := 0.32

var _path := ""
var _load_time := 0.0
var _progress := 0.0
var _fade_time := 0.0
@onready var dial: Node2D = $Dial


func _ready() -> void:
	get_viewport().size_changed.connect(_layout)
	_layout()
	# Preview the compass animation when this scene is run on its own.
	if get_tree().current_scene != self:
		hide()
		set_process(false)


func _layout() -> void:
	var size := get_viewport().get_visible_rect().size
	var zoom := minf(size.x / 1500.0, size.y / 800.0)
	dial.scale = Vector2.ONE * zoom
	dial.position = size * 0.5 - Vector2(0, 44) * zoom


## Instance this screen and call load_scene("res://path/to/scene.tscn").
func load_scene(path: String) -> void:
	if not _path.is_empty():
		return
	_path = path
	if not ResourceLoader.exists(path, "PackedScene") or ResourceLoader.load_threaded_request(path, "PackedScene") != OK:
		_fail()
		return
	_load_time = 0.0
	_progress = 0.0
	_fade_time = 0.0
	$Fade.show()
	_update_loading_art()
	show()
	set_process(true)


func _fail() -> void:
	var failed_path := _path
	_path = ""
	hide()
	set_process(false)
	load_failed.emit(failed_path)


func _process(delta: float) -> void:
	_load_time += delta
	if _path.is_empty():
		_progress = minf(_load_time / ALIGN_TIME, 1.0)
	else:
		_poll_scene(delta)
	if is_inside_tree():
		_update_loading_art()


func _poll_scene(delta: float) -> void:
	var report := []
	var status := ResourceLoader.load_threaded_get_status(_path, report)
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
			var scene := ResourceLoader.load_threaded_get(_path) as PackedScene
			if scene == null or get_tree().change_scene_to_packed(scene) != OK:
				_fail()
		ResourceLoader.THREAD_LOAD_FAILED, ResourceLoader.THREAD_LOAD_INVALID_RESOURCE:
			_fail()


func _update_loading_art() -> void:
	$Sky.set_drift(0.5 - 0.5 * cos(_load_time * 0.3))
	dial.get_node("Progress").value = _progress
	dial.get_node("Compass").rotation = lerpf(-PI / 2, 0.0, smoothstep(0, 1, _progress))
	dial.get_node("CenterStar").scale = Vector2.ONE * (0.5 + 0.2 * sin(_load_time * 7))
	for star: Sprite2D in dial.get_node("Stars").get_children():
		var index := star.get_index()
		var lit := smoothstep(index, index + 0.65, _progress * 6)
		star.modulate.a = 0.22 + 0.78 * lit
		star.scale = Vector2.ONE * (0.23 + 0.43 * lit)
	$Fade.modulate.a = maxf(1 - smoothstep(0, 0.22, _load_time), smoothstep(0, FADE_TIME, _fade_time))
