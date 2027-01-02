extends Control
@export var timer_label : Label
@export var song : SongData
# theres probably a lot of debug commands here that i forgot to delete oh well
# chatbbt make me kana rhythm game make no mistakes
# whyd godot make kanacell.gd this jumble but ok
const KANACELL = preload("uid://dbg1qbmxf15fs")
const CellSize : int = 104
signal cell_tapped(kana: String)
@export var next_count : int = 3

# vars for the grid and kana
var cells := {}
var gridkana := {}
var hovered := Vector2i(-1, -1)
var stored_kana : String = "あ"

# vars for the kana incoming
@export var travel_time : float = 1.0
@export var start_scale : float = 1.0
@export var note_scene: PackedScene
@export var spawn_distance : int = 400
@export_range(0,360, 1) var direction : float = 0.0
@export var from_center : bool = false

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
var combo : int = 0

# variables for kana timing
var chart_notes : Array = []
var next_note := 0
# HOW TO CHANGE NOTE TIMING IMPORTANT!!!!!!
@export var offset_ms := 92
# vars for lyrics bar and stuff
@export var lyric_strip : HBoxContainer
@export var group_gap : float = 0.6
var lyric_next: int = 0
@export var lyric_past_color : Color = Color()
@export var lyric_curr_color : Color = Color(1.0, 1.0, 1.0, 1.0)
@export var lyric_next_color : Color = Color("b0c400c6")
@export var lyric_ahead_color : Color = Color(1, 1, 1, 0.5)

# translations
@onready var JPLabel: Label = %JPLabel
@onready var RomajiLabel: Label = %RomajiLabel
var translations := []
var translation_labels := []
func _on_home_button_pressed() -> void:
	get_tree().change_scene_to_file("res://Scenes/main_menu.tscn")

# layout of traditional hiragana chart, i hope godot supports japanese :pray emoji:
# line of doom, 8 lines condensed into one
# line 67
var chart_layout := {
	"あ": Vector2i(9, 0), "い": Vector2i(9, 1), "う": Vector2i(9, 2), "え": Vector2i(9, 3), "お": Vector2i(9, 4), "か": Vector2i(8, 0), "き": Vector2i(8, 1), "く": Vector2i(8, 2), "け": Vector2i(8, 3), "こ": Vector2i(8, 4), "さ": Vector2i(7, 0), "し": Vector2i(7, 1), "す": Vector2i(7, 2), "せ": Vector2i(7, 3), "そ": Vector2i(7, 4), "た": Vector2i(6, 0), "ち": Vector2i(6, 1), "つ": Vector2i(6, 2), "て": Vector2i(6, 3), "と": Vector2i(6, 4), "な": Vector2i(5, 0), "に": Vector2i(5, 1), "ぬ": Vector2i(5, 2), "ね": Vector2i(5, 3), "の": Vector2i(5, 4), "は": Vector2i(4, 0), "ひ": Vector2i(4, 1), "ふ": Vector2i(4, 2), "へ": Vector2i(4, 3), "ほ": Vector2i(4, 4), "ま": Vector2i(3, 0), "み": Vector2i(3, 1), "む": Vector2i(3, 2), "め": Vector2i(3, 3), "も": Vector2i(3, 4), "や": Vector2i(2, 0), "ゆ": Vector2i(2, 2), "よ": Vector2i(2, 4), "ら": Vector2i(1, 0), "り": Vector2i(1, 1), "る": Vector2i(1, 2), "れ": Vector2i(1, 3), "ろ": Vector2i(1, 4), "わ": Vector2i(0, 1), "ん": Vector2i(0, 2), "を": Vector2i(0, 3)
}

# big ahh function makes the grid outline and kana positions
# it also does a bunch of other stuff i lowk dont know 
func _ready() -> void:
	if SongPick.song:
		song = SongPick.song
	$CanvasLayer3/SongDetail.text = song.title + " - " + song.artist
	$TextureRect.texture = song.cover_image
	Kanatranslations.lyric_style_changed.connect(lyric_options)
	group_gap = song.group_gap
	next_count = song.next_count
#	aasdasdasdasd
	var max_x : int = 0
	var max_y : int = 0
#	making the grid
	for kana in chart_layout:
		var loop: Vector2i = chart_layout[kana]
		var cell: KanaCell = KANACELL.instantiate()
		cell.setup(kana, loop)
		cell.position = cell_to_pos(loop)
		$Cells.add_child(cell)
		cells[kana] = cell
		gridkana[loop] = kana
		max_x = maxi(max_x, loop.x)
		max_y = maxi(max_y, loop.y)
	size = Vector2(max_x + 1, max_y + 1) * CellSize
#	gives each cell a kana
	for cell in $Cells.get_children():
		cells[cell.kana] = cell
	$AnimationPlayer.animation_started.connect(load_chart)
	$AnimationPlayer.play(song.animation_name)
	if $AnimationPlayer.is_playing():
		load_chart($AnimationPlayer.current_animation)
	if score_label:
		score_label.text = "Score: 0"
	print("score label: ", score_label, " text: ", score_label.text if score_label	 else "none")
	
# transforms the vector 2 cords from chart layout to pixels
func cell_to_pos(loop: Vector2i) -> Vector2:
	return Vector2(loop) * CellSize
	 
# opposite of cell to poss who wouldve guessed
func pos_to_cell(local: Vector2) -> Vector2i:
	return Vector2i(floor(local.x / CellSize), floor(local.y / CellSize))

# sets the cell state
func set_cell_state(kana: String, s: KanaCell.State) -> void:
	kana = translate_kana(kana)
	if cells.has(kana):
		cells[kana].state = s

# controls all the kana appearance and kanas moving and stuff
# yea its pretty important
func _process(delta: float) -> void:
	update_lyrics()
	update_colors()
	update_cell_color()
	check_misses()
	spawn_next()
	hold_track(delta)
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

# debug function for timing and testing kana
func _input(event: InputEvent) -> void:
#	j for ccurent time, use for timing kana currectly
	if event.is_action_pressed("timing"):
		print("Tap timed at: ", "%.4f" % $AnimationPlayer.current_animation_position)
	if event.is_action_released("tap"):
		release_hold()
	if event.is_action_pressed("tap"):
		var anything := pos_to_cell(get_local_mouse_position())
		if gridkana.has(anything):
			judge_tap(gridkana[anything])
			cell_tapped.emit(gridkana[anything])
#	debug command, i think its Q i forgot. i dont think it works anymore
	elif event.is_action_pressed("test"):
		incoming("あ", direction, travel_time, false, 1.5)
		
# something and anything are good variable names right?

# functino for the next kanas coming into the kana and a bunch of other stuff
# sorry for not organizing this gl
@warning_ignore("shadowed_variable")
func incoming(kana: String, dir: float, duration: float, from_center: bool = false, hold: float = 0.0, end_kana: String = "") -> void:
#	debug for holding
	print("hold = ", hold)
	kana = kana.strip_edges()
	end_kana = end_kana.strip_edges()
	if end_kana == "":
		end_kana = kana
		
	var line : Line2D = null
	if end_kana != kana:
#		makes the line from current kana to next kana
		line = Line2D.new()
		line.add_point(cell_center(kana))
		line.add_point(cell_center(end_kana))
		line.width = 8
		line.default_color = Color.WHITE
		add_child(line)
		
	if not cells.has(translate_kana(kana)):
		push_error("No cell for kana: " + kana)
		return
	var note = note_scene.instantiate()
	add_child(note)
#	math for making the incoming kana angled stuff
	note.text = translate_kana(kana)
	note.reset_size()
	var half : Vector2 = note.size / 2
	note.pivot_offset = half 
#	calculates the cord of the kana incomding 
	var target : Vector2 = cell_center(kana) - half
	note.scale = Vector2.ONE * start_scale
#	used to check if the calculations are right
	var angle = deg_to_rad(dir)
	var offset = Vector2(cos(angle), sin(angle)) * spawn_distance
	print("direction ", direction, " -> offset ", offset)
	if from_center:   
		note.position = target
	else:
		note.position = target + offset
	var something = window_factor()
#						<<<<<<<<<<<<<<<<<<	active notes dicitonary
	active_notes.append({
		"kana": kana,
		"node": note,
		"hit_time": now() + duration,
		"perfect": perfect_ms * something / 1000,
		"great": great_ms * something / 1000,
		"ok": ok_ms * something / 1000,
		"miss": miss_ms * something / 1000,
		
		"hold": hold,
		"end_time": now() + duration + hold,
		"end_kana": end_kana,
		"holding": false,
		"press_points": 0,
		"on_time": 0.0,
		"line": line
	})
#	tween is tweening
	var tween = note.create_tween().set_parallel(true)
	var nothing := start_scale
	tween.tween_property(note, "position", target, duration)
	tween.tween_method(func(t: float): note.scale = Vector2.ONE * pow(nothing, 1.0 - t), 0.0, 1.0, duration)
	if hold <= 0.0:
		tween.chain().tween_callback(note.queue_free)
	
func now() -> float:
	return Time.get_ticks_msec() / 1000.0

# ngl i lowk used the big claude to help on this function cuz ts was complicated
func window_factor() -> float:
	var ref_speed = (REF_SPAWN_DISTANCE + (REF_START_CYCLE - 1) * CellSize / 2) / REF_TRAVEL_TIME
	var speed = (spawn_distance + (start_scale - 1) * CellSize / 2) / travel_time
	return clampf(ref_speed / speed, 0.5, 2)
# my best to explain it
# so a note gets put in the active_notes list cuz of active_notes.append, then when it asks for scoring 
# it calls window factor which calculates how close the user hit the kana based on the hit time
# then it like it returns the score or smth idrk

# functino used for keys in the animation, very tedious but very customizable
func beat(_kana: String, _dir: float, _from_center: bool = false, _hold: float = 0.0, _end_kana: String = "") -> void:
	pass

# saves the notes from animation player onto an array so spawn_next can 
# line up the animation correctly
# before scale speed and starting offset would make the kana arrive at a 
# different time than keyed so these 2 functions get rid of that
func load_chart(_animation: StringName) -> void:
	var something : Animation = song.chart
	chart_notes.clear()
	translations.clear()
	translation_labels.clear()
	next_note = 0
	lyric_next = 0
	combo = 0
	for track in something.get_track_count():
		if something.track_get_type(track) != Animation.TYPE_METHOD:
			continue
		for k in something.track_get_key_count(track):
			if something.method_track_get_name(track, k) == "translations":
				translations.append({
					"time": something.track_get_key_time(track, k),
					"text": something.method_track_get_params(track, k)
				})
			if something.method_track_get_name(track, k) != "beat":
				continue
			var args = something.method_track_get_params(track, k)
			chart_notes.append({
				"time": something.track_get_key_time(track, k),
				"kana": args[0],
				"dir": args[1],
				"center": args[2] if args.size() > 2 else false,
				"hold": args[3] if args.size() > 3 else 0.0,
				"end_kana": args[4] if args.size() > 4 else ""
			})
	chart_notes.sort_custom(func(a, b): return a["time"] < b["time"])

	#print(chart_notes)
#	gets the kana in lyric bar
	for child in lyric_strip.get_children():
		child.queue_free()
	for n in chart_notes.size():
		var c = chart_notes[n]
		if n == 0 or n > 0 and c["time"] - chart_notes[n - 1]["time"] > group_gap:
			var spacer := Control.new()
			spacer.custom_minimum_size.x = 40
			lyric_strip.add_child(spacer)
#			makes the translaiton line appear and a child of the kanas so it follows it
			if not translations.is_empty():
				var line = translations.pop_front()
				var idk = Label.new()
				idk.add_theme_font_size_override("font_size", 32)
				idk.text = line["text"]
				idk.position = Vector2(40, 100)
				spacer.add_child(idk)
				translation_labels.append(idk)
		
#		lyric bar labels
		var container := VBoxContainer.new()
#		label for main lyric bar
		var BigLabel := Label.new()
		BigLabel.add_theme_font_size_override("font_size", 64)
		BigLabel.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		BigLabel.text = c["kana"].strip_edges()
		container.add_child(BigLabel)
#		label for romaji
		var SmallLabel := Label.new()
		SmallLabel.add_theme_font_size_override("font_size", 32)
		SmallLabel.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		container.add_child(SmallLabel)
		
		lyric_strip.add_child(container)
		c["label"] = container
		c["biglabel"] = BigLabel
		c["smalabel"] = SmallLabel
	lyric_options()

# takes travel time into factor and calculates it so the kana arrives on time
func spawn_next() -> void:
	if not $AnimationPlayer.is_playing():
		return
	var pos : float = $AnimationPlayer.current_animation_position
	while next_note < chart_notes.size() and chart_notes[next_note]["time"] - travel_time <= pos:
		var c = chart_notes[next_note]
		incoming(c["kana"], c["dir"], c["time"] - pos, c["center"], c["hold"], c["end_kana"])
		next_note += 1

# shows score and grade
func grade(i: Dictionary, result: String, points: int) -> void:
#	debug for results
	print("%s %s score: %d" % [i["kana"], result, score + points])
	active_notes.erase(i)
	if is_instance_valid(i["node"]):
		i["node"].queue_free()
	if is_instance_valid(i.get("line")):
		i["line"].queue_free()
	if result == "Miss" or result == "Ok":
		combo = 0
	elif result == "Perfect" or result == "Great":
		combo += 1
		
#	the entire combo code
	if combo > 0:
		var combo_text := Label.new()
		combo_text.text = str(combo)
		add_child(combo_text)
		combo_text.add_theme_font_size_override("font_size", 64)
		var tung : Vector2 = cell_center(i["end_kana"])
		@warning_ignore("integer_division")
		tung = tung - Vector2(0, CellSize / 2)
		var tungtung : Vector2 = combo_text.get_combined_minimum_size() / 2
		var tungtungtung = combo_text.create_tween().set_parallel(true)
		combo_text.position = tung - tungtung
		tungtungtung.tween_property(combo_text, "position", combo_text.position - Vector2(0, 50), 0.5)
		tungtungtung.tween_property(combo_text, "modulate:a", 0.0, 0.5)
		tungtungtung.chain().tween_callback(combo_text.queue_free)
	
	score += points
	if score_label:
		score_label.text = "Score: %d\n%s" % [score, result]
	judge.emit(result, points)
	#print(combo)

# judges da tap and returns score
func judge_tap(kana: String) -> void:
	var t = now()
	for i in active_notes:
		if translate_kana(i["kana"]) != kana or i["holding"]:
			continue
		var diff : float = t - i["hit_time"] - offset_ms / 1000.0
		var timing = absf(diff)
		var result : String
		var points : int
#		add more zeros so the user feels better about themselves
		if timing <= i["perfect"]:
			result = "Perfect"
			points = 300
		elif timing <= i["great"]:
			result = "Great"
			points = 100
		elif timing <= i["ok"]:
			result = "Ok"
			points = 50
		elif diff < 0 and timing <= i["miss"]:
			result = "Miss"
			points = 0
		else:
			continue
#		if hold is set to 0 then no hold, 1 for hold
#		this one grades hold notes
		if i["hold"] > 0 and result != "Miss":
			i["holding"] = true
			i["press_points"] = points
			score += points
			if score_label:
				score_label.text = "Score: %d\n%s" % [score, result]
#		this one grades normal notes
		else:
			grade(i, result, points)
#		debuggg for timing 
		print("off by ", roundi(diff * 1000), " ms")
		return

func cell_center(kana: String):
	kana = translate_kana(kana)
	return cell_to_pos(chart_layout[kana]) + Vector2(CellSize, CellSize) / 2

# calculates the drag score
func hold_track(delta):
	var something := get_local_mouse_position()
	var anything := now()
	for i in active_notes:
		if not i["holding"]:
			continue
#		gets the value of when the note was hit divided by holding
		var progress := clampf((anything - i["hit_time"]) / i["hold"], 0.0, 1.0)
#		uses progress to score the user's mouse position based on the 
#		trajectory from one kana to another, using lerp (or known as larp)
		var point : Vector2 = cell_center(i["kana"]).lerp(cell_center(i["end_kana"]), progress)
		i["node"].position = point - i["node"].pivot_offset
		if something.distance_to(point) <= CellSize / 2.0:
			i["on_time"] += delta

# imagine judge_tap but for hold/release notes
func release_hold() -> void:
	var t = now()
	for i in active_notes:
		if not i["holding"]:
			continue
		var diff : float = t - i["end_time"] - offset_ms / 1000.0
		var timing = absf(diff)
		var result : String
		var points : int
#		add more zeros so the user feels better about themselves
		if timing <= i["perfect"]:
			result = "Perfect"
			points = 300
		elif timing <= i["great"]:
			result = "Great"
			points = 100
		elif timing <= i["ok"]:
			result = "Ok"
			points = 50
		else:
			result = "Miss"
			points = 0
#		debuggg for timing 
		print("release by ", roundi(diff * 1000), " ms")
		finish_hold(i, result, points)
		return

func finish_hold(i: Dictionary, release_result: String, release_points: int) -> void:
	var something := clampf(i["on_time"] / i["hold"], 0.0, 1.0)
	var drag_points := roundi(something * 300)
	print("on target ", roundi(something * 100), "%")
	grade(i, release_result, drag_points + release_points)

# i think this function checks misses
func check_misses():
	var something = now()
	for i in active_notes.duplicate():
		if i["holding"]:
			if something - i["end_time"] - offset_ms / 1000.0 > i["ok"]:
				
				finish_hold(i, "Perfect", 300)
			continue
		if something -i["hit_time"] - offset_ms / 1000.0 > i["ok"]:
#			ZERO POINTS FOR MISS >:)
			grade(i, "Miss", 0)
			
func note_colors() -> void:
	for i in active_notes.size():
		var node = active_notes[i]["node"]
		if not is_instance_valid(node):
			continue
		node.modulate = Color.WHITE if i == 0 else Color(0.5, 0.5, 0.5)

# update the states for kanas
# see kanacell.gd for the themes and the themes in file folder
func update_cell_color() -> void:
	var count := 0
	var next := next_note
	for kana in cells:
		set_cell_state(kana, KanaCell.State.IDLE)
	for i in active_notes:
		if count >= next_count:
			break
		set_cell_state(i["kana"], KanaCell.State.NEXT)
		set_cell_state(i["end_kana"], KanaCell.State.NEXT)
		count += 1
	while count < next_count and next < chart_notes.size():
		var cn = chart_notes[next]
		set_cell_state(cn["kana"].strip_edges(), KanaCell.State.NEXT)
		set_cell_state(cn["end_kana"].strip_edges(), KanaCell.State.NEXT)
		count += 1
		next += 1
	if gridkana.has(hovered):
		set_cell_state(gridkana[hovered], KanaCell.State.NOW)

# gets the current note
func current_index() -> int:
	if chart_notes.is_empty():
		return 0
	var something := next_note
	if not active_notes.is_empty():
		var first: int = active_notes[0].get("index", -1)
		if first != -1:
			something = first
	return mini(something, chart_notes.size() - 1)

# makes the lyrics bar
func update_lyrics() -> void:
#	vars
	if chart_notes.is_empty() or lyric_strip == null:
		return
	var pos: float = $AnimationPlayer.current_animation_position
#	what this does is basically while there is still a next kana and time left on the song
#	add 1 to the kana counter
	while lyric_next < chart_notes.size() and chart_notes[lyric_next]["time"] <= pos:
		lyric_next += 1
	var index = mini(lyric_next, chart_notes.size() - 1)
	var curr = chart_notes[index]
	var variable := label_center(curr["label"])
#	if there are kana and the song isnt over move the bar
	if index > 0 and lyric_next < chart_notes.size():
		var prev = chart_notes[index - 1] 
		var curr_time: float = curr["time"]
		var start: float = prev["time"] + prev["hold"]
		start = maxf(start, curr_time - group_gap)
		var progress: float = 1.0
		if curr_time > start:
			progress = clampf((pos - start) / (curr_time - start), 0.0, 1.0)
#			larp
		variable = lerpf(label_center(prev["label"]), variable, progress)
	var anything: float = lyric_strip.get_parent().size.x / 3
	lyric_strip.position.x = anything - variable

# updating the lyric bar translations
func lyric_options() -> void:
	for i in chart_notes.size():
		var BigLabel = chart_notes[i]["biglabel"]
		var SmallLabel = chart_notes[i]["smalabel"]
		if not is_instance_valid(BigLabel) or not is_instance_valid(SmallLabel):
			continue
		var kana = chart_notes[i]["kana"].strip_edges()
		match Kanatranslations.lyric_style:
			Kanatranslations.LyricStyle.HIRAGANA:
				BigLabel.visible = true
				BigLabel.text = kana
				SmallLabel.visible = false
			Kanatranslations.LyricStyle.ROMAJI:
				BigLabel.visible = true
				SmallLabel.visible = false
				BigLabel.text = Kanatranslations.ROMAJITRANSLATION[kana]
			Kanatranslations.LyricStyle.BOTH:
				BigLabel.visible = true
				SmallLabel.visible = true
				BigLabel.text = kana
				SmallLabel.text = Kanatranslations.ROMAJITRANSLATION[kana]

# updates the colors for the lyric bar kana
func update_colors() -> void:
	if chart_notes.is_empty() or lyric_strip == null:
		return
	var index := mini(lyric_next, chart_notes.size() - 1)
	for n in chart_notes.size():
		var label = chart_notes[n]["label"]
		if not is_instance_valid(label):
			continue
		var color : Color
		if n < index:
			color = lyric_past_color
		elif n == index:
			color = lyric_curr_color
		elif n <= index + next_count:
			color = lyric_next_color
		else:
			color = lyric_ahead_color
		label.modulate = color

func label_center(label: Control) -> float:
	if not is_instance_valid(label):
		return 0.0
	return label.position.x + label.size.x / 2

func translate_kana(kana: String) -> String:
	const FROM := "がぎぐげござじずぜぞだぢづでどばびぶべぼぱぴぷぺぽぁぃぅぇぉゃゅょ"
	const TO := "かきくけこさしすせそたちつてとはひふへほはひふへほあいうえおやゆよ"
	var i := FROM.find(kana)
	return TO[i] if i != -1 else kana

func translation(text: String) -> void:
	pass
	
#func _input(event: InputEvent) -> void:
	#if event.is_action_pressed("test"):
		#incoming("あ")
