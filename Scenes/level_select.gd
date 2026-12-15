extends Control




func _on_young_level_pressed() -> void:
	get_tree().change_scene_to_file("res://Scenes/parent_chart.tscn")


func _on_main_menu_pressed() -> void:
	get_tree().change_scene_to_file("res://Scenes/main_menu.tscn")
