extends Control
class_name ShopOption

## Cost of option in coins
#@export var cost: int
#@export var title: String
#@export var image: Texture2D
@export var id: int
@export var disabled: bool = false
@onready var buy_button: Button = $Popup/Organizer/ButtonMargin/ButtonRow/Buy
@onready var pressed: Signal = buy_button.pressed

func hide_popup() -> void:
	$Popup.hide()

func _ready() -> void:
	# Initial update
	update_option()
	
	$Button.pressed.connect($Popup.show)
	$Popup/Organizer/ButtonMargin/ButtonRow/Cancel.pressed.connect(hide_popup)

## Updates the displayed state with its variables
func update_option() -> void:
	var item = Items.all_items[id]
	# Set popup stuff
	$Popup/Organizer/InfoList/Cost.text = "Cost: " + Items.stringifyCost(item[Items.COST])
	$Popup/Organizer/InfoList/Title.text = item[Items.NAME]
	$Popup/Organizer/InfoList/Effects.text = "Effect: " + Items.all_items[id][Items.ITEM_EFFECT]
	
	# Set main stuff
	$Label.text = item[Items.NAME]
	$ImageDisplay.texture = load(item[Items.IMAGE_PATH])
	$Button.disabled = disabled
	mouse_filter = Control.MOUSE_FILTER_STOP
