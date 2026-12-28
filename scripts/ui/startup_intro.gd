extends "res://scripts/ui/cinematic.gd"


func _on_shot_started(shot: Node2D) -> void:
	if shot == $Shots/Town:
		$Chimes.play()
