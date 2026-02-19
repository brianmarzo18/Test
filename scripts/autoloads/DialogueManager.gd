# DialogueManager.gd
# Autoload singleton — controls all in-game story dialogue.
extends Node

signal dialogue_started
signal dialogue_ended
signal line_displayed(speaker: String, text: String)

var is_dialogue_active: bool = false
var _current_dialogue: Array = []
var _line_index: int = 0
var _dialogue_box: Node = null

const DIALOGUE_BOX_SCENE := "res://scenes/UI/DialogueBox.tscn"

# ── Public API ───────────────────────────────────────────────────────────────

## Show a named dialogue block from the story data for the current chapter.
func show_dialogue(chapter: int, dialogue_id: String) -> void:
	var key := "chapter_%d" % chapter
	if not GameManager.chapters_data.has(key):
		push_warning("DialogueManager: no data for %s" % key)
		return
	var dialogues: Dictionary = GameManager.chapters_data[key].get("dialogues", {})
	if not dialogues.has(dialogue_id):
		push_warning("DialogueManager: no dialogue '%s' in %s" % [dialogue_id, key])
		return
	_start(dialogues[dialogue_id])

## Show an ad-hoc single line of text (no speaker label).
func show_quick_text(text: String) -> void:
	_start([{"speaker": "", "text": text}])

## Show an array of dialogue lines directly.
func show_lines(lines: Array) -> void:
	_start(lines)

# ── Internal ──────────────────────────────────────────────────────────────────

func _start(lines: Array) -> void:
	if is_dialogue_active:
		return   # Don't interrupt in-progress dialogue
	_current_dialogue = lines
	_line_index = 0
	is_dialogue_active = true
	_spawn_box()
	_display_line()
	emit_signal("dialogue_started")

func _spawn_box() -> void:
	if _dialogue_box:
		_dialogue_box.queue_free()
	var scene: PackedScene = load(DIALOGUE_BOX_SCENE)
	_dialogue_box = scene.instantiate()
	get_tree().get_root().add_child(_dialogue_box)
	_dialogue_box.advance_requested.connect(_on_advance)

func _display_line() -> void:
	if _line_index >= _current_dialogue.size():
		_end()
		return
	var line: Dictionary = _current_dialogue[_line_index]
	var speaker: String = line.get("speaker", "")
	var text: String   = line.get("text", "")
	if _dialogue_box:
		_dialogue_box.display_line(speaker, text)
	emit_signal("line_displayed", speaker, text)

func _on_advance() -> void:
	_line_index += 1
	_display_line()

func _end() -> void:
	is_dialogue_active = false
	if _dialogue_box:
		_dialogue_box.queue_free()
		_dialogue_box = null
	emit_signal("dialogue_ended")
