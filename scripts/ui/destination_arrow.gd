extends CanvasLayer

## Assign the traveler and a world-space target on the same viewport.
@export var player: Node2D
@export var destination: Node2D
## World units. Area2D targets also count as reached while overlapping.
@export_range(0, 500, 1, "or_greater") var arrival_radius := 32.0

@onready var arrow: Sprite2D = $Arrow
var elapsed := 0.0


func point_to(target: Node2D) -> void:
	destination = target
	elapsed = 0.0


func _process(delta: float) -> void:
	arrow.hide()
	if not is_instance_valid(player) or not is_instance_valid(destination):
		return
	if not player.is_inside_tree() or not destination.is_inside_tree() or not player.can_process():
		return
	if player.global_position.distance_to(destination.global_position) <= arrival_radius:
		return
	if destination is Area2D and player is PhysicsBody2D and destination.overlaps_body(player):
		return

	elapsed += delta
	var screen := get_viewport().get_visible_rect().size
	var unit := minf(screen.x / 1400.0, screen.y / 800.0)
	var bounds := Rect2(Vector2.ZERO, screen).grow(-64.0 * unit)
	var goal := destination.get_global_transform_with_canvas().origin
	var hover := goal - Vector2.DOWN * (62.0 + 5.0 * sin(elapsed * 4.0)) * unit
	arrow.scale = Vector2.ONE * 0.5 * unit
	if bounds.has_point(hover) and goal.y < screen.y:
		arrow.position = hover
		arrow.rotation = PI
	else:
		# Intersect the player's sight line with the inset screen edge.
		var origin := player.get_global_transform_with_canvas().origin.clamp(bounds.position, bounds.end)
		var direction := origin.direction_to(goal)
		var edge := Vector2(bounds.end.x if direction.x > 0 else bounds.position.x,
			bounds.end.y if direction.y > 0 else bounds.position.y)
		var dx := (edge.x - origin.x) / direction.x if direction.x != 0 else INF
		var dy := (edge.y - origin.y) / direction.y if direction.y != 0 else INF
		arrow.position = origin + direction * minf(minf(dx, dy), origin.distance_to(goal))
		arrow.rotation = Vector2.UP.angle_to(direction)
	arrow.show()
