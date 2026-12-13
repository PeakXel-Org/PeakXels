@tool
extends Node2D

## The first points trace the foot from north to south. The last two close the plateau.
## The visible ledge and its collision share this outline.
@export var inward := 1

func _draw() -> void:
	var outline := get_node_or_null("Footprint") as CollisionPolygon2D
	if outline == null or outline.polygon.size() < 4:
		return
	var points := outline.polygon
	draw_colored_polygon(points, Color("#253c39"))
	var rng := RandomNumberGenerator.new()
	rng.seed = 814 if inward == 1 else 539
	var facets := [Color("#394446"), Color("#414c4b"), Color("#333f41"), Color("#46504c")]
	for i in range(points.size() - 3):
		var a := points[i]
		var b := points[i + 1]
		var back := Vector2(-inward * 19, -9)
		var rim_a := a + back
		var rim_b := b + back
		var knee := (a + b) * 0.5 + Vector2(-inward * rng.randi_range(4, 9), -2)
		draw_colored_polygon(PackedVector2Array([a, b, rim_b, rim_a]), facets[rng.randi_range(0, 3)])
		draw_colored_polygon(PackedVector2Array([rim_a, knee, a]), Color("#52605a"))
		draw_polyline(PackedVector2Array([rim_a, knee, b]), Color("#293436"), 2.0)
		draw_line(a, b, Color("#1c302f"), 3.0)
		draw_line(rim_a, rim_b, Color("#697561"), 3.0)
		draw_line(rim_a + Vector2(-inward * 2, 0), rim_b + Vector2(-inward * 2, 0), Color("#435947"), 3.0)
		for j in range(5):
			var moss := rim_a.lerp(rim_b, rng.randf()) + Vector2(-inward * rng.randi_range(3, 14), 0)
			draw_rect(Rect2(moss.round(), Vector2(rng.randi_range(2, 5), 2)), Color("#50614d"))
