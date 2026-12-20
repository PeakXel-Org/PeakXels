extends RefCounted


static func play(preview: AnimatedSprite2D, tween: Tween) -> void:
	var rest := preview.position
	for x in [-42, 42, 0]:
		var pose := &"walking_west" if x <= 0 else &"walking_east"
		tween.tween_callback(preview.set_animation.bind(pose))
		tween.tween_property(preview, "position:x", rest.x + x, 0.22).set_trans(Tween.TRANS_SINE)
