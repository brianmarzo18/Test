# GameManager.gd
# Autoload singleton — manages pain level, chapter state, and scene transitions.
extends Node

# ── Pain scale ──────────────────────────────────────────────────────────────
# 0 = no pain   |   10 = maximum / unbearable pain
var pain_level: int = 0

# ── Chapter tracking ────────────────────────────────────────────────────────
var current_chapter: int = 0
var chapters_data: Dictionary = {}

# Pain at the start of each chapter (reflects Sarah's real experience)
const CHAPTER_PAIN_LEVELS: Dictionary = {
	0: 4,   # Prologue – Johns Hopkins: persistent head/neck ache
	1: 5,   # The Adjusted Flight: pain worsening through travel stress
	2: 7,   # The Drive to California: car-sick, visual pain signs
	3: 6,   # Napa – Golden Haven Spa: brief respite, one night's rest
	4: 10,  # Sunday Morning: can barely walk, 10/10 pain
	5: 10,  # Calistoga ER: emergency care begins
	6: 4,   # Recovery: gradual improvement begins
}

const CHAPTER_TITLES: Dictionary = {
	0: "Prologue: Johns Hopkins",
	1: "Chapter 1: The Adjusted Flight",
	2: "Chapter 2: The Drive",
	3: "Chapter 3: Napa Valley",
	4: "Chapter 4: Sunday Morning",
	5: "Chapter 5: Calistoga ER",
	6: "Epilogue: Recovery",
}

const CHAPTER_BACKGROUNDS: Dictionary = {
	0: Color(0.85, 0.90, 0.95),   # Clinical hospital white-blue
	1: Color(0.80, 0.85, 0.90),   # Airport grey
	2: Color(0.40, 0.65, 0.30),   # California green hills
	3: Color(0.75, 0.55, 0.25),   # Napa golden-brown
	4: Color(0.20, 0.20, 0.35),   # Dark Sunday morning
	5: Color(0.85, 0.90, 0.95),   # ER white again
	6: Color(0.50, 0.75, 0.85),   # Recovery blue sky
}

# ── Signals ─────────────────────────────────────────────────────────────────
signal pain_changed(new_level: int)
signal chapter_changed(new_chapter: int)

# ── Lifecycle ────────────────────────────────────────────────────────────────
func _ready() -> void:
	_load_story_data()

func _load_story_data() -> void:
	var file := FileAccess.open("res://data/story.json", FileAccess.READ)
	if file:
		var json := JSON.new()
		if json.parse(file.get_as_text()) == OK:
			chapters_data = json.get_data()
		file.close()

# ── Pain API ─────────────────────────────────────────────────────────────────
func set_pain(level: int) -> void:
	pain_level = clampi(level, 0, 10)
	emit_signal("pain_changed", pain_level)

func modify_pain(delta: int) -> void:
	set_pain(pain_level + delta)

# ── Movement modifiers (derived from pain) ──────────────────────────────────
func get_movement_multiplier() -> float:
	match pain_level:
		0, 1, 2, 3: return 1.00
		4, 5:        return 0.70
		6, 7:        return 0.40
		8, 9:        return 0.18
		10:          return 0.06   # Barely a shuffle
		_:           return 1.00

func get_jump_multiplier() -> float:
	match pain_level:
		0, 1, 2, 3: return 1.00
		4, 5:        return 0.75
		6, 7:        return 0.45
		8, 9:        return 0.20
		10:          return 0.00   # Cannot jump at max pain
		_:           return 1.00

func can_jump() -> bool:
	return pain_level < 10

func get_pain_color() -> Color:
	var t := float(pain_level) / 10.0
	return Color(t, 1.0 - t * 0.85, 0.15 * (1.0 - t))

# ── Chapter transitions ──────────────────────────────────────────────────────
func load_chapter(chapter_num: int) -> void:
	current_chapter = chapter_num
	set_pain(CHAPTER_PAIN_LEVELS.get(chapter_num, 5))
	emit_signal("chapter_changed", current_chapter)
	get_tree().change_scene_to_file("res://scenes/Level.tscn")

func next_chapter() -> void:
	var next := current_chapter + 1
	if next <= 6:
		load_chapter(next)
	else:
		# Game complete — return to main menu
		get_tree().change_scene_to_file("res://scenes/Main.tscn")
