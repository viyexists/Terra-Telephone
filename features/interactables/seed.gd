extends Node2D

var has_been_collected: bool = false

func _on_area_2d_area_entered(area: Area2D) -> void:
	if area == Global.player.get_node("Hitbox") and has_been_collected == false:
		collected()

func collected() -> void:
	Global.seed_collected()
	has_been_collected = true
	print($"Sprite2D".texture)
	var collected = load("res://assets/terra_assets/sprites/level/1792381810540_d273eqg.webp")
	$"Sprite2D".texture = collected
	# Idk why it moves down but im an uber mega genious so i fixed it
	# is this number not in pixels why do i have to move it by **120** units
	$"Sprite2D".offset.y -= 115
