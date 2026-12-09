extends Base

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Global.base_position = self.global_position
	
	#var player = get_parent().get_node("Player")
	await get_tree().process_frame
