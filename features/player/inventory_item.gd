extends Panel
class_name InventoryItem

@export var image: Texture2D
@export var count: int = 1

@onready var image_display: TextureRect = $TextureRect
@onready var label: Label = $Label

func _ready() -> void:
	_setup()

func _setup() -> void:
	image_display.texture = image
	label.text = str(count)

func _process(delta: float) -> void:
	pass
