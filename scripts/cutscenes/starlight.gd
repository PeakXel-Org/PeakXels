extends Node2D

@export var seconds := 0.0:
	set(value):
		seconds = value
		if is_node_ready():
			_update_lights()

@export var menu_loop := false


func _ready() -> void:
	set_process(menu_loop)
	var count := 14 if menu_loop else 36
	for index in count:
		var star := Sprite2D.new()
		star.texture = $Lens.texture
		star.scale = Vector2.ONE * (3 + index % 6) / 35.0
		$Dust.add_child(star)
	_update_lights()


func _process(delta: float) -> void:
	seconds += delta


func _update_lights() -> void:
	var speed := 0.28 if menu_loop else 0.63
	var power := 1.0 if menu_loop else 1.0 - smoothstep(1.86, 2.38, seconds)
	modulate.a = power
	$Windows.modulate.a = 0.6 + 0.15 * sin(seconds * 2) if menu_loop else 1.0
	var radius := 11.0 + 4.0 * sin(seconds * 1.7) if menu_loop else 21.0 + 31.0 * exp(-pow((seconds - 1.91) / 0.16, 2))
	$Lens.scale = Vector2.ONE * radius / 35.0
	for star in $Dust.get_children():
		var index := star.get_index()
		var phase := fposmod(seconds * speed + index * 0.173, 1.0)
		var start := Vector2(285 + 195 * sin(index * 7.2), -70 + 142 * cos(index * 2.1))
		if menu_loop:
			start = Vector2(680 + 120 * sin(index * 7.2), 46 * cos(index * 2.1))
		star.position = start.lerp($Lens.position, phase)
		star.modulate.a = sin(phase * PI)
