extends "res://scripts/ui/cinematic.gd"

const DURATION = 10.0
const TEAM_DURATION = 2.8
const LOGO = preload("res://assets/main/peakxels.png")

var _elapsed := -TEAM_DURATION


func _ready() -> void:
	super()
	$Skip.modulate.a = 0.0


func _process(delta: float) -> void:
	var previous := _elapsed
	_elapsed += delta
	if previous < 0.0 and _elapsed >= 0.0:
		$Chimes.play()
	$Skip.modulate.a = 0.65 * smoothstep(0.3, 0.9, _elapsed + TEAM_DURATION) * (1.0 - smoothstep(9.1, DURATION, _elapsed))
	if _elapsed >= DURATION:
		_finish()
		return
	queue_redraw()


func _draw() -> void:
	var screen := Rect2(Vector2.ZERO, size)
	draw_rect(screen, DARK)
	if _elapsed < 0:
		_draw_team()
		return
	_draw_sky(_elapsed, smoothstep(0.0, DURATION, _elapsed))
	var zoom := minf(size.x / 1360.0, size.y / 800.0)
	var center := size * 0.5
	if _elapsed < 4.0:
		var scale_factor := zoom * (1.0 + 0.06 * smoothstep(0, 4, _elapsed))
		draw_set_transform(center - Vector2(900, 400) * scale_factor, 0, Vector2.ONE * scale_factor)
		_draw_town(size.x / scale_factor)

	draw_set_transform(Vector2.ZERO)
	var night := smoothstep(2.8, 4.0, _elapsed) - 0.33 * smoothstep(4.0, 5.2, _elapsed)
	draw_rect(screen, Color(DARK, night))
	if _elapsed >= 4.0 and _elapsed < 7.45:
		var rise := smoothstep(4.0, 4.8, _elapsed)
		var push := smoothstep(6.8, 7.45, _elapsed)
		var tablet_scale := zoom * (0.91 + 0.09 * rise + push * 0.45)
		var tablet_center := center + Vector2(0, (32 - rise * 84) * zoom)
		_draw_tablet(Transform2D(0, Vector2.ONE * tablet_scale, 0, tablet_center), _elapsed - 4.46)
		_caption("“Follow the stars, my little inventor.”", Vector2(0, 299), smoothstep(4.48, 5.04, _elapsed))
		draw_set_transform(Vector2.ZERO)
		draw_rect(screen, Color(DARK, maxf(1.0 - rise, push)))

	if _elapsed >= 7.45:
		draw_set_transform(center, 0, Vector2.ONE * zoom)
		_draw_title()
		draw_set_transform(Vector2.ZERO)

	var curtain := maxf(1.0 - smoothstep(0.0, 0.46, _elapsed), smoothstep(9.1, DURATION, _elapsed))
	draw_rect(screen, Color(DARK, curtain))


func _draw_team() -> void:
	var time := _elapsed + TEAM_DURATION
	var fade := smoothstep(0, 0.5, time) * (1.0 - smoothstep(2.22, TEAM_DURATION, time))
	_draw_sky(time, 0.0)
	draw_rect(Rect2(Vector2.ZERO, size), Color(DARK, 0.78))
	var zoom := minf(size.x / 960, size.y / 800) * (0.94 + time * 0.024)
	draw_set_transform(size * 0.5, 0, Vector2.ONE * zoom)
	_light(Vector2(0, -30), Vector2(1100, 990), Color("#cec8ff"))
	_light(Vector2(0, 109), Vector2(920, 470), Color("#ede6ff"))
	draw_texture_rect(LOGO, Rect2(-262, -300, 524, 524), false)
	_caption("P R E S E N T S", Vector2(0, 247), 1.0)
	draw_set_transform(Vector2.ZERO)
	draw_rect(Rect2(Vector2.ZERO, size), Color(DARK, 1.0 - fade))


func _draw_town(view_width: float) -> void:
	var power := 1.0 - smoothstep(1.94, 2.12, _elapsed)
	var tint := Color("#24294c").lerp(Color.WHITE, power)
	_draw_skyline(view_width, tint)
	for window in [Vector2(1305, 564), Vector2(1522, 564), Vector2(1180, 599)]:
		_light(window, Vector2(154, 198), Color(BRASS, power * 0.52))

	# Streams of starlight converge on the lens until the clockwork stops.
	for index in range(36):
		var phase := fposmod(_elapsed * 0.63 + index * 0.173, 1.0)
		var start := Vector2(425 + 195 * sin(index * 7.2), -70 + 118 * cos(index * 2.1))
		var point := start.lerp(LENS, phase)
		var alpha := power * sin(phase * PI)
		draw_line(point, point.lerp(start, 0.12), Color(ICE, alpha * 0.4), 2, true)
		_spark(point, 3 + index % 6, Color(ICE, alpha))
	_spark(LENS, 21 + 48 * exp(-absf(_elapsed - 1.91) * 11), Color(ICE, power))

	var voice := smoothstep(0.38, 0.86, _elapsed)
	_light(Vector2(665, 393), Vector2(1170, 365), Color(DARK, voice))
	_caption("Grandma never told me", Vector2(665, 380), voice)
	_caption("why she closed the dome.", Vector2(665, 439), voice)


func _draw_title() -> void:
	var reveal := smoothstep(7.45, 7.98, _elapsed)
	draw_rect(Rect2(-1200, -800, 2400, 1600), Color(DARK, 0.33 * (1.0 - reveal)))
	_light(Vector2.ZERO, Vector2(1380, 710), Color(0.18, 0.42, 0.75, reveal * 0.52))
	var extent := TITLE.get_size() * (1.05 + 0.11 * reveal)
	draw_texture_rect(TITLE, Rect2(-extent / 2, extent), false, Color(1, 1, 1, reveal))
	var gleam := exp(-absf(_elapsed - 8.12) * 6)
	_spark(Vector2(0, 67), 10 + 34 * gleam, Color(ICE, gleam))
