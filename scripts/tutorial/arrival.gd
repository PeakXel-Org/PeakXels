extends Control

# Animated in scenes/cutscenes/arrival.tscn alongside the overview camera.
@export_range(0, 1) var trail := 0.0

@onready var player: CharacterBody2D = $"../../Player"
@onready var follow: Camera2D = player.get_node("FollowCamera")
@onready var camera: Camera2D = $"../../Environment/TutorialOverview"
@onready var timeline: AnimationPlayer = $"../../AnimationPlayer"

var backdrop := Polygon2D.new()
var finished := false


func _ready() -> void:
	player.process_mode = Node.PROCESS_MODE_DISABLED
	player.get_node("UI").hide()
	player.get_node("UI/TouchControls").hide()
	# Cover the clear color outside the playable ground during the wide shot.
	backdrop.polygon = PackedVector2Array([Vector2(-4000, -3000), Vector2(4000, -3000),
		Vector2(4000, 2000), Vector2(-4000, 2000)])
	backdrop.color = Color("#122d30")
	backdrop.z_index = -4096
	camera.add_child(backdrop)
	camera.enabled = true
	camera.make_current()
	timeline.animation_finished.connect(_finish)
	timeline.play(&"arrival")
	timeline.advance(0)
	_process(0)


func _process(_delta: float) -> void:
	$Mist.material.set_shader_parameter("density", 1.0 - trail)
	# Align with the follow camera's lower limit on taller screens.
	var bottom := follow.limit_bottom - size.y / (2 * follow.zoom.y)
	camera.offset.y = minf(0.0, bottom - player.global_position.y) * trail
	camera.force_update_scroll()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") or event.is_action_pressed("ui_accept"):
		get_viewport().set_input_as_handled()
		_finish()


func _finish(_animation: StringName = &"") -> void:
	if finished:
		return
	finished = true
	timeline.pause()
	timeline.queue_free()
	set_process(false)
	player.process_mode = Node.PROCESS_MODE_INHERIT
	player.get_node("UI").show()
	player.get_node("UI/TouchControls").show()
	follow.make_current()
	camera.enabled = false
	camera.offset = Vector2.ZERO
	backdrop.queue_free()
	get_parent().queue_free()
