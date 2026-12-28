extends Area2D

@export var id: int

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$TextureRect.texture = load(Global.collectables[id].icon)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
		pass

func _on_area_2d_area_shape_entered(area_rid: RID, area: Area2D, area_shape_index: int, local_shape_index: int) -> void:
	Global.collectable_collected(id)
	#for collectable in Global.collectables:
		#if collectable.id == id:
			#collectable.unlocked = true
			#Global.player.show_collectable_collected(collectable.name)
			#return


func _on_area_shape_entered(area_rid: RID, area: Area2D, area_shape_index: int, local_shape_index: int) -> void:
	Global.collectable_collected(id)
	pass # Replace with function body.
