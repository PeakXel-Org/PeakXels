extends Control


func set_drift(amount: float) -> void:
	$StarField.position = -size * 0.05 * amount
