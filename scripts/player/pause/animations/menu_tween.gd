extends RefCounted


static func create(owner: Node) -> Tween:
	return owner.create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS).set_ignore_time_scale(true)
