extends Control
const cellTemplate = preload("uid://diurdhsb0jhj")

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
		for child in $MarginContainer/NinePatchRect/VBoxContainer/MarginContainer2/GridContainer.get_children():
			child.queue_free()
		
		for collectable in Global.collectables:
			var cell = cellTemplate.instantiate()
			var icon = cell.get_node("tx")
			print(Global.collectables.size())
			icon.texture = load(collectable.get("icon"))
			if !collectable.get("unlocked"):
				icon.modulate = Color.BLACK
			$MarginContainer/NinePatchRect/VBoxContainer/MarginContainer2/GridContainer.add_child(cell)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _on_close_button_pressed() -> void:
	self.queue_free()
			
	
