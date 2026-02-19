# Level.gd
# The single generic level scene script.  All chapter geometry, triggers,
# and story data are loaded from GameManager.current_chapter at runtime.
extends Node2D

@onready var background:  ColorRect       = $Background
@onready var camera:      Camera2D        = $Camera2D
@onready var title_label: Label           = $TitleCard/TitleLabel
@onready var title_card:  Control         = $TitleCard
@onready var hud:         CanvasLayer     = $HUD
@onready var platform_root: Node2D        = $Platforms

var player: CharacterBody2D = null

func _ready() -> void:
	var ch := GameManager.current_chapter

	# Set background colour for this chapter
	background.color = GameManager.CHAPTER_BACKGROUNDS.get(ch, Color.WHITE)

	# Build level geometry from story data
	LevelBuilder.build(platform_root, ch, GameManager.chapters_data)

	# Spawn player
	_spawn_player(ch)

	# Show title card, then dismiss and start dialogue
	title_label.text = GameManager.CHAPTER_TITLES.get(ch, "")
	title_card.show()
	await get_tree().create_timer(2.5).timeout
	title_card.hide()
	await get_tree().create_timer(0.3).timeout
	DialogueManager.show_dialogue(ch, "opening")

# ── Player spawn ─────────────────────────────────────────────────────────────
func _spawn_player(ch: int) -> void:
	var scene: PackedScene = load("res://scenes/Player.tscn")
	player = scene.instantiate()
	add_child(player)

	# Default spawn; LevelBuilder may have placed a marker
	var marker := platform_root.find_child("SpawnPoint", true, false)
	player.global_position = marker.global_position if marker else Vector2(120, 500)
	camera.set_target_position(player.global_position)

func _process(_delta: float) -> void:
	if player:
		camera.position = player.global_position

# ── Called by InteractableTrigger when chapter end zone is reached ───────────
func complete_chapter() -> void:
	DialogueManager.show_dialogue(GameManager.current_chapter, "closing")
	await DialogueManager.dialogue_ended
	GameManager.next_chapter()
