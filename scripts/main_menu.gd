extends Control

@onready var title: Label = $Title

var title_y := 0.0
var time := 0.0

func _ready() -> void:
	%CoinsLabel.text = "Total coins: %d" % SaveData.total_coins
	%StarsLabel.text = "Stars: %d" % SaveData.total_stars()
	%QuitButton.visible = not (OS.has_feature("mobile") or OS.has_feature("web"))
	title_y = title.position.y

func _process(delta: float) -> void:
	# gentle floating title
	time += delta
	title.position.y = title_y + sin(time * 2.0) * 6.0

func _on_play_button_pressed() -> void:
	AudioManager.play_sfx("tap")
	if not SaveData.tutorial_done:
		LevelManager.start_tutorial()
		return
	var level := mini(SaveData.unlocked_level, LevelManager.LEVELS.size() - 1)
	LevelManager.start_level(level)

func _on_levels_button_pressed() -> void:
	AudioManager.play_sfx("tap")
	get_tree().change_scene_to_file(LevelManager.WORLD_SELECT)

func _on_shop_button_pressed() -> void:
	AudioManager.play_sfx("tap")
	get_tree().change_scene_to_file("res://scenes/ui/shop.tscn")

func _on_settings_button_pressed() -> void:
	AudioManager.play_sfx("tap")
	$SettingsMenu.show()

func _on_quit_button_pressed() -> void:
	get_tree().quit()
