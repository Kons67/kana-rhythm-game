extends Control

func _on_main_menu_pressed() -> void:
	get_tree().change_scene_to_file("res://Scenes/main_menu.tscn")

func _on_hiragana_pressed() -> void:
	Kanatranslations.kana_style = Kanatranslations.KanaStyle.HIRAGANA
	
func _on_romaji_pressed() -> void:
	Kanatranslations.kana_style = Kanatranslations.KanaStyle.ROMAJI
	
func _on_both_pressed() -> void:
	Kanatranslations.kana_style = Kanatranslations.KanaStyle.BOTH
