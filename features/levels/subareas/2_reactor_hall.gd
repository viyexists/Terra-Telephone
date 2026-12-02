extends Subarea

var controlRoom
var exploded: bool = false

@onready var scarybgm: AudioStreamPlayer2D = $AudioStreamPlayer2D

func _process(dt) -> void:
	Global.player_radiation += (0.003 * dt) if not exploded else (20.0 * dt) 
	if level_2_chernobyl_control_room.exploded == true and not exploded:
		scarybgm.play()
		explode()
		exploded = true

# Call to set the scene to the exploded state
# irriversible
func explode():
	$ChernobylReactorHall.texture = load("res://assets/custom/chernobyl_reactor_hall_destroyed.png")
	$Explosion.visible = true
	for collisionShape in $Explosion/ExplisionCollsiions.get_children():
		collisionShape.disabled = false
