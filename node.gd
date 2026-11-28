extends Node

# takes the signal from parent chart and prints
func _ready() -> void:
	$Chart.cell_tapped.connect(func(anything): print("tapped ", anything))
