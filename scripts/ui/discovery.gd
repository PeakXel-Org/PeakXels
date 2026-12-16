extends "res://scripts/ui/cinematic.gd"

const WALK = [
	preload("res://assets/player/walking/east/walking_right_01.png"),
	preload("res://assets/player/walking/east/walking_right_02.png"),
	preload("res://assets/player/walking/east/walking_right_03.png"),
	preload("res://assets/player/walking/east/walking_right_04.png"),
	preload("res://assets/player/walking/east/walking_right_05.png"),
	preload("res://assets/player/walking/east/walking_right_06.png"),
	preload("res://assets/player/walking/east/walking_right_07.png"),
	preload("res://assets/player/walking/east/walking_right_08.png"),
	preload("res://assets/player/walking/east/walking_right_09.png"),
]
const DESK = 4.0
const TOUCH = 6.75
const HILL = 9.6
const END = 16.0
const BOOKS = [Color("#863e34"), Color("#284256"), Color("#3c5548"), Color("#754532")]

var _time := 0.0


func _ready() -> void:
	super()
	$Skip.modulate.a = 0.0


func _process(delta: float) -> void:
	var previous := _time
	_time += delta
	if previous < TOUCH and _time >= TOUCH:
		# Match the six notes of the tablet's opening animation.
		$Chimes.play(4.46)
	$Skip.modulate.a = 0.7 * smoothstep(0, 0.5, _time) * (1 - smoothstep(END - 0.5, END, _time))
	if _time >= END:
		_finish()
		return
	queue_redraw()


func _draw() -> void:
	var zoom := minf(size.x / 1400, size.y / 800)
	var frame := Transform2D(0, Vector2.ONE * zoom, 0, size * 0.5)
	var view_width := size.x / zoom
	_draw_sky(_time, _time / END)
	draw_set_transform_matrix(frame)
	if _time < DESK:
		_study(view_width)
		_caption("After Grandma’s funeral, I packed up her study.", Vector2(0, 302), 1)
	elif _time < HILL:
		_desk(frame, view_width)
		draw_set_transform_matrix(frame)
		if _time < 7.0:
			_caption("Under her journals, I found a tablet.", Vector2(0, 302), 1 - smoothstep(6.7, 7, _time))
		else:
			_caption("It lit up the moment I touched it.", Vector2(0, 302), smoothstep(7, 7.3, _time))
	else:
		_hill(frame, view_width)
		draw_set_transform_matrix(frame)
		if _time < 12.65:
			_caption("The town’s astral energy was almost gone.", Vector2(0, 302), 1 - smoothstep(12.4, 12.65, _time))
		else:
			_caption("Fixing her telescope could light the town again.", Vector2(0, 302), smoothstep(12.65, 12.9, _time))
	draw_set_transform(Vector2.ZERO)
	var fade := maxf(1 - smoothstep(0, 0.4, _time), smoothstep(END - 0.5, END, _time))
	for cut in [DESK, HILL]:
		fade = maxf(fade, 1 - smoothstep(0, 0.32, absf(_time - cut)))
	draw_rect(Rect2(Vector2.ZERO, size), Color(DARK, fade))


func _walk(feet: Vector2, scale_factor: float, seconds: float) -> void:
	var sprite: Texture2D = WALK[int(seconds * 10) % WALK.size()]
	var origin := feet - Vector2(76, 132) * scale_factor
	draw_texture_rect(sprite, Rect2(origin.round(), sprite.get_size() * scale_factor), false)


func _study(width: float) -> void:
	# The moving sky remains visible through the mullions of the study window.
	var edge := width * 0.5
	draw_rect(Rect2(-edge, -400, edge - 480, 800), DARK)
	draw_rect(Rect2(-80, -400, edge + 80, 800), DARK)
	draw_rect(Rect2(-480, -400, 400, 96), DARK)
	draw_rect(Rect2(-480, 64, 400, 336), DARK)
	draw_rect(Rect2(-480, -304, 400, 368), Color("#885632"), false, 14)
	draw_rect(Rect2(-288, -304, 16, 368), Color("#492d28"))
	draw_rect(Rect2(-480, -160, 400, 14), Color("#492d28"))
	_light(Vector2(-280, -50), Vector2(1000, 780), Color(0.2, 0.41, 0.74, 0.4))
	for row in range(3):
		var y := -210 + row * 102
		for index in range(14):
			var h := 50 + (index * 17 + row * 7) % 36
			var x := 110 + index * 32
			draw_rect(Rect2(x, y - h, 28, h), BOOKS[(index + row) % 4])
			draw_rect(Rect2(x, y - 15, 28, 4), Color("#cc924c"))
		draw_rect(Rect2(80, y, 500, 14), Color("#563329"))
	draw_rect(Rect2(-edge, 150, width, 90), Color("#231820"))
	draw_rect(Rect2(-edge, 222, width, 178), DARK)
	draw_rect(Rect2(45, 34, 528, 137), Color("#492626"))
	draw_rect(Rect2(21, 26, 574, 19), Color("#ad6638"))
	for index in range(3):
		draw_rect(Rect2(61 + index * 165, 56, 150, 78), Color("#77432f"))
		draw_circle(Vector2(136 + index * 165, 88), 8, BRASS)
		draw_rect(Rect2(65 + index * 9, 6 - index * 22, 133, 20), BOOKS[index])
		draw_rect(Rect2(71 + index * 9, 10 - index * 22, 118, 11), Color("#daae73"))
	draw_rect(Rect2(440, -70, 18, 96), Color("#8f592e"))
	draw_rect(Rect2(412, -91, 74, 57), Color("#ffda81"))
	_light(Vector2(449, -64), Vector2(720, 610), Color(1, 0.59, 0.19, 0.68))
	_walk(Vector2(lerpf(-510, -9, smoothstep(0.15, 2.95, _time)), 166), 3.9, minf(_time, 2.72))


func _desk(frame: Transform2D, width: float) -> void:
	var reveal := smoothstep(4.85, 6.55, _time)
	var wake := _time - TOUCH
	draw_rect(Rect2(-width / 2, -400, width, 800), DARK)
	for index in range(8):
		draw_rect(Rect2(-width / 2, -400 + index * 78, width, 75), Color("#392025"))
		draw_rect(Rect2(-width / 2, -400 + index * 78, width, 4), Color("#57302b"))
	_light(Vector2(430, -230), Vector2(1330, 1150), Color(1, 0.55, 0.18, 0.32))
	var tablet := Transform2D(-0.08 * (1 - reveal), Vector2.ONE * (0.82 + 0.14 * reveal), 0, Vector2(0, -85))
	_draw_tablet(frame * tablet, wake)
	for side in [-1, 1]:
		var offset := Vector2(side * (164 + 442 * reveal), -82 + side * 32)
		draw_set_transform_matrix(frame * Transform2D(side * (0.06 + 0.21 * reveal), offset))
		var cover := Rect2(-182, -236, 364, 472)
		draw_rect(cover.grow(10), Color("#150e19"))
		draw_rect(cover.grow(5), Color("#e8c783"))
		draw_rect(cover, BOOKS[0 if side < 0 else 1])
		draw_rect(cover.grow(-20), BRASS, false, 3)
		draw_rect(Rect2(-155, -236, 12, 472), Color("#251526"))
		draw_arc(Vector2.ZERO, 82, 0, TAU, 64, BRASS, 3)
		for index in range(8):
			var axis := Vector2.from_angle(index * PI / 4)
			draw_line(axis * 22, axis * (112 if index % 2 == 0 else 72), BRASS, 4)
		_spark(Vector2.ZERO, 24, BRASS)
	if wake > -0.65 and wake < 0.85:
		var reach := smoothstep(-0.65, 0, wake) - smoothstep(0.16, 0.85, wake)
		var fingertip := Vector2(380, 420).lerp(Vector2(0, -85), reach)
		draw_set_transform_matrix(frame * Transform2D(-0.58, fingertip))
		_draw_hand()
		draw_set_transform_matrix(frame)
		draw_rect(Rect2(-width / 2, 224, width, 176), DARK)


func _draw_hand() -> void:
	# The index finger touches the crystal, then withdraws as the gears turn.
	var skin := Color("#cc8d58")
	var shade := Color("#844633")
	draw_rect(Rect2(-24, 183, 130, 480), Color("#352726"))
	draw_rect(Rect2(-16, 194, 105, 460), Color("#856146"))
	draw_rect(Rect2(-26, 77, 131, 124), shade)
	draw_rect(Rect2(-21, 80, 117, 110), skin)
	for index in range(4):
		var tip := Vector2(index * 31 - 20, [0, 53, 65, 82][index])
		draw_rect(Rect2(tip, Vector2(34, 98)), shade)
		draw_rect(Rect2(tip + Vector2(4, 4), Vector2(25, 92)), skin)
		draw_rect(Rect2(tip + Vector2(5, 5), Vector2(18, 12)), Color("#f6c587"))
	draw_rect(Rect2(-50, 112, 38, 60), shade)
	draw_rect(Rect2(-43, 117, 33, 47), skin)
	draw_rect(Rect2(-35, 184, 150, 52), Color("#62432e"))
	draw_rect(Rect2(-30, 190, 138, 37), Color("#dcc8a3"))
	draw_circle(Vector2(80, 207), 10, Color("#a66b31"))


func _hill(frame: Transform2D, width: float) -> void:
	var elapsed := _time - HILL
	var shift := maxf(0, (1800 - width) * 0.36)
	draw_set_transform_matrix(frame.translated_local(Vector2(-900 - shift, -400)))
	var power := 1.0 - smoothstep(0.7, 2.4, elapsed)
	_draw_skyline(width, Color("#454570").lerp(Color("#aaa0b4"), power))
	_spark(LENS, 7 + 6 * sin(elapsed * 2), Color(ICE, 0.6))
	draw_set_transform_matrix(frame)
	draw_rect(Rect2(-width / 2, 205, width, 195), DARK)
	draw_rect(Rect2(-width / 2, 205, width, 6), Color("#574256"))
	var x := -564 + elapsed * 115
	_light(Vector2(x, 103), Vector2(430, 360), Color(0.34, 0.52, 0.86, 0.41))
	_walk(Vector2(x, 207), 2.2, elapsed)
