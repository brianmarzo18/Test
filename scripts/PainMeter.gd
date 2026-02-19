# PainMeter.gd
# HUD component — visual 0-10 pain scale that changes colour and pulses at high levels.
extends Control

const PAIN_LABELS := [
	"0 – No pain",
	"1 – Mild discomfort",
	"2 – Noticeable ache",
	"3 – Distracting pain",
	"4 – Moderate pain",
	"5 – Significant pain",
	"6 – Interfering with activity",
	"7 – Severe pain",
	"8 – Very severe pain",
	"9 – Excruciating",
	"10 – Unbearable / maximum pain",
]

@onready var bar:         ProgressBar = $VBox/PainBar
@onready var level_label: Label       = $VBox/LevelLabel
@onready var desc_label:  Label       = $VBox/DescLabel

func _ready() -> void:
	bar.max_value = 10
	bar.min_value = 0
	GameManager.pain_changed.connect(_on_pain_changed)
	_refresh(GameManager.pain_level)

func _on_pain_changed(level: int) -> void:
	_refresh(level)

func _refresh(level: int) -> void:
	bar.value       = level
	level_label.text = "Pain: %d / 10" % level
	if level < PAIN_LABELS.size():
		desc_label.text = PAIN_LABELS[level]

	# Colour: green → yellow → red
	var t    := float(level) / 10.0
	var fill := StyleBoxFlat.new()
	fill.bg_color = Color(t, 1.0 - t * 0.85, 0.10 * (1.0 - t))
	bar.add_theme_stylebox_override("fill", fill)

	# Pulse at severe pain
	if level >= 8:
		_pulse()

func _pulse() -> void:
	var tw := create_tween()
	tw.tween_property(self, "modulate:a", 0.65, 0.18)
	tw.tween_property(self, "modulate:a", 1.00, 0.18)
