
@tool
extends EditorPlugin
#extends "res://addons/auto_expand/auto_expand.gd"


func _enter_tree() -> void:
	EditorInterface.get_selection().selection_changed.connect(_on_selection_changed)

func _exit_tree() -> void:
	if EditorInterface.get_selection().selection_changed.is_connected(_on_selection_changed):
		EditorInterface.get_selection().selection_changed.disconnect(_on_selection_changed)

func _on_selection_changed() -> void:
	# Wait one frame for the Inspector to populate the newly selected node
	await get_tree().process_frame
	EditorInterface.get_inspector().expand_all_folding()
