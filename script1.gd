extends Node2D

const LANES := 4
const LANE_W := 100.0
const HIT_Y := 600.0
const SCROLL_SPEED := 500.0   # pixels per second
const PERFECT_WINDOW := 0.05  # seconds
const GOOD_WINDOW := 0.12
const KEYS := [KEY_D, KEY_F, KEY_J, KEY_K]

var notes: Array = []         # each: {time, lane, done}
var start_usec := 0
var combo := 0
var score := 0
var judgement := ""
var left_x := 0.0

func _ready() -> void:
	left_x = (get_viewport_rect().size.x - LANES * LANE_W) / 2.0
	# Fake chart: a note every 0.5s, cycling through lanes
	for i in 40:
		notes.append({"time": 2.0 + i * 0.5, "lane": i % LANES, "done": false})
	start_usec = Time.get_ticks_usec()

func song_time() -> float:
	return (Time.get_ticks_usec() - start_usec) / 1_000_000.0

func _process(_delta: float) -> void:
	var t := song_time()
	for n in notes:
		if not n.done and t - n.time > GOOD_WINDOW:
			n.done = true
			combo = 0
			judgement = "MISS"
	queue_redraw()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		var lane := KEYS.find(event.keycode)
		if lane != -1:
			try_hit(lane)

func try_hit(lane: int) -> void:
	var t := song_time()
	var best = null
	var best_diff := GOOD_WINDOW
	for n in notes:
		if n.done or n.lane != lane:
			continue
		var diff: float = abs(n.time - t)
		if diff <= best_diff:
			best = n
			best_diff = diff
	if best != null:
		best.done = true
		combo += 1
		if best_diff <= PERFECT_WINDOW:
			score += 100
			judgement = "PERFECT"
		else:
			score += 50
			judgement = "GOOD"

func _draw() -> void:
	var t := song_time()
	# lanes
	for i in LANES:
		draw_rect(Rect2(left_x + i * LANE_W, 0, LANE_W - 2, HIT_Y + 40), Color(0.15, 0.15, 0.2))
	# hit line
	draw_line(Vector2(left_x, HIT_Y), Vector2(left_x + LANES * LANE_W, HIT_Y), Color.WHITE, 4)
	# notes
	for n in notes:
		if n.done:
			continue
		var y: float = HIT_Y - (n.time - t) * SCROLL_SPEED
		if y > -30 and y < HIT_Y + 60:
			draw_rect(Rect2(left_x + n.lane * LANE_W + 5, y - 10, LANE_W - 12, 20), Color.CYAN)
	# UI
	var font := ThemeDB.fallback_font
	draw_string(font, Vector2(20, 40), "Score: %d" % score, HORIZONTAL_ALIGNMENT_LEFT, -1, 28)
	draw_string(font, Vector2(20, 80), "Combo: %d" % combo, HORIZONTAL_ALIGNMENT_LEFT, -1, 28)
	draw_string(font, Vector2(left_x, HIT_Y + 100), judgement, HORIZONTAL_ALIGNMENT_LEFT, -1, 36)
