class_name MiniGame
extends Node
## What every game behind a door has in common. It is only two things:
## the hall starts you, and you tell the hall when you are finished.
##
## Make a scene whose top node uses a script that says `extends MiniGame`,
## do anything you want in it, and call finish(score) when it is over.

signal finished(score: int)

var _over := false


func finish(score: int) -> void:
	if _over:
		return
	_over = true
	finished.emit(score)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		finish(0)
