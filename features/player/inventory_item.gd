extends Panel
class_name InventoryItem

@export var image: Texture2D
@export var count: int = 1
@export var id: int

func _ready() -> void:
	_setup()

func _setup() -> void:
	$TextureRect.texture = image
	$Label.text = str(count)
	name = Items.all_items[id][Items.NAME]

func _process(delta: float) -> void:
	pass
