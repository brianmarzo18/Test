# Player.gd
# Controls Sarah — movement speed, jump height, and animations are all
# dynamically reduced as her pain level rises.
extends CharacterBody2D

# ── Constants ────────────────────────────────────────────────────────────────
const BASE_SPEED        := 210.0
const BASE_JUMP         := -480.0
const PAIN_FLASH_DURATION := 0.35

# ── State ─────────────────────────────────────────────────────────────────────
var gravity: float = ProjectSettings.get_setting("physics/2d/default_gravity")
var is_laying_down: bool = false
var pain_flash_timer: float = 0.0
var lay_down_recovery_pending: bool = false

# ── Node refs ────────────────────────────────────────────────────────────────
@onready var body_rect:   ColorRect      = $Body
@onready var head_rect:   ColorRect      = $Head
@onready var pain_flash:  ColorRect      = $PainFlash
@onready var anim:        AnimationPlayer = $AnimationPlayer
@onready var interact_hint: Label        = $InteractHint

# ── Lifecycle ────────────────────────────────────────────────────────────────
func _ready() -> void:
	add_to_group("player")
	GameManager.pain_changed.connect(_on_pain_changed)
	_refresh_visuals()

# ── Physics loop ─────────────────────────────────────────────────────────────
func _physics_process(delta: float) -> void:
	# Pause movement while reading dialogue
	if DialogueManager.is_dialogue_active:
		velocity = Vector2.ZERO
		move_and_slide()
		return

	# Gravity
	if not is_on_floor():
		velocity.y += gravity * delta

	# Jump
	if Input.is_action_just_pressed("jump") and is_on_floor() and not is_laying_down:
		if GameManager.can_jump():
			velocity.y = BASE_JUMP * GameManager.get_jump_multiplier()
			if GameManager.pain_level >= 7:
				_trigger_pain_flash()

	# Lay-down toggle (Chapter 2 car mechanic)
	if Input.is_action_just_pressed("lay_down") and is_on_floor():
		_toggle_lay_down()

	# Horizontal movement
	if not is_laying_down:
		var dir := Input.get_axis("move_left", "move_right")
		var speed := BASE_SPEED * GameManager.get_movement_multiplier()
		if dir != 0:
			velocity.x = dir * speed
			body_rect.scale.x = sign(dir)   # Flip to face direction
		else:
			velocity.x = move_toward(velocity.x, 0, speed * 4 * delta)
	else:
		velocity.x = 0

	# Pain flash countdown
	if pain_flash_timer > 0:
		pain_flash_timer -= delta
		pain_flash.modulate.a = (pain_flash_timer / PAIN_FLASH_DURATION) * 0.5
	else:
		pain_flash.modulate.a = 0.0

	_update_color()
	move_and_slide()

# ── Lay-down (Chapter 2) ─────────────────────────────────────────────────────
func _toggle_lay_down() -> void:
	is_laying_down = !is_laying_down
	if is_laying_down:
		body_rect.rotation_degrees = 90.0
		if GameManager.current_chapter == 2 and not lay_down_recovery_pending:
			lay_down_recovery_pending = true
			_rest_in_car()
	else:
		body_rect.rotation_degrees = 0.0

func _rest_in_car() -> void:
	await get_tree().create_timer(3.5).timeout
	lay_down_recovery_pending = false
	if is_laying_down and GameManager.pain_level > 4:
		GameManager.modify_pain(-1)
		DialogueManager.show_quick_text("Lying down helps a little… just breathe.")

# ── Visuals ───────────────────────────────────────────────────────────────────
func _on_pain_changed(_level: int) -> void:
	_refresh_visuals()

func _refresh_visuals() -> void:
	# Tint body darker red as pain increases
	var t := float(GameManager.pain_level) / 10.0
	body_rect.color = Color(0.60 + t * 0.30, 0.40 - t * 0.30, 0.80 - t * 0.50)

func _update_color() -> void:
	pass   # Called every frame; heavy tinting is handled by _refresh_visuals via signal

func _trigger_pain_flash() -> void:
	pain_flash_timer = PAIN_FLASH_DURATION
	pain_flash.color  = Color(1.0, 0.15, 0.15, 0.5)

# ── Interact hint ─────────────────────────────────────────────────────────────
func show_interact_hint(show: bool) -> void:
	interact_hint.visible = show
