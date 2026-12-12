extends Control
class_name KanaCell

enum State { IDLE, NEXT, NOW }

var kana = ""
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

# all i put in themes are text changing colors and stuff
@export var idle: Theme
@export var next: Theme
@export var now: Theme

func setup(k: String, pos: Vector2i):
	kana = k
	grid_position = pos
	$Label.text = k
	set_state(State.IDLE)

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
		
