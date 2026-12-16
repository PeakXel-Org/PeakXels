extends "res://scripts/ui/observatory_sky.gd"

@export_file("*.tscn") var next_scene: String

var _finishing := false


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") or event.is_action_pressed("ui_accept"):
		get_viewport().set_input_as_handled()
		_finish()


func _finish() -> void:
	if _finishing:
		return
	_finishing = true
	var result := get_tree().change_scene_to_file(next_scene)
	if result != OK:
		push_error("Could not leave the cutscene: " + error_string(result))
		set_process(false)
		_finishing = false
		$Skip.modulate.a = 1.0


func _caption(line: String, baseline: Vector2, alpha: float) -> void:
	draw_string(ThemeDB.fallback_font, baseline - Vector2(600, 0), line,
		HORIZONTAL_ALIGNMENT_CENTER, 1200, 43, Color("#ffe6bc", alpha))


func _draw_tablet(frame: Transform2D, time_since_wake: float) -> void:
	draw_set_transform_matrix(frame)
	var wake := smoothstep(0.0, 0.39, time_since_wake)
	_light(Vector2.ZERO, Vector2(1160, 815), Color(0.18, 0.52, 0.83, 0.44 * wake))
	# Recessed glass, brass bezel and paired winding mechanisms.
	var plate := Rect2(-344, -196, 688, 392)
	draw_rect(plate.grow(8), Color("#100e19"))
	draw_rect(plate, Color("#88502f"))
	draw_rect(plate.grow(-6), Color("#432334"))
	draw_rect(plate.grow(-12), Color("#ca8843"), false, 5)
	draw_rect(plate.grow(-28), Color("#091020"))
	draw_rect(plate.grow(-30), BRASS, false, 2)
	for side in [-1, 1]:
		draw_set_transform_matrix(frame)
		for edge in [-1, 1]:
			var corner := Vector2(side * 322, edge * 174)
			draw_rect(Rect2(corner - Vector2(19, 19), Vector2(38, 38)), Color("#bc803e"))
			draw_circle(corner, 9, Color("#45262a"))
			draw_circle(corner - Vector2(1, 2), 6, BRASS)
		var angle: float = side * smoothstep(0.0, 1.99, time_since_wake) * 2.4
		draw_set_transform_matrix(frame * Transform2D(angle, Vector2(side * 325, 0)))
		draw_texture_rect(GEAR, Rect2(-49, -49, 98, 98), false)
	draw_set_transform_matrix(frame)
	_draw_star_map(wake, time_since_wake)


func _draw_star_map(wake: float, time_since_wake: float) -> void:
	var turn := 0.52 * (1.0 - smoothstep(0.04, 2.19, time_since_wake))
	for radius in [115, 135]:
		draw_arc(Vector2.ZERO, radius, 0, TAU, 100, Color(BRASS, 0.52), 2, true)
	for index in range(48):
		var axis := Vector2.from_angle(TAU * index / 48 + turn)
		draw_line(axis * 129, axis * 135, BRASS, 2)
	for index in range(6):
		var axis := Vector2.from_angle(TAU * index / 6 + turn)
		var point := axis * 115
		var time := time_since_wake - 0.26 - index * 0.28
		var lit := smoothstep(-0.08, 0.06, time)
		draw_line(axis * 42, point, Color(ICE, 0.46 * lit), 2)
		draw_circle(point, 13, DARK)
		draw_circle(point, 12, BRASS, false, 2)
		_spark(point, 16 + 16 * exp(-absf(time) * 8), Color(ICE, lit))
	for side in [-1, 1]:
		for offset in [-8, 8]:
			draw_line(Vector2(side * 148, offset), Vector2(side * 256, offset), Color(BRASS, 0.6), 2)
		_spark(Vector2(side * 213, 0), 15, Color(BRASS, wake))
	_light(Vector2.ZERO, Vector2(215, 215), Color(ICE, wake * 0.72))
	draw_texture_rect(GEM, Rect2(-42, -42, 84, 84), false, Color("#343453").lerp(Color.WHITE, wake))
	_spark(Vector2.ZERO, 13 + 42 * smoothstep(1.85, 2.72, time_since_wake), Color(ICE, wake))
