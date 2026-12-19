extends RefCounted


static func play(preview: AnimatedSprite2D, tween: Tween) -> void:
	var rest := preview.position
	for height in [42, 24]:
		tween.tween_property(preview, "position:y", rest.y - height, 0.18).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tween.tween_property(preview, "position:y", rest.y, 0.18).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
