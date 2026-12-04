extends Node2D

@onready var coin: AudioStreamPlayer = $AudioStreamPlayer

func _ready() -> void:
	await get_tree().create_timer(randf_range(0, 2)).timeout
	$AnimationPlayer.play("float")


## note i tried to play a sound the colected funciton immediatly removed coin so i just hid the coin and then waited till the sound was over 
func _on_area_2d_area_entered(area: Area2D) -> void:
	if area == Global.player.get_node("Hitbox"):
		hide()
		$Area2D.set_deferred("monitoring",false)
		coin.play()
		collected()


func collected() -> void:
	Global.coin_collected()
	await coin.finished
	queue_free()
