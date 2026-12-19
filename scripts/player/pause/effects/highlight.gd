extends RefCounted

const MenuTween = preload("res://scripts/player/pause/animations/menu_tween.gd")


static func play(button: Button, chime: AudioStreamPlayer) -> void:
	button.pivot_offset = button.size / 2
	button.scale = Vector2.ONE * 0.96
	MenuTween.create(button).tween_property(button, "scale", Vector2.ONE, 0.16).set_trans(Tween.TRANS_BACK)
	chime.play()
