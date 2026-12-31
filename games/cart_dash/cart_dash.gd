extends MiniGame
## A cart race with no engine and no art. Yes, it levels up Baking. That's the joke,
## and it's also the point: any game can feed any skill.

const LANES := [-3.0, 0.0, 3.0]

var lane := 1
var speed := 14.0
var far := 0.0
var cart: MeshInstance3D
var rocks: Array[MeshInstance3D] = []
var next_rock := 25.0
var score_label: Label


func _ready() -> void:
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-50, 30, 0)
	add_child(sun)
	var world := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("#f3a45c")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("#ffd9b0")
	env.ambient_light_energy = 0.6
	env.fog_enabled = true
	env.fog_light_color = Color("#f3a45c")
	env.fog_density = 0.012
	world.environment = env
	add_child(world)
	_box(Vector3(11, 0.2, 400), Vector3(0, -0.1, -150), Color("#6b4a36"))
	for x in [-1.5, 1.5]:
		_box(Vector3(0.12, 0.02, 400), Vector3(x, 0.02, -150), Color("#e8cfa8"))
	cart = _box(Vector3(1.5, 0.8, 2.2), Vector3(0, 0.6, 0), Color("#3a8bd6"))
	var cam := Camera3D.new()
	cam.position = Vector3(0, 5, 9)
	cam.rotation_degrees.x = -18
	add_child(cam)
	cam.make_current()
	var layer := CanvasLayer.new()
	add_child(layer)
	score_label = Label.new()
	score_label.position = Vector2(40, 30)
	score_label.add_theme_font_size_override("font_size", 34)
	layer.add_child(score_label)


func _box(size: Vector3, at: Vector3, color: Color) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	var b := BoxMesh.new()
	b.size = size
	m.mesh = b
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	m.material_override = mat
	m.position = at
	add_child(m)
	return m


func _unhandled_key_input(event: InputEvent) -> void:
	if not event.is_pressed() or event.is_echo():
		return
	if event.physical_keycode in [KEY_A, KEY_LEFT]:
		lane = maxi(0, lane - 1)
	elif event.physical_keycode in [KEY_D, KEY_RIGHT]:
		lane = mini(2, lane + 1)


func _process(delta: float) -> void:
	speed += delta * 0.6
	far += speed * delta
	cart.position.x = lerpf(cart.position.x, LANES[lane], 1.0 - exp(-14.0 * delta))
	score_label.text = "%d m" % far
	if far > next_rock:
		next_rock = far + randf_range(9, 16)
		rocks.append(_box(Vector3(1.6, 1.6, 1.6), Vector3(LANES[randi() % 3], 0.8, -90), Color("#8d8f98")))
	for i in range(rocks.size() - 1, -1, -1):
		var r := rocks[i]
		r.position.z += speed * delta
		if absf(r.position.z) < 1.8 and absf(r.position.x - cart.position.x) < 1.4:
			finish(int(far / 4.0))
			return
		if r.position.z > 12:
			r.queue_free()
			rocks.remove_at(i)
