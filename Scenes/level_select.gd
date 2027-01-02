extends Control

func _on_young_level_pressed() -> void:
	SongPick.song = preload("res://songs/younggirl/youmggirla.tres")
	get_tree().change_scene_to_file("res://Scenes/parent_chart.tscn")


func _on_main_menu_pressed() -> void:
	get_tree().change_scene_to_file("res://Scenes/main_menu.tscn")

func _on_escape_prison_pressed() -> void:
	SongPick.song = preload("res://songs/harenuki/harenuki.tres")
	get_tree().change_scene_to_file("res://Scenes/parent_chart.tscn")

func _on_test_pressed() -> void:
	SongPick.song = preload("res://songs/test/test.tres")
	get_tree().change_scene_to_file("res://Scenes/parent_chart.tscn")
