# DialogueBox.gd
# Slide-up dialogue UI — types text character by character.
extends Control

signal advance_requested

const TYPING_SPEED := 0.028  # seconds between characters

@onready var panel:         PanelContainer = $Panel
@onready var speaker_label: Label          = $Panel/VBox/Speaker
@onready var text_label:    RichTextLabel  = $Panel/VBox/Text
@onready var hint_label:    Label          = $Panel/HintLabel
@onready var anim:          AnimationPlayer = $AnimationPlayer

var _full_text: String  = ""
var _shown_chars: int   = 0
var _is_typing: bool    = false
var _typing_accum: float = 0.0

func _ready() -> void:
	hint_label.text = "[ Z  or  Enter  to continue ]"
	hint_label.hide()
	if anim.has_animation("slide_in"):
		anim.play("slide_in")

# ── Public ────────────────────────────────────────────────────────────────────
func display_line(speaker: String, text: String) -> void:
	speaker_label.text    = speaker
	speaker_label.visible = (speaker != "")
	_full_text    = text
	_shown_chars  = 0
	_typing_accum = 0.0
	_is_typing    = true
	text_label.text = ""
	hint_label.hide()

# ── Typing animation ──────────────────────────────────────────────────────────
func _process(delta: float) -> void:
	if not _is_typing:
		return
	_typing_accum += delta
	while _typing_accum >= TYPING_SPEED and _shown_chars < _full_text.length():
		_typing_accum -= TYPING_SPEED
		_shown_chars  += 1
		text_label.text = _full_text.substr(0, _shown_chars)
	if _shown_chars >= _full_text.length():
		_is_typing = false
		hint_label.show()

# ── Input ─────────────────────────────────────────────────────────────────────
func _input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_just_pressed("advance_dialogue"):
		get_viewport().set_input_as_handled()
		if _is_typing:
			# Skip to full line instantly
			_shown_chars = _full_text.length()
			text_label.text = _full_text
			_is_typing = false
			hint_label.show()
		else:
			emit_signal("advance_requested")
