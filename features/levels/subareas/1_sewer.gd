extends Subarea


func _ready() -> void:
	pass

func _process(_delta: float) -> void:
	var player = Global.player
	if player != null and not player.is_on_floor() and player.velocity.y >= 0:
		# Mimic mario movement
		player.global_position.y += 20