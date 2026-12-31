extends Node
## Anything can be leveled, and one number does all of it: experience.
## A skill exists the first time you give it some. There is no list to edit.
##
##   Skills.add("Baking", 120)
##   Skills.level("Baking")   -> 1 to 99

signal leveled(skill: String, level: int)

const TOP := 99
const SAVE := "user://skills.json"

var xp: Dictionary = {}


func _ready() -> void:
	if FileAccess.file_exists(SAVE):
		var kept = JSON.parse_string(FileAccess.get_file_as_string(SAVE))
		if kept is Dictionary:
			xp = kept


## Experience needed to reach a level. Each one costs about 9% more than the last.
static func needed(to_level: int) -> int:
	var total := 0.0
	for l in range(1, to_level):
		total += 60.0 * pow(1.09, l - 1)
	return int(total)


func level(skill: String) -> int:
	var have := float(xp.get(skill, 0))
	var l := 1
	while l < TOP and have >= needed(l + 1):
		l += 1
	return l


func add(skill: String, amount: int) -> void:
	if amount <= 0:
		return
	var before := level(skill)
	xp[skill] = float(xp.get(skill, 0)) + amount
	var after := level(skill)
	if after > before:
		leveled.emit(skill, after)
	var f := FileAccess.open(SAVE, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(xp))
