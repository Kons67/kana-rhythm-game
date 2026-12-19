extends Control
class_name KanaCell

enum State { IDLE, NEXT, NOW }

# the beginning of the end
var kana: String = ""
var grid_position = Vector2i.ZERO
var state: State = State.IDLE:
	set(value):
		state = value
		match state:
			State.IDLE:
				theme = idle
			State.NOW:
				theme = now
			State.NEXT:
				theme = next
		refresh()

# all i put in themes are text changing colors and stuff
@export var idle: Theme
@export var next: Theme
@export var now: Theme

@onready var MainLabel := %MainLabel
@onready var SmallLabel := %SmallLabel

func setup(k: String, pos: Vector2i):
	kana = k
	grid_position = pos
	refresh()
	set_state(State.IDLE)

# changes the visiblity of labels based on translation settings
# i wonder how many more lines will be added to this file as i keep making settings
func refresh() -> void:
	match Kanatranslations.kana_style:
		Kanatranslations.KanaStyle.HIRAGANA:
			%MainLabel.visible = true
			%SmallLabel.visible = false
			%MainLabel.text = kana
		Kanatranslations.KanaStyle.ROMAJI:
			%MainLabel.visible = true
			%SmallLabel.visible = false
			%MainLabel.text = Kanatranslations.ROMAJITRANSLATION[kana]
		Kanatranslations.KanaStyle.BOTH:
			%MainLabel.visible = true
			%SmallLabel.visible = state != State.NEXT
			%MainLabel.text = kana
			%SmallLabel.text = Kanatranslations.ROMAJITRANSLATION[kana]

func _ready() -> void:
	Kanatranslations.kana_style_changed.connect(refresh)

# change later for like looks
# fixed
func set_state(s: State):
	state = s
	if s == State.IDLE:
		self.theme = idle
	elif s == State.NEXT:
		self.theme = next
	elif s == State.NOW:
		self.theme = now
		
