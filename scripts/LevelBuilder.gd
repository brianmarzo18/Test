# LevelBuilder.gd
# Procedurally constructs level geometry from story.json data.
# Each chapter defines platforms, triggers, and props as data — no tilemap needed.
extends Node

# ── Platform colours per chapter ─────────────────────────────────────────────
const FLOOR_COLORS: Dictionary = {
	0: Color(0.60, 0.65, 0.70),  # Hospital grey
	1: Color(0.55, 0.55, 0.60),  # Airport concrete
	2: Color(0.35, 0.55, 0.25),  # California asphalt / grass
	3: Color(0.65, 0.48, 0.20),  # Napa vineyard dirt
	4: Color(0.25, 0.22, 0.38),  # Dark bedroom floor
	5: Color(0.60, 0.65, 0.70),  # ER tiles
	6: Color(0.45, 0.70, 0.50),  # Recovery park green
}

# ── Entry point ───────────────────────────────────────────────────────────────
func build(root: Node2D, chapter: int, story_data: Dictionary) -> void:
	var key := "chapter_%d" % chapter
	if not story_data.has(key):
		_build_fallback(root, chapter)
		return

	var ch_data: Dictionary = story_data[key]
	var platforms: Array   = ch_data.get("platforms", [])
	var triggers: Array    = ch_data.get("triggers",  [])
	var props: Array       = ch_data.get("props",     [])
	var spawn: Dictionary  = ch_data.get("spawn",     {})

	_build_platforms(root, platforms, chapter)
	_build_triggers(root, triggers, chapter)
	_build_props(root, props, chapter)

	if not spawn.is_empty():
		_place_spawn(root, spawn)

# ── Platforms ─────────────────────────────────────────────────────────────────
func _build_platforms(root: Node2D, platforms: Array, chapter: int) -> void:
	var col := FLOOR_COLORS.get(chapter, Color(0.5, 0.5, 0.5))
	for p in platforms:
		var x: float = float(p.get("x", 0))
		var y: float = float(p.get("y", 0))
		var w: float = float(p.get("w", 200))
		var h: float = float(p.get("h", 24))
		_make_platform(root, x, y, w, h, col)

func _make_platform(root: Node2D, x: float, y: float, w: float, h: float, col: Color) -> void:
	var body := StaticBody2D.new()
	body.position = Vector2(x + w * 0.5, y + h * 0.5)

	var shape := CollisionShape2D.new()
	var rect  := RectangleShape2D.new()
	rect.size = Vector2(w, h)
	shape.shape = rect
	body.add_child(shape)

	var vis := ColorRect.new()
	vis.size = Vector2(w, h)
	vis.position = Vector2(-w * 0.5, -h * 0.5)
	vis.color = col
	body.add_child(vis)

	root.add_child(body)

# ── Triggers ──────────────────────────────────────────────────────────────────
func _build_triggers(root: Node2D, triggers: Array, _chapter: int) -> void:
	var trigger_scene: PackedScene = load("res://scenes/UI/InteractableTrigger.tscn")
	for t in triggers:
		var trig: Area2D = trigger_scene.instantiate()
		trig.position     = Vector2(float(t.get("x", 0)), float(t.get("y", 0)))
		trig.trigger_type = t.get("type", "dialogue")
		trig.dialogue_id  = t.get("id",   "")
		trig.pain_delta   = int(t.get("pain_delta", 0))
		trig.one_shot     = bool(t.get("one_shot", true))
		trig.auto_trigger = bool(t.get("auto", false))

		# Width / height for the trigger zone
		var tw: float = float(t.get("w", 80))
		var th: float = float(t.get("h", 120))
		var shape_node := CollisionShape2D.new()
		var rect       := RectangleShape2D.new()
		rect.size      = Vector2(tw, th)
		shape_node.shape = rect
		trig.add_child(shape_node)

		if t.get("label", "") != "":
			var lbl := Label.new()
			lbl.text = t.get("label", "")
			lbl.position = Vector2(-40, -60)
			trig.add_child(lbl)

		root.add_child(trig)

# ── Decorative props ──────────────────────────────────────────────────────────
func _build_props(root: Node2D, props: Array, _chapter: int) -> void:
	for p in props:
		var px: float = float(p.get("x", 0))
		var py: float = float(p.get("y", 0))
		var pw: float = float(p.get("w", 40))
		var ph: float = float(p.get("h", 40))
		var col := Color.from_string(p.get("color", "#888888"), Color.GRAY)
		var label_text: String = p.get("label", "")

		var node := ColorRect.new()
		node.size     = Vector2(pw, ph)
		node.position = Vector2(px, py)
		node.color    = col
		root.add_child(node)

		if label_text != "":
			var lbl := Label.new()
			lbl.text     = label_text
			lbl.position = Vector2(px, py - 20)
			lbl.add_theme_font_size_override("font_size", 12)
			root.add_child(lbl)

# ── Spawn marker ──────────────────────────────────────────────────────────────
func _place_spawn(root: Node2D, spawn: Dictionary) -> void:
	var marker := Marker2D.new()
	marker.name     = "SpawnPoint"
	marker.position = Vector2(float(spawn.get("x", 100)), float(spawn.get("y", 500)))
	root.add_child(marker)

# ── Fallback level if no data ─────────────────────────────────────────────────
func _build_fallback(root: Node2D, chapter: int) -> void:
	var col := FLOOR_COLORS.get(chapter, Color(0.5, 0.5, 0.5))
	# Ground
	_make_platform(root, 0, 580, 3000, 40, col)
	# A few platforms
	_make_platform(root, 300, 480, 200, 20, col)
	_make_platform(root, 650, 380, 200, 20, col)
	_make_platform(root, 1000, 300, 200, 20, col)
