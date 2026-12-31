extends MiniGame
## A whole game in one short file: move a net, catch stars, go home.

const LENGTH := 30.0

var left := LENGTH
var caught := 0
var net := 640.0
var stars: Array[Vector3] = []   # x, y, speed
var wait := 0.0
var board: Node2D


func _ready() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	board = Node2D.new()
	board.draw.connect(_draw_board)
	layer.add_child(board)


func _process(delta: float) -> void:
	left -= delta
	var go := Input.get_axis("ui_left", "ui_right")
	go += float(Input.is_physical_key_pressed(KEY_D)) - float(Input.is_physical_key_pressed(KEY_A))
	net = clampf(net + clampf(go, -1, 1) * 720.0 * delta, 90, 1190)
	wait -= delta
	if wait <= 0.0:
		wait = randf_range(0.25, 0.6)
		stars.append(Vector3(randf_range(80, 1200), -20, randf_range(220, 420)))
	for i in range(stars.size() - 1, -1, -1):
		stars[i].y += stars[i].z * delta
		if stars[i].y > 620 and stars[i].y < 670 and absf(stars[i].x - net) < 85:
			caught += 1
			stars.remove_at(i)
		elif stars[i].y > 740:
			stars.remove_at(i)
	board.queue_redraw()
	if left <= 0.0:
		finish(caught * 5)


func _draw_board() -> void:
	board.draw_rect(Rect2(0, 0, 1280, 720), Color("#070b1a"))
	for s in stars:
		board.draw_circle(Vector2(s.x, s.y), 22, Color(1, 0.85, 0.5, 0.15))
		board.draw_circle(Vector2(s.x, s.y), 9, Color("#ffe6a8"))
	board.draw_arc(Vector2(net, 640), 80, 0, PI, 32, Color("#7fb4ff"), 8, true)
	var font := ThemeDB.fallback_font
	board.draw_string(font, Vector2(40, 60), "Caught %d" % caught, HORIZONTAL_ALIGNMENT_LEFT, -1, 34)
	board.draw_string(font, Vector2(1100, 60), "%d" % ceili(maxf(left, 0)), HORIZONTAL_ALIGNMENT_RIGHT, 140, 34)
