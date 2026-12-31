class_name Talker
extends Node
## A character that answers in its own words, using a small model on your own
## computer through Ollama. If Ollama is not running it says its fallback line,
## so the game always works.
##
##   var words = await talker.say("What is behind the last door?")

const HOME := "http://127.0.0.1:11434"   # this computer, and nowhere else

@export var model := "qwen3.5:2b"
@export_multiline var who := "You keep the hall of doors. You are kind and a little funny."
@export var fallback := "Every door here is somebody's game. The last one is waiting for you."

var _said: Array = []


func say(words: String) -> String:
	var http := HTTPRequest.new()
	http.timeout = 40.0
	add_child(http)
	var messages: Array = [{"role": "system", "content": who + " Answer in one or two short sentences."}]
	messages.append_array(_said.slice(-6))
	messages.append({"role": "user", "content": words.left(400)})
	var body := {"model": model, "stream": false, "think": false, "messages": messages,
			"options": {"num_predict": 90, "temperature": 0.7}}
	var err := http.request(HOME + "/api/chat", ["Content-Type: application/json"],
			HTTPClient.METHOD_POST, JSON.stringify(body))
	if err != OK:
		http.queue_free()
		return fallback
	var back: Array = await http.request_completed
	http.queue_free()
	if back[0] != HTTPRequest.RESULT_SUCCESS or back[1] != 200:
		return fallback
	var got = JSON.parse_string((back[3] as PackedByteArray).get_string_from_utf8())
	if not got is Dictionary or not got.get("message") is Dictionary:
		return fallback
	var answer := str(got["message"].get("content", "")).strip_edges()
	if answer.is_empty():
		return fallback
	_said.append({"role": "user", "content": words.left(400)})
	_said.append({"role": "assistant", "content": answer})
	return answer
