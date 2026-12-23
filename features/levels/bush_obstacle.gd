extends Node


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.

func _on_area_entered(area: Area2D) -> void:
		if area == Global.player.get_node("Hitbox") and Global.fake_seeds_collected == 7:
			$"../shape".set_deferred("disabled", true)
		
