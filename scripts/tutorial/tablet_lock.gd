extends "res://scripts/ui/challenge_tablet.gd"

const START := Vector2(284, 366)
const DROP := 121.0
const GRAVITY := 10.0
const EXAMPLE_SPEED := 6
const EXAMPLE_TIME := 2

const GOLD := Color("#ffda8c")
const ICE := Color("#87efff")
const TRAIL_STEPS := 48

@onready var diagram: Node2D = $Tablet/Diagram
@onready var trail: Node2D = $Tablet/Diagram/Trail
@onready var spark: Sprite2D = $Tablet/Diagram/Spark
@onready var example_label: Label = $Tablet/Diagram/Example

var flight_time := 0


func _ready() -> void:
	super()
	# Pool the markers once. Their positions follow the selected speed.
	for index in TRAIL_STEPS:
		var marker := Sprite2D.new()
		marker.texture = spark.texture
		marker.modulate = ICE
		marker.scale = Vector2.ONE * 0.45
		trail.add_child(marker)


func _prepare() -> void:
	flight_time = randi_range(1, 2)
	answer = randi_range(4, 9)
	slider.set_value_no_signal(answer - 2)
	check_duration = flight_time
	example = "Speed = range ÷ time"
	example_value = EXAMPLE_SPEED


func _question_for(demo: bool) -> String:
	var duration := EXAMPLE_TIME if demo else flight_time
	var distance := (EXAMPLE_SPEED if demo else answer) * duration
	diagram.get_node("Measurements").text = "Range  %d m     Fall time  %d s" % [distance, duration]
	return question.format({"distance": distance, "time": duration})


func _update_content(demo: bool) -> void:
	var duration := EXAMPLE_TIME if demo else flight_time
	var distance := (EXAMPLE_SPEED if demo else answer) * duration
	var aligned := mode == Mode.EDIT and _is_correct()
	var height := 0.5 * GRAVITY * duration * duration
	diagram.get_node("Height").text = "↓ %d m" % height
	diagram.get_node("Equation").text = "%d m/s × %d s = %d m" % [selection, duration, selection * duration]
	example_label.visible = demo
	if demo:
		var calculation := "%d m ÷ %d s" % [distance, duration]
		example_label.text = example + "\n\n" + calculation
		if elapsed >= 1.0:
			example_label.text += "\n\n= %d m/s" % EXAMPLE_SPEED
	_update_trajectory(duration, distance, demo, aligned)
	_update_feedback(duration, demo, aligned)


func _update_trajectory(duration: int, distance: int, demo: bool, aligned: bool) -> void:
	# Normalize the fall so both heights fit the same graph.
	var pixels_per_meter := 42.0 / duration
	var target := START + Vector2(distance * pixels_per_meter, DROP)
	var fraction := 1.0
	if demo or mode == Mode.CHECK:
		var delay := 1.4 if demo else 0.0
		fraction = clampf((elapsed - delay) / duration, 0.0, 1.0)

	var gear: Sprite2D = diagram.get_node("Target")
	var lit := aligned or mode == Mode.SUCCESS or (demo and fraction >= 1.0)
	gear.position = target
	gear.modulate = ICE if lit else GOLD
	gear.rotation = -elapsed if lit else 0.0
	diagram.get_node("Launcher").rotation = elapsed * 0.6
	diagram.get_node("RangeGuide").size.x = target.x - START.x
	var vertical: TextureRect = diagram.get_node("DropGuide")
	vertical.position = Vector2(target.x, START.y)
	vertical.rotation = PI / 2
	vertical.size.x = DROP
	var halo: Sprite2D = diagram.get_node("Halo")
	halo.visible = aligned
	halo.position = target
	halo.modulate = ICE
	halo.scale = Vector2.ONE * (0.18 + 0.015 * sin(elapsed * 5))

	_position_spark(selection * duration * pixels_per_meter, fraction)


func _position_spark(horizontal: float, fraction: float) -> void:
	# A horizontal launch covers distance linearly while the drop grows with time squared.
	for marker: Sprite2D in trail.get_children():
		var step := marker.get_index() + 1
		var t := float(step) / TRAIL_STEPS
		marker.visible = t <= fraction and (mode != Mode.EDIT or step % 3 == 0)
		marker.position = START + Vector2(horizontal * t, DROP * t * t)
	spark.position = START + Vector2(horizontal * fraction, DROP * fraction * fraction)


func _update_feedback(duration: int, demo: bool, aligned: bool) -> void:
	feedback.add_theme_color_override("font_color", Color("#cedff3"))
	if demo:
		feedback.text = "Watch the spark fall as it travels toward the gear."
	elif mode == Mode.CHECK:
		feedback.text = "Launching at %d m/s." % selection
	elif mode == Mode.SUCCESS:
		feedback.add_theme_color_override("font_color", Color("#80ecc0"))
		feedback.text = success_text
	elif aligned:
		feedback.add_theme_color_override("font_color", Color("#80ecc0"))
		feedback.text = "On target! Press Launch to unlock the door."
	elif selection > answer:
		feedback.add_theme_color_override("font_color", Color("#ffc18d"))
		feedback.text = "%d m too far. Tap - to slow down." % ((selection - answer) * duration)
	elif missed:
		feedback.add_theme_color_override("font_color", Color("#ffc18d"))
		feedback.text = "%d m short. Tap + to go farther." % ((answer - selection) * duration)
	else:
		feedback.text = "Line up the spark with the gear, then press Launch."
