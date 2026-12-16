extends Control

const OBSERVATORY = preload("res://assets/main/main_menu_background_transparent_sky.png")
const TITLE = preload("res://assets/system/menus/main/title/title_logo.png")
const BRASS = Color("#ffca75")
const ICE = Color("#87efff")
const DARK = Color("#030410")
const LENS = Vector2(1202, 362)
const GEAR = preload("res://assets/system/menus/main/title/title_gear_brass.png")
const GEM = preload("res://assets/system/menus/main/title/title_gem.png")

@export var sky: Texture2D
@export var glow: Texture2D

var _stars := PackedVector3Array()

func _ready() -> void:
	var random := RandomNumberGenerator.new()
	random.seed = 1729
	for index in range(440):
		_stars.append(Vector3(random.randf(), random.randf(), random.randf()))


func _draw_sky(time: float, drift: float) -> void:
	var screen := Rect2(Vector2.ZERO, size)
	draw_rect(screen, DARK)
	draw_texture_rect(sky, Rect2(-size * 0.05 * drift, size * 1.05), false)
	for star in _stars:
		var point := Vector2(star.x, star.y) * size
		point.x -= drift * star.z * 18.0
		var pulse := 0.55 + 0.34 * sin(time * 2.3 + star.x * 120.0)
		var color := BRASS if star.y < 0.16 else ICE
		var width := 1.3 + 2.8 * pow(star.z, 6)
		draw_rect(Rect2(point.round(), Vector2.ONE * width), Color(color, pulse))
		if star.z > 0.973:
			_light(point, Vector2(32, 32), Color(color, pulse * 0.55))


func _light(point: Vector2, extent: Vector2, color: Color) -> void:
	draw_texture_rect(glow, Rect2(point - extent * 0.5, extent), false, color)


func _spark(point: Vector2, radius: float, color: Color) -> void:
	_light(point, Vector2.ONE * radius * 7, color)
	var points := PackedVector2Array()
	for index in range(8):
		var length := radius if index % 2 == 0 else radius * 0.18
		points.append(point + Vector2.from_angle(index * PI / 4) * length)
	draw_colored_polygon(points, Color(Color.WHITE, color.a))



func _draw_skyline(view_width: float, tint: Color) -> void:
	var margin := maxf(0, (view_width - 1800) / 2)
	if margin > 0:
		draw_texture_rect_region(OBSERVATORY, Rect2(-margin, -105, margin, 1216.8), Rect2(0, 0, 1, 1352), tint)
		draw_texture_rect_region(OBSERVATORY, Rect2(1800, -105, margin, 1216.8), Rect2(1999, 0, 1, 1352), tint)
	draw_texture_rect(OBSERVATORY, Rect2(0, -105, 1800, 1216.8), false, tint)
