extends RefCounted

const MenuTween = preload("menu_tween.gd")


static func play(preview: AnimatedSprite2D) -> Tween:
	var frames := preview.sprite_frames
	var animation := preview.animation
	var fps := frames.get_animation_speed(animation)
	var preview_tween := MenuTween.create(preview).set_loops()
	for i in range(frames.get_frame_count(animation)):
		preview_tween.tween_callback(preview.set_frame.bind(i))
		preview_tween.tween_interval(frames.get_frame_duration(animation, i) / fps)
	return preview_tween
