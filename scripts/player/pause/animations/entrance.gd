extends RefCounted

const MenuTween = preload("menu_tween.gd")


static func play(panel: Control, overlay: Control) -> Tween:
	var motion := MenuTween.create(panel).set_parallel()
	motion.tween_property(overlay, "modulate:a", 1.0, 0.2).from(0.0)
	motion.tween_property(panel, "position:y", panel.position.y, 0.36).from(
		panel.position.y + 70).set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_OUT)
	return motion
