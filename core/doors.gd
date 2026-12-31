class_name Doors
extends RefCounted
## Looks in games/ and makes a list of doors. A folder with a door.json is a door.
## Nothing in the hall has to change when you add one.

const HOME := "res://games"


static func find() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var names := Array(DirAccess.get_directories_at(HOME))
	names.sort()
	for n in names:
		var path := "%s/%s/door.json" % [HOME, n]
		if not FileAccess.file_exists(path):
			continue
		var d = JSON.parse_string(FileAccess.get_file_as_string(path))
		if not d is Dictionary or not d.has("scene"):
			push_warning("%s needs at least a \"scene\"" % path)
			continue
		var scene := "%s/%s/%s" % [HOME, n, d["scene"]]
		if not ResourceLoader.exists(scene):
			push_warning("%s points at a scene that is not there: %s" % [path, scene])
			continue
		out.append({
			"name": str(d.get("name", n)),
			"about": str(d.get("about", "")),
			"color": Color.from_string(str(d.get("color", "#e8b45a")), Color.GOLDENROD),
			"skill": str(d.get("skill", "Luck")),
			"scene": scene,
		})
	return out
