# InteractableTrigger.gd
# Area2D that fires events when the player enters (auto) or presses [E] (manual).
extends Area2D

@export var trigger_type : String = "dialogue"   # dialogue | pain_change | chapter_end | quick_text
@export var dialogue_id  : String = ""
@export var pain_delta   : int    = 0
@export var one_shot     : bool   = true
@export var auto_trigger : bool   = false

var _triggered  : bool = false
var _in_range   : bool = false

@onready var hint_label: Label = $HintLabel

func _ready() -> void:
	body_entered.connect(_on_enter)
	body_exited.connect(_on_exit)
	if hint_label:
		hint_label.hide()

func _on_enter(body: Node) -> void:
	if not body.is_in_group("player"):
		return
	_in_range = true
	if auto_trigger:
		_activate()
	elif hint_label:
		hint_label.show()

func _on_exit(body: Node) -> void:
	if not body.is_in_group("player"):
		return
	_in_range = false
	if hint_label:
		hint_label.hide()

func _input(event: InputEvent) -> void:
	if _in_range and not auto_trigger and event.is_action_just_pressed("interact"):
		_activate()

func _activate() -> void:
	if one_shot and _triggered:
		return
	_triggered = true
	if hint_label:
		hint_label.hide()

	match trigger_type:
		"dialogue":
			DialogueManager.show_dialogue(GameManager.current_chapter, dialogue_id)
		"quick_text":
			DialogueManager.show_quick_text(dialogue_id)
		"pain_change":
			GameManager.modify_pain(pain_delta)
		"chapter_end":
			# Walk up the tree to find the Level node
			var level := get_tree().get_first_node_in_group("level")
			if level and level.has_method("complete_chapter"):
				level.complete_chapter()
