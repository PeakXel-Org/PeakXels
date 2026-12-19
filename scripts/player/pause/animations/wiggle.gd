extends RefCounted


static func play(preview: AnimatedSprite2D, tween: Tween) -> void:
	for angle in [-12, 12, -9, 9, 0]:
		tween.tween_property(preview, "rotation_degrees", angle, 0.12).set_trans(Tween.TRANS_SINE)
