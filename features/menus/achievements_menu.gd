extends Control

@onready var achievements_container = $MenuBackground/DashedBorder/Contents/Scroll/Achievements
@onready var achievement_packed_scene: PackedScene = load("res://features/menus/achievement.tscn")

func _ready() -> void:
	$CloseButton.pressed.connect(func(): queue_free())
	
	if Global.achievements.size() > 0:
		achievements_container.get_child(0).queue_free()
	
	for achievement: Dictionary in Global.achievements:
		var achievement_item: Achievement = achievement_packed_scene.instantiate()
		achievement_item.set_achievement(achievement.title, achievement.description, achievement.time)
		achievements_container.add_child(achievement_item)
