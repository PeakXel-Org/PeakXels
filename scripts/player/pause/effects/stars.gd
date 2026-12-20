extends RefCounted

const MenuTween = preload("res://scripts/player/pause/animations/menu_tween.gd")


static func play(panel: Control) -> Tween:
	var starlight := MenuTween.create(panel).set_parallel().set_loops()
	for i in range(5):
		var star: Control = panel.get_node("Star%d" % i)
		star.pivot_offset = star.size / 2
		star.scale = Vector2.ZERO
		starlight.tween_property(star, "scale", Vector2.ONE * 0.8, 0.7).from(
			Vector2.ZERO).set_delay(i * 0.42)
		starlight.tween_property(star, "scale", Vector2.ZERO, 0.9).from(
			Vector2.ONE * 0.8).set_delay(i * 0.42 + 0.7)
	return starlight
