extends Control

signal accepted

@onready var actions: Control = $"../Actions"
@onready var title: Label = $"../Title"


func _ready() -> void:
	$Cancel.pressed.connect(cancel)
	$Accept.pressed.connect(accepted.emit)
	actions.get_node("Quit").pressed.connect(open)


func open() -> void:
	title.text = "Quit Game?"
	actions.hide()
	show()


func cancel() -> void:
	title.text = "Paused"
	hide()
	actions.show()
