extends Control


func _on_main_menu_pressed() -> void:
	get_tree().change_scene_to_file("res://Scenes/main_menu.tscn")

# kana style buttons
func _on_hiragana_pressed() -> void:
	Kanatranslations.kana_style = Kanatranslations.KanaStyle.HIRAGANA
	
func _on_romaji_pressed() -> void:
	Kanatranslations.kana_style = Kanatranslations.KanaStyle.ROMAJI
	
func _on_both_pressed() -> void:
	Kanatranslations.kana_style = Kanatranslations.KanaStyle.BOTH

# lyric bar buttons
func _on_lyric_hiragana_pressed() -> void:
	Kanatranslations.lyric_style = Kanatranslations.LyricStyle.HIRAGANA

func _on_lyric_romaji_pressed() -> void:
	Kanatranslations.lyric_style = Kanatranslations.LyricStyle.ROMAJI

func _on_lyric_both_pressed() -> void:
	Kanatranslations.lyric_style = Kanatranslations.LyricStyle.BOTH

func _on_lyric_translation_pressed() -> void:
	Kanatranslations.lyric_style = Kanatranslations.LyricStyle.TRANSLATION


func _on_fun_corner_pressed() -> void:
	get_tree().change_scene_to_file("res://Scenes/fun_menu.tscn")

func _on_levels_pressed() -> void:
	get_tree().change_scene_to_file("res://Scenes/level_select.tscn")
