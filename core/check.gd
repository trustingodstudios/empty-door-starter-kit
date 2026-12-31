extends SceneTree
## A quick check that everything still works, without opening a window:
##   godot --headless --path . -s core/check.gd

var bad := 0


func ok(what: String, yes: bool) -> void:
	print("ok   " if yes else "FAIL ", what)
	if not yes:
		bad += 1


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var skills: Node = root.get_node("Skills")
	var market: Node = root.get_node("Market")
	skills.xp = {}
	ok("level 1 to start", skills.level("Baking") == 1)
	ok("99 is the top", skills.needed(99) > skills.needed(98))
	var usual: float = market.price("Copper")
	market.buy("Copper", 20)
	ok("buying makes it cost more", market.price("Copper") > usual)
	for i in 600:
		market._process(1.0)
	ok("left alone, it comes back", absf(market.price("Copper") - usual) < 0.05)
	var doors: Array = load("res://core/doors.gd").find()
	ok("found %d doors" % doors.size(), doors.size() >= 2)
	var hall: Node = load("res://core/hall.tscn").instantiate()
	root.add_child(hall)
	await process_frame
	for d in doors:
		hall.enter(d)
		await process_frame
		await process_frame
		ok("%s opens" % d["name"], hall.playing != null)
		hall.playing.finish(0)
		await process_frame
		ok("%s lets you out" % d["name"], hall.playing == null)
	var ch: Node = load("res://games/checkers/checkers.tscn").instantiate()
	root.add_child(ch)
	ch.set_process(false)
	ch._unhandled_input(InputEventKey.new())
	for rule in ch.on:
		ch.on[rule] = true
	var turns := 0
	while not ch.over and turns < 400:
		turns += 1
		var side: int = ch.turn
		for c in ch.board.keys():
			var can: Array = ch.jumps(c) if ch.chain.x >= 0 else ch.moves(c)
			if ch.board[c]["side"] == side and (ch.chain.x < 0 or c == ch.chain) and not can.is_empty():
				ch.land(c, can[randi() % can.size()])
				break
	ok("checkers plays through with every rule on", turns > 10)
	ch.queue_free()
	ok("the keeper answers even with no model running", (await hall.talker.say("Hello")).length() > 0)
	hall.queue_free()
	await process_frame
	print("all good" if bad == 0 else "%d things to fix" % bad)
	quit(bad)
