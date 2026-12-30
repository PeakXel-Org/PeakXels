extends RefCounted

const MenuTween = preload("res://scripts/player/pause/animations/menu_tween.gd")

const GEAR_TURN_SECONDS := 32.0


static func play(panel: Control) -> Tween:
	var gear_motion := MenuTween.create(panel).set_parallel().set_loops()
	var gears := panel.get_node("Gears")
	for gear: Sprite2D in gears.get_children():
		var clockwise := gear.name == &"TopLarge" or gear.name == &"BottomSmall"
		var start := gear.rotation
		var end := start + (TAU if clockwise else -TAU)
		gear_motion.tween_property(gear, "rotation", end, GEAR_TURN_SECONDS).from(start)
	return gear_motion
