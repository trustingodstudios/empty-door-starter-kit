extends MiniGame
## Checkers against the computer. You're orange, and you click to move.
##
## The part worth looking at is RULES. Each one is a switch you can flip while
## you play (keys 1 to 4), and the game reads them every time it looks for a move.
## Add a line to the list, use it in moves() or land(), and you've made a new game.

const RULES := {
	"kings_fly": "Kings can slide as far as they want",
	"anyone_back": "Every piece can go backward",
	"fight_back": "Sometimes the piece you take, takes you with it",
	"swap": "When you take a piece, it joins your side",
}
const CELL := 78.0
const CORNER := Vector2(328, 48)
const YOU := 0
const THEM := 1
const COLORS := [Color("#ff9a4a"), Color("#4fb6ff")]

var on := {"kings_fly": false, "anyone_back": false, "fight_back": false, "swap": false}
var board: Dictionary = {}          # Vector2i -> {"side": 0 or 1, "king": bool}
var turn := YOU
var picked := Vector2i(-1, -1)
var chain := Vector2i(-1, -1)       # a piece that still has a jump to finish
var wait := 0.0
var note := "Click a piece, then click where it goes."
var over := false
var view: Node2D


func _ready() -> void:
	for y in 8:
		for x in 8:
			if (x + y) % 2 == 1 and y != 3 and y != 4:
				board[Vector2i(x, y)] = {"side": THEM if y < 3 else YOU, "king": false}
	var layer := CanvasLayer.new()
	add_child(layer)
	view = Node2D.new()
	view.draw.connect(_draw_view)
	layer.add_child(view)


static func inside(c: Vector2i) -> bool:
	return c.x >= 0 and c.x < 8 and c.y >= 0 and c.y < 8


## Everywhere one piece can go. "over" is the piece it jumps, or (-1, -1).
func moves(from: Vector2i) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if not board.has(from):
		return out
	var me: Dictionary = board[from]
	var ahead := -1 if me["side"] == YOU else 1
	for dy: int in [-1, 1]:
		if dy != ahead and not me["king"] and not on["anyone_back"]:
			continue
		for dx: int in [-1, 1]:
			var step := Vector2i(dx, dy)
			var reach := 7 if me["king"] and on["kings_fly"] else 1
			var at := from + step
			while reach > 0 and inside(at) and not board.has(at):
				out.append({"to": at, "over": Vector2i(-1, -1)})
				at += step
				reach -= 1
			if reach > 0 and inside(at) and board[at]["side"] != me["side"]:
				var past := at + step
				if inside(past) and not board.has(past):
					out.append({"to": past, "over": at})
	return out


func jumps(from: Vector2i) -> Array[Dictionary]:
	return moves(from).filter(func(m: Dictionary) -> bool: return m["over"].x >= 0)


## Make a move, and deal with what happens when it lands.
func land(from: Vector2i, move: Dictionary) -> void:
	var me: Dictionary = board[from]
	board.erase(from)
	board[move["to"]] = me
	var took: bool = move["over"].x >= 0
	var lost := false
	if took:
		if on["swap"]:
			board[move["over"]]["side"] = me["side"]
		else:
			board.erase(move["over"])
		if on["fight_back"] and randf() < 0.33:
			board.erase(move["to"])
			lost = true
			note = "It fought back!"
	if not lost and move["to"].y == (0 if me["side"] == YOU else 7):
		me["king"] = true
	chain = Vector2i(-1, -1)
	picked = Vector2i(-1, -1)
	if took and not lost and not jumps(move["to"]).is_empty():
		chain = move["to"]
		picked = chain
	else:
		turn = 1 - turn
	wait = 0.55
	_look_for_the_end()


func _look_for_the_end() -> void:
	var can := false
	for c: Vector2i in board:
		if board[c]["side"] == turn and not moves(c).is_empty():
			can = true
			break
	if can:
		return
	over = true
	var mine := 0
	for c: Vector2i in board:
		mine += int(board[c]["side"] == YOU)
	note = "You win." if turn == THEM else "They got you."
	await get_tree().create_timer(2.0).timeout
	finish(mine * 6 + (60 if turn == THEM else 0))


## The computer isn't clever. It takes a piece when it can, and likes to move up.
func _their_move() -> void:
	var best := {}
	var most := -1.0
	for c: Vector2i in board.keys():
		if board[c]["side"] != THEM or (chain.x >= 0 and c != chain):
			continue
		for m in (jumps(c) if chain.x >= 0 else moves(c)):
			var worth := randf() + (10.0 if m["over"].x >= 0 else 0.0)
			worth += 2.0 if m["to"].y == 7 and not board[c]["king"] else 0.0
			if worth > most:
				most = worth
				best = {"from": c, "move": m}
	if not best.is_empty():
		land(best["from"], best["move"])


func _process(delta: float) -> void:
	wait -= delta
	if turn == THEM and wait <= 0.0 and not over:
		_their_move()
	view.queue_redraw()


func _unhandled_input(event: InputEvent) -> void:
	super(event)
	if over:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		var n: int = event.physical_keycode - KEY_1
		if n >= 0 and n < RULES.size():
			var rule: String = RULES.keys()[n]
			on[rule] = not on[rule]
			note = "%s: %s" % [RULES[rule], "on" if on[rule] else "off"]
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT and turn == YOU:
		var c := Vector2i(((event.position - CORNER) / CELL).floor())
		if board.has(c) and board[c]["side"] == YOU and chain.x < 0:
			picked = c
		elif board.has(picked):
			for m in (jumps(picked) if chain.x >= 0 else moves(picked)):
				if m["to"] == c:
					land(picked, m)
					return


func _draw_view() -> void:
	var font := ThemeDB.fallback_font
	view.draw_rect(Rect2(0, 0, 1280, 720), Color("#0b0f1a"))
	view.draw_rect(Rect2(CORNER - Vector2(12, 12), Vector2.ONE * (CELL * 8 + 24)), Color("#6b4a2c"))
	for y in 8:
		for x in 8:
			view.draw_rect(Rect2(CORNER + Vector2(x, y) * CELL, Vector2.ONE * CELL),
					Color("#efe2c6") if (x + y) % 2 == 0 else Color("#232a4a"))
	if board.has(picked):
		for m in (jumps(picked) if chain.x >= 0 else moves(picked)):
			view.draw_circle(CORNER + (Vector2(m["to"]) + Vector2(0.5, 0.5)) * CELL, 12, Color(1, 0.85, 0.5, 0.7))
	for c: Vector2i in board:
		var at := CORNER + (Vector2(c) + Vector2(0.5, 0.5)) * CELL
		var color: Color = COLORS[board[c]["side"]]
		view.draw_circle(at + Vector2(0, 4), 31, color.darkened(0.55))
		view.draw_circle(at, 31, color)
		view.draw_circle(at, 22, color.darkened(0.2))
		if board[c]["king"]:
			view.draw_circle(at, 11, Color("#ffe9a8"))
		if c == picked:
			view.draw_arc(at, 35, 0, TAU, 40, Color.WHITE, 3, true)
	view.draw_string(font, Vector2(24, 80), "Rules", HORIZONTAL_ALIGNMENT_LEFT, -1, 30)
	for i in RULES.size():
		var rule: String = RULES.keys()[i]
		view.draw_multiline_string(font, Vector2(24, 126 + i * 92), "%d  %s" % [i + 1, RULES[rule]],
				HORIZONTAL_ALIGNMENT_LEFT, 270, 20, -1, Color("#ffd98a") if on[rule] else Color("#6f7890"))
	view.draw_multiline_string(font, Vector2(986, 80), note, HORIZONTAL_ALIGNMENT_LEFT, 270, 24)
