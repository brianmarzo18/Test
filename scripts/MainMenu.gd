# MainMenu.gd
# Main title screen — start from the beginning or jump to any chapter.
extends Control

@onready var start_btn:  Button = $VBox/StartButton
@onready var quit_btn:   Button = $VBox/QuitButton
@onready var chapter_container: HBoxContainer = $VBox/ChapterButtons

func _ready() -> void:
	start_btn.pressed.connect(_on_start)
	quit_btn.pressed.connect(_on_quit)

	# Create a chapter-select button for each chapter (useful for development)
	for i in range(7):
		var btn := Button.new()
		btn.text    = "Ch.%d" % i
		btn.tooltip_text = GameManager.CHAPTER_TITLES.get(i, "")
		btn.pressed.connect(func(): GameManager.load_chapter(i))
		chapter_container.add_child(btn)

func _on_start() -> void:
	GameManager.load_chapter(0)

func _on_quit() -> void:
	get_tree().quit()
