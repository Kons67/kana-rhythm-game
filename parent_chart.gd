extends Control

@export var timer_label : Label
# chatbbt make me kana rhythm game make no mistakes
# whyd godot make kanacell.gd this jumble but ok
const KANACELL = preload("uid://dbg1qbmxf15fs")
const CellSize : int = 104
signal cell_tapped(kana: String)

# vars for the grid and kana
var cells := {}
var gridkana := {}
var hovered := Vector2i(-1, -1)
var stored_kana : String = "あ"

# vars for the kana incoming
@export var travel_time : float = 1.0
@export var start_scale : float = 3.0
@export var note_scene: PackedScene
@export var spawn_distance : int = 400
@export_range(0,360, 1) var direction : float = 0

# vars for the scoring system
signal judge(result: String, points: int)
# change the scoring systems for future
@export var perfect_ms : float = 50
@export var great_ms : float = 100
@export var ok_ms : float = 150
@export var miss_ms : float = 250
@export var score_label : Label
# what the variables are basing on
const REF_TRAVEL_TIME : float = 1
const REF_START_CYCLE : float = 3
const REF_SPAWN_DISTANCE : float = 400
# notes and score and shit
var active_notes : Array = []
var score : int = 0

# T = top, R = right, B = bottom, L = left
#enum Direction { TL, T, TR, L, R, BL, B, BR }
# 
# land of lost code :o
#
## second one line of doom
#const DIR_VECTORS = { Direction.T: Vector2(0, -1), Direction.TR: Vector2(1, -1), Direction.R: Vector2(1, 0), Direction.BR: Vector2(1, 1), Direction.BL: Vector2(-1, 1), Direction.L: Vector2(-1, 0), Direction.TL: Vector2(-1, -1) }

# layout of traditional hiragana chart, i hope godot supports japanese :pray emoji:
# i could make the one line of doom
# later me is gonna have a fun time translating this 
# will internationalization work?
var chart_layout := {
	"あ": Vector2i(9, 0), "い": Vector2i(9, 1), "う": Vector2i(9, 2), "え": Vector2i(9, 3), "お": Vector2i(9, 4), "か": Vector2i(8, 0), "き": Vector2i(8, 1), "く": Vector2i(8, 2), "け": Vector2i(8, 3), "こ": Vector2i(8, 4), "さ": Vector2i(7, 0), "し": Vector2i(7, 1), "す": Vector2i(7, 2), "せ": Vector2i(7, 3), "そ": Vector2i(7, 4), "た": Vector2i(6, 0), "ち": Vector2i(6, 1), "つ": Vector2i(6, 2), "て": Vector2i(6, 3), "と": Vector2i(6, 4), "な": Vector2i(5, 0), "に": Vector2i(5, 1), "ぬ": Vector2i(5, 2), "ね": Vector2i(5, 3), "の": Vector2i(5, 4), "は": Vector2i(4, 0), "ひ": Vector2i(4, 1), "ふ": Vector2i(4, 2), "へ": Vector2i(4, 3), "ほ": Vector2i(4, 4), "ま": Vector2i(3, 0), "み": Vector2i(3, 1), "む": Vector2i(3, 2), "め": Vector2i(3, 3), "も": Vector2i(3, 4), "や": Vector2i(2, 0), "ゆ": Vector2i(2, 2), "よ": Vector2i(2, 4), "ら": Vector2i(1, 0), "り": Vector2i(1, 1), "る": Vector2i(1, 2), "れ": Vector2i(1, 3), "ろ": Vector2i(1, 4), "わ": Vector2i(0, 1), "ん": Vector2i(0, 2), "を": Vector2i(0, 3)
}

# big ahh function makes the grid
func _ready() -> void:
	var max_x : int = 0
	var max_y : int = 0
	for kana in chart_layout:
		var loop: Vector2i = chart_layout[kana]
		var cell: KanaCell = KANACELL.instantiate()
		cell.setup(kana, loop)
		cell.position = cell_to_pos(loop)
		$Cells.add_child(cell)
		cells[kana] = cell
		gridkana[loop] = kana
		max_x = maxi(max_x, loop.x)
# line 67
		max_y = maxi(max_y, loop.y)
	size = Vector2(max_x + 1, max_y + 1) * CellSize
#	gives each cell a kana
	for cell in $Cells.get_children():
		cells[cell.kana] = cell

# transforms the vector 2 cords from chart layout to pixels
func cell_to_pos(loop: Vector2i) -> Vector2:
	return Vector2(loop) * CellSize
	 
# opposite of cell to poss who wouldve guessed
func pos_to_cell(local: Vector2) -> Vector2i:
	return Vector2i(floor(local.x / CellSize), floor(local.y / CellSize))

# sets the cell state
func set_cell_state(kana: String, s: KanaCell.State) -> void:
	if cells.has(kana):
		cells[kana].state = s

# el test func, checks if mouse is hovering over a cell and changes the state
func _process(_delta: float) -> void:
	check_misses()
#	debug for timer
	if timer_label:
		timer_label.text = "%.2f s" % $AnimationPlayer.current_animation_position
	var something := pos_to_cell(get_local_mouse_position())
	if something == hovered:
		return
	if gridkana.has(hovered):
		set_cell_state(gridkana[hovered], KanaCell.State.IDLE)
	hovered = something
	if gridkana.has(something):
		set_cell_state(gridkana[something], KanaCell.State.NOW)

# if user taps the tap key it emits a signal to node.gd
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("tap"):
		var anything := pos_to_cell(get_local_mouse_position())
		if gridkana.has(anything):
			judge_tap(gridkana[anything])
			cell_tapped.emit(gridkana[anything])
# something and anything are good variable names right?

# functino for the next kanas coming into the kana
func incoming(kana: String, dir: float) -> void:
	var cell: Control = cells[kana]
	kana = kana.strip_edges()
	var note = note_scene.instantiate()
	add_child(note)
	note.text = kana
#	makes the next kana centered
	var half : Vector2 = note.get_combined_minimum_size() / 2
	note.pivot_offset = half
#	calculates the cord of the kana incomding 
	var angle = deg_to_rad(dir)
	var offset = Vector2(cos(angle), sin(angle)) * spawn_distance
	var target = cell.global_position + Vector2(CellSize, CellSize) / 2 - half
	note.global_position = target + offset
	note.scale = Vector2.ONE * start_scale
#	used to check if the calculations are right
	print("direction ", direction, " -> offset ", offset)
	
	var something = window_factor()
	active_notes.append({
		"kana": kana,
		"node": note,
		"hit_time": now() + travel_time,
		"perfect": perfect_ms * something / 1000,
		"great": great_ms * something / 1000,
		"ok": ok_ms * something / 1000,
		"miss": miss_ms * something / 1000
	})
#	tween is tweening
	var tween = create_tween().set_parallel(true)
	tween.tween_property(note, "global_position", target, travel_time)
	tween.tween_property(note, "scale", Vector2.ONE, travel_time)
	tween.chain().tween_callback(note.queue_free)
	
func now() -> float:
	return Time.get_ticks_msec() / 1_000_000.0

# ngl i lowk used the big claude to help on this function cuz ts was complicated
func window_factor() -> float:
	var ref_speed = (REF_SPAWN_DISTANCE + (REF_START_CYCLE - 1) * CellSize / 2) / REF_TRAVEL_TIME
	var speed = (spawn_distance + (start_scale - 1) * CellSize / 2) / travel_time
	return clampf(ref_speed / speed, 0.5, 2)
# my best to explain it
# so a note gets put in the active_notes list cuz of active_notes.append, then when it asks for scoring 
# it calls window factor which calculates how close the user hit the kana based on the hit time
# then it like it returns the score or smth idrk

# shows score and grade
func grade(i: Dictionary, result: String, points: int) -> void:
#	debug for results
	print("%s %s score: %d" % [i["kana"], result, score + points])
	active_notes.erase(i)
	if is_instance_valid(i["node"]):
		i["node"].queue_free()
	score += points
	if score_label:
		score_label.text = "Score: %d\n%s" % [score, result]
	judge.emit(result, points)

# judges da tap and returns score
func judge_tap(kana: String) -> void:
	var t = now()
	for i in active_notes:
		if i["kana"] != kana:
			continue
		var diff : float = t - i["hit_time"]
		var timing = absf(diff)
#		add more zeros so the user feels better about themselves
		if timing <= i["perfect"]:
			grade(i, "Perfect", 300)
		elif timing <= i["great"]:
			grade(i, "Great", 100)
		elif timing <= i["ok"]:
			grade(i, "Good", 50)
		elif diff < 0 and timing <= i["miss"]:
			grade(i, "Miss", 0)
		else:
			continue
#		debuggg for timing 
		print("off by ", roundi(diff * 1000), " ms")
		
# i think this function checks misses
func check_misses() -> void:
	var something = now()
	for i in active_notes.duplicate():
		if something -i["hit_time"] > i["ok"]:
#			ZERO POINTS FOR MISS >:)
			grade(i, "Miss", 0)
			
#func _input(event: InputEvent) -> void:
	#if event.is_action_pressed("test"):
		#incoming("あ")
