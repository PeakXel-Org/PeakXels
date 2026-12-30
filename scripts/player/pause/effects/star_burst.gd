extends RefCounted

const MenuTween = preload("res://scripts/player/pause/animations/menu_tween.gd")

var sparks: Array[Sprite2D] = []
var burst: Tween


func _init(panel: Control) -> void:
	for i in 10:
		var spark := Sprite2D.new()
		spark.texture = panel.get_node("Star0").texture
		spark.hide()
		panel.add_child.call_deferred(spark)
		sparks.append(spark)


func play(rest: Vector2) -> void:
	if burst:
		burst.kill()
	burst = MenuTween.create(sparks[0]).set_parallel()
	var angle := randf() * TAU
	for i in sparks.size():
		var spark := sparks[i]
		var direction := Vector2.from_angle(angle + TAU * i / sparks.size())
		spark.position = rest + direction * Vector2(61, 105)
		spark.scale = Vector2.ONE * randf_range(0.52, 0.95)
		spark.modulate.a = 1.0
		spark.show()
		var target := rest + direction * randf_range(145, 169)
		burst.tween_property(spark, "position", target, 0.45).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		burst.tween_property(spark, "modulate:a", 0.0, 0.32).set_delay(0.13)


func stop() -> void:
	if burst:
		burst.kill()
		for spark in sparks:
			spark.hide()
