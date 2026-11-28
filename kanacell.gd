extends Control
class_name KanaCell

enum State { IDLE, NEXT, NOW }

var kana = ""
var grid_position = Vector2i.ZERO
var state: State = State.IDLE : set = set_state


func setup(k: String, pos: Vector2i):
	kana = k
	grid_position = pos
	$Label.text = k
	set_state(State.IDLE)

# change later for like looks
func set_state(s: State):
	state = s
	if s == State.IDLE:
		$Background.color = Color.BLACK
	elif s == State.NEXT:
		$Background.color = Color.YELLOW
		modulate.a = 0.5
	elif s == State.NOW:
		$Background.color = Color.WHITE
		modulate.a = 1
