extends CanvasLayer

signal solved
signal cancelled

enum Mode { EXAMPLE, EDIT, CHECK, SUCCESS }

## Configure a whole-number question directly, or override the hooks in an inherited scene.
@export var challenge_title := "Challenge"
@export_multiline var question := ""
@export var value_label := "Answer"
@export var unit := ""
@export var minimum := 2
@export var maximum := 10
@export var answer := 6
@export var submit_text := "Check"
@export var retry_text := "Check"
@export var success_text := "Challenge complete."
@export_multiline var example := ""
@export var example_duration := 5.5
@export var check_duration := 0.0

@onready var tablet: TextureRect = $Tablet
@onready var slider: HSlider = $Tablet/Value
@onready var decrease: Button = $Tablet/Decrease
@onready var increase: Button = $Tablet/Increase
@onready var submit: Button = $Tablet/Submit
@onready var help: Button = $Tablet/Demo
@onready var close: Button = $Tablet/Close
@onready var feedback: Label = $Tablet/Feedback
@onready var question_text: RichTextLabel = $Tablet/QuestionPanel/Question

var mode := Mode.EXAMPLE
var selection := 0
var elapsed := 0.0
var missed := false
var initialized := false
var example_value := 0


func _ready() -> void:
	set_process(false)
	hide()
	get_viewport().size_changed.connect(_layout)
	_layout()
	help.pressed.connect(_toggle_example)
	close.pressed.connect(_cancel)
	decrease.pressed.connect(_adjust.bind(-1))
	increase.pressed.connect(_adjust.bind(1))
	submit.pressed.connect(_submit)
	slider.value_changed.connect(_preview)
	slider.gui_input.connect(_touch_slider)
	if get_tree().current_scene == self:
		begin()


func _touch_slider(event: InputEvent) -> void:
	if mode != Mode.EDIT:
		return
	if event is InputEventScreenTouch or event is InputEventScreenDrag:
		var inset := slider.get_theme_icon("grabber").get_width() * 0.5
		slider.ratio = clampf(inverse_lerp(inset, slider.size.x - inset, event.position.x), 0, 1)
		slider.accept_event()


func _layout() -> void:
	var screen := get_viewport().get_visible_rect().size
	var fit := minf(screen.x / tablet.size.x, screen.y / tablet.size.y)
	tablet.scale = Vector2.ONE * fit
	tablet.position = (screen - tablet.size * fit) / 2


# Reopening preserves an unfinished attempt. Passing true starts a fresh one.
func begin(reset := false) -> void:
	if not initialized or reset:
		slider.max_value = maximum
		slider.min_value = minimum
		slider.set_value_no_signal(minimum)
		example_value = answer
		_prepare()
		initialized = true
	close.disabled = false
	help.visible = not example.is_empty()
	elapsed = 0.0
	show()
	set_process(true)
	_edit()
	_refresh_display()


func _prepare() -> void:
	pass


func _is_correct() -> bool:
	return selection == answer


func _toggle_example() -> void:
	if mode == Mode.EXAMPLE:
		_edit()
	elif mode == Mode.EDIT:
		mode = Mode.EXAMPLE
		elapsed = 0.0
		selection = example_value
		_show_question(true)
		help.text = "Skip"
		for control in [slider, decrease, increase, submit]:
			control.hide()
		help.grab_focus()


func _edit(after_miss := false) -> void:
	mode = Mode.EDIT
	_show_question(false)
	help.text = "Demo"
	help.disabled = false
	for control in [slider, decrease, increase, submit]:
		control.show()
	slider.editable = true
	submit.disabled = false
	_preview(slider.value)
	missed = after_miss
	submit.grab_focus()


func _adjust(step: int) -> void:
	if mode == Mode.EDIT:
		slider.value += step


func _preview(value: float) -> void:
	selection = int(value)
	missed = false
	decrease.disabled = value <= slider.min_value
	increase.disabled = value >= slider.max_value
	submit.text = submit_text if _is_correct() else retry_text


func _submit() -> void:
	if mode != Mode.EDIT:
		return
	mode = Mode.CHECK
	elapsed = 0.0
	help.disabled = true
	slider.editable = false
	for b in [decrease, increase, submit]:
		b.disabled = true


func _cancel() -> void:
	if mode == Mode.SUCCESS:
		return
	hide()
	set_process(false)
	cancelled.emit()


func _input(event: InputEvent) -> void:
	if not visible or not is_processing():
		return
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_cancel()
		return
	if mode != Mode.EDIT:
		return

	var left := event.is_action_pressed("ui_left", true)
	var right := event.is_action_pressed("ui_right", true)
	var focus := get_viewport().gui_get_focus_owner()
	if left or right:
		get_viewport().set_input_as_handled()
		_adjust(-1 if left else 1)
	# A pointer adjustment must not turn the next Enter into another speed change.
	elif event.is_action_pressed("ui_accept") and focus not in [close, help]:
		get_viewport().set_input_as_handled()
		_submit()


func _process(delta: float) -> void:
	elapsed += delta
	if mode == Mode.EXAMPLE and elapsed >= example_duration:
		_edit()
	elif mode == Mode.CHECK and elapsed >= check_duration:
		if _is_correct():
			mode = Mode.SUCCESS
			close.disabled = true
			elapsed = 0
		else:
			_edit(true)
	elif mode == Mode.SUCCESS and elapsed >= 1.45:
		set_process(false)
		hide()
		solved.emit()
		return
	_refresh_display()


func _refresh_display() -> void:
	var demo := mode == Mode.EXAMPLE
	$Tablet/Title.text = challenge_title
	$Tablet/Quantity.text = "Worked example" if demo else value_label
	$Tablet/Readout.visible = not demo
	$Tablet/Readout.text = ("%d %s" % [selection, unit]).strip_edges()
	_update_content(demo)


func _show_question(demo: bool) -> void:
	$Tablet/QuestionPanel/Heading.text = "EXAMPLE" if demo else "QUESTION"
	question_text.text = _question_for(demo)
	question_text.scroll_to_line(0)


# Override this for challenges with randomized values.
func _question_for(_demo: bool) -> String:
	return question


func _update_content(demo: bool) -> void:
	$Tablet/Prompt.text = example if demo else ""
	if demo:
		feedback.text = "Press Skip to return to the challenge."
	elif mode == Mode.SUCCESS:
		feedback.text = success_text
	elif missed:
		feedback.text = "Try another value."
	else:
		feedback.text = "Choose a value and press %s." % submit_text
