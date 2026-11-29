extends Level

const supports_radiation = true
var controlRoom
var exploded: bool = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	super()
	level_2_chernobyl_control_room.exploded = false
	level_2_chernobyl_control_room.AZ5Initiated = false

func _process(dt) -> void:
	Global.player_radiation += (0.00003 * dt) if not exploded else (0.08 * dt) 
	if level_2_chernobyl_control_room.exploded == true and not exploded:
		explode()
		exploded = true

# Call to set the scene to the exploded state
# irriversible
func explode():
	$Chernobyl.texture = load("res://assets/custom/chernobyl_destroyed.png")
	$Exploded.visible = true
