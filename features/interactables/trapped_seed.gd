
extends Node
@export var seedLoreNum: int = 0
var glass_gone: bool = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
		$Seed/Area2D.set_deferred("monitoring", false)
		$Seed/Area2D/CollisionShape2D.set_deferred("disabled", true)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if glass_gone:
		return
	if seedLoreNum == Global.nextNum:
		disable_glass()
	
func disable_glass() -> void:
	if !glass_gone:
		print(Global.nextNum)
		print(seedLoreNum)
		$Seed/Area2D.set_deferred("monitoring", true)
		$Seed/Area2D/CollisionShape2D.set_deferred("disabled", false)
		remove_child($CideryGlassClean)
		$CollisionPolygon2D.set_deferred("disabled", true)
		glass_gone = true
		
	
		
