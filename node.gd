extends Node

func _ready() -> void:
	$Chart.cell_tapped.connect(func(anything): print("tapped ", anything))
