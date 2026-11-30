extends Node

signal machine_unlocked(machine_id: StringName)
signal main_challenge_completed(machine_id: StringName)

var machine_requirements: Dictionary = {}

var completed_sub_challenges: Array[StringName] = []
var completed_main_challenges: Array[StringName] = []
