extends Panel
class_name InventoryItem

@export var image: Texture2D
@export var count: int = 1

func _ready() -> void:
	_setup()

func _setup() -> void:
	$TextureRect.texture = image
	$Label.text = str(count)

func _process(delta: float) -> void:
	pass
