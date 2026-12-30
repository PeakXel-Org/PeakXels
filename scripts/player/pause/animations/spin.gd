extends RefCounted


static func play(preview: AnimatedSprite2D, tween: Tween) -> void:
	var rest := preview.position
	var poses := [&"walking_east", &"walking_north", &"walking_west", &"walking_south"]
	var lift := [24, 32, 24, 0]
	for i in poses.size():
		tween.tween_callback(preview.set_animation.bind(poses[i]))
		tween.tween_property(preview, "position:y", rest.y - lift[i], 0.14)
