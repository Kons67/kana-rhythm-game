extends Control

# popup menu buttons
@onready var bgdim: ColorRect = %BackgroundDim
@onready var menu: PanelContainer = %PopupMenu
@onready var title: Label = %Title
@onready var desc: Label = %Description
@onready var done: Button = %DoneButton

# button...
@onready var combo: Button = %FullComboButton
@onready var hid: Button = %HiddenButton
@onready var mirror: Button = %MirrorButton
@onready var hardcore: Button = %HardcoreButton
@onready var rotate: Button = %ChartRotateButton
@onready var best: Button = %BestCursorButton
@onready var random: Button = %RandomCursorButton
@onready var secret: Button = %SecretButton
@onready var options: HFlowContainer = %Options

const POPUPS := {
	"combo": {"title": "Full Clear Celly", "desc": "Fun little effects when you full clear", "options": ["Off", "Confetti", "Taiyaki!!!"]},
	"hidden": {"title": "Hidden Mode", "desc": "Hides the next notes instead of showing like osu", "options": ["Off", "On"]},
	"mirror": {"title": "Mirror Chart", "desc": "Flips the chart vertically, recommended not to do lmao", "options": ["Off", "On"]},
	"hardcore": {"title": "Hardcore Mode", "desc": "For the thoughest of gamers out there, hear me out, you get one miss or ok, you die...", "options": ["Off", "On"]},
	"rotate": {"title": "Rotate Chart", "desc": "please dont do this, you know what it does", "options": ["Off", "Slow", "Fast", "..."]},
	"best": {"title": "Best Cursor", "desc": "So yk how racing games have a ghost of your best lap time, this shows the best cursor tracking you had", "options": ["Off", "On"]},
	"random": {"title": "Random Cursor", "desc": "Surprise yourself! (there may be a taiyaki)", "options": ["Reset", "Suprise!"]},
#	for a later time after i finish these
	"secret": {"title": "Secret", "desc": "A secret??? (hint: taiyaki)", "options": ["coming soon"]}
}


@onready var buttons := {
	combo: "combo",
	hid: "hidden",
	mirror: "mirror",
	hardcore: "hardcore",
	rotate: "rotate",
	best: "best",
	random: "random",
	secret: "secret"
	}

func _ready() -> void:
	menu.visible = false
	bgdim.visible = false
	done.pressed.connect(close_popup)
	for button in buttons:
		button.pressed.connect(open_popup.bind(buttons[button]))

func close_popup() -> void:
	menu.visible = false
	bgdim.visible = false

func open_popup(id: String) -> void:
	for child in options.get_children():
		options.remove_child(child)
		child.queue_free()
	var data = POPUPS[id]
	var group := ButtonGroup.new()
	var curr = something.get(id, data["options"][0])
	title.text = data["title"]
	desc.text = data["desc"]
	for option in data["options"]:
		var button := Button.new()
		button.text = option
		button.toggle_mode = true
		button.button_group = group
		button.button_pressed = (option == curr)
		options.add_child(button)
		button.pressed.connect(choose.bind(id, option))
	menu.visible = true
	bgdim.visible = true

var something := {}
func choose(id: String, choice: String) -> void:
	something[id] = choice


func _on_main_menu_pressed() -> void:
	get_tree().change_scene_to_file("res://Scenes/main_menu.tscn")

func _on_settings_pressed() -> void:
	get_tree().change_scene_to_file("res://Scenes/settings_menu.tscn")

func _on_levels_pressed() -> void:
	get_tree().change_scene_to_file("res://Scenes/level_select.tscn")
