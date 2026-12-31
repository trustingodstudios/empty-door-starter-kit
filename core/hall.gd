extends Node3D
## A hall with a door for every game, and one empty one at the end.
## Everything you see is built here in code, so there is no art to download.

const GAP := 4.6
const SPEED := 6.0
const REACH := 2.4

var player: CharacterBody3D
var camera: Camera3D
var hint: Label
var skills_label: Label
var talk_box: LineEdit
var talker: Talker
var doors: Array[Dictionary] = []
var spots: Array[Dictionary] = []   # {where: Vector3, door: Dictionary, kind: String}
var playing: MiniGame = null
var ui: CanvasLayer
var world: WorldEnvironment


func _ready() -> void:
	doors = Doors.find()
	_build_room()
	_build_player()
	_build_ui()
	Skills.leveled.connect(func(s: String, l: int) -> void: _say("%s is level %d now." % [s, l]))
	_show_skills()


func _build_room() -> void:
	var count := doors.size() + 1
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("#05070c")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("#5a6a8c")
	env.ambient_light_energy = 1.5
	env.glow_enabled = true
	world = WorldEnvironment.new()
	world.environment = env
	add_child(world)

	var wide := maxf(24.0, count * GAP + 12.0)
	_block(Vector3(wide, 0.4, 16), Vector3(0, -0.2, 3), Color("#1c2436"), true)
	_block(Vector3(wide, 7, 0.4), Vector3(0, 3.5, -4.6), Color("#0c1019"), true)

	for i in count:
		var x := (i - (count - 1) / 2.0) * GAP
		var empty := i == doors.size()
		var color: Color = Color("#ffcc66") if empty else doors[i]["color"]
		_build_door(Vector3(x, 0, -4.2), color, "?" if empty else str(doors[i]["name"]), empty)
		spots.append({"where": Vector3(x, 0, -3.4), "kind": "empty" if empty else "door",
				"door": {} if empty else doors[i]})

	# the keeper, who can talk if Ollama is running
	var kx := -wide / 2.0 + 4.0
	_block(Vector3(0.7, 1.5, 0.7), Vector3(kx, 0.75, 0.5), Color("#7ad0c0"), true)
	_label("Keeper", Vector3(kx, 2.0, 0.5), 80, Color("#bff5e8"))
	spots.append({"where": Vector3(kx, 0, 0.5), "kind": "keeper", "door": {}})
	talker = Talker.new()
	add_child(talker)


func _build_door(at: Vector3, color: Color, title: String, empty: bool) -> void:
	for side in [-1.35, 1.35]:
		_block(Vector3(0.22, 4.0, 0.3), at + Vector3(side, 2.0, 0), color, false, 1.6)
	_block(Vector3(2.92, 0.22, 0.3), at + Vector3(0, 4.0, 0), color, false, 1.6)
	_block(Vector3(2.5, 3.9, 0.08), at + Vector3(0, 1.95, -0.05),
			Color("#020204") if empty else color.darkened(0.45), false, 0.0 if empty else 0.6)
	_label(title, at + Vector3(0, 2.3 if empty else 4.6, 0.2), 200 if empty else 96, color.lightened(0.3))
	var lamp := OmniLight3D.new()
	lamp.light_color = color
	lamp.light_energy = 1.6
	lamp.omni_range = 6.0
	lamp.position = at + Vector3(0, 2.2, 1.6)
	add_child(lamp)


func _block(size: Vector3, at: Vector3, color: Color, solid: bool, shine := 0.0) -> void:
	var mesh := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = size
	mesh.mesh = box
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 0.6
	if shine > 0.0:
		mat.emission_enabled = true
		mat.emission = color
		mat.emission_energy_multiplier = shine
	mesh.material_override = mat
	mesh.position = at
	add_child(mesh)
	if solid:
		var body := StaticBody3D.new()
		var shape := CollisionShape3D.new()
		var b := BoxShape3D.new()
		b.size = size
		shape.shape = b
		body.add_child(shape)
		body.position = at
		add_child(body)


func _label(text: String, at: Vector3, size: int, color: Color) -> void:
	var l := Label3D.new()
	l.text = text
	l.font_size = size
	l.outline_size = 12
	l.modulate = color
	l.position = at
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	add_child(l)


func _build_player() -> void:
	player = CharacterBody3D.new()
	var shape := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.height = 1.7
	cap.radius = 0.35
	shape.shape = cap
	shape.position.y = 0.85
	player.add_child(shape)
	var look := MeshInstance3D.new()
	var m := CapsuleMesh.new()
	m.height = 1.7
	m.radius = 0.35
	look.mesh = m
	look.position.y = 0.85
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color("#d64a3a")
	look.material_override = mat
	player.add_child(look)
	player.position = Vector3(0, 0.1, 4)
	add_child(player)
	camera = Camera3D.new()
	camera.position = Vector3(0, 3.4, 8.8)
	camera.rotation_degrees.x = -9
	add_child(camera)


func _build_ui() -> void:
	ui = CanvasLayer.new()
	add_child(ui)
	hint = Label.new()
	hint.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	hint.offset_top = -90
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint.add_theme_font_size_override("font_size", 26)
	ui.add_child(hint)
	skills_label = Label.new()
	skills_label.position = Vector2(24, 18)
	skills_label.add_theme_font_size_override("font_size", 20)
	ui.add_child(skills_label)
	talk_box = LineEdit.new()
	talk_box.placeholder_text = "Say something, then press Enter"
	talk_box.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	talk_box.offset_left = -300
	talk_box.offset_right = 300
	talk_box.offset_top = -150
	talk_box.offset_bottom = -106
	talk_box.visible = false
	talk_box.text_submitted.connect(_talk)
	ui.add_child(talk_box)


var _note := ""
var _note_left := 0.0


func _say(words: String, seconds := 6.0) -> void:
	_note = words
	_note_left = seconds


func _show_skills() -> void:
	var lines := PackedStringArray()
	for s in Skills.xp:
		lines.append("%s  %d" % [s, Skills.level(s)])
	skills_label.text = "\n".join(lines)


func _physics_process(delta: float) -> void:
	if playing:
		return
	var go := Vector2.ZERO
	if not talk_box.has_focus():
		go = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
		go.x += float(Input.is_physical_key_pressed(KEY_D)) - float(Input.is_physical_key_pressed(KEY_A))
		go.y += float(Input.is_physical_key_pressed(KEY_S)) - float(Input.is_physical_key_pressed(KEY_W))
		go = go.limit_length()
	player.velocity = Vector3(go.x * SPEED, player.velocity.y - 20.0 * delta, go.y * SPEED)
	player.move_and_slide()
	camera.position.x = lerpf(camera.position.x, player.position.x, 1.0 - exp(-5.0 * delta))


func _process(delta: float) -> void:
	if playing:
		return
	_note_left -= delta
	var near := _nearest()
	if _note_left > 0.0:
		hint.text = _note
	elif near.is_empty():
		hint.text = "Walk with the arrow keys or WASD."
	else:
		match near["kind"]:
			"door":
				hint.text = "%s\n%s  Press E to go in." % [near["door"]["name"], near["door"]["about"]]
			"empty":
				hint.text = "There's nothing behind this one yet. Put a folder in games/ and it's yours."
			"keeper":
				hint.text = "Press E to talk to the keeper."


func _nearest() -> Dictionary:
	var best := {}
	var far := REACH
	for s in spots:
		var d := Vector2(player.position.x - s["where"].x, player.position.z - s["where"].z).length()
		if d < far:
			far = d
			best = s
	return best


func _unhandled_key_input(event: InputEvent) -> void:
	if playing or not event.is_pressed() or event.is_echo():
		return
	if event.physical_keycode == KEY_E:
		var near := _nearest()
		if near.is_empty():
			return
		if near["kind"] == "door":
			enter(near["door"])
		elif near["kind"] == "keeper":
			get_viewport().set_input_as_handled()
			talk_box.visible = true
			talk_box.grab_focus()


func _talk(words: String) -> void:
	talk_box.clear()
	talk_box.release_focus()
	talk_box.visible = false
	if words.strip_edges().is_empty():
		return
	_say("The keeper is thinking...", 60.0)
	_say(await talker.say(words), 10.0)


func enter(door: Dictionary) -> void:
	var scene: PackedScene = load(door["scene"])
	var game := scene.instantiate() as MiniGame
	if game == null:
		_say("The top node of that scene needs a script that says: extends MiniGame")
		return
	playing = game
	visible = false
	ui.visible = false
	game.finished.connect(_back.bind(door), CONNECT_ONE_SHOT)
	remove_child(world)   # so the game behind the door can have its own sky
	get_tree().root.add_child(game)


## This is the part that ties it together: whatever you did behind the door
## comes home as experience in a skill.
func _back(score: int, door: Dictionary) -> void:
	playing.queue_free()
	playing = null
	add_child(world)
	visible = true
	ui.visible = true
	camera.make_current()
	if score > 0:
		_say("You bring home %d experience in %s." % [score, door["skill"]])
		Skills.add(door["skill"], score)
	_show_skills()
