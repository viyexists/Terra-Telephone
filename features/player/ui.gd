extends CanvasLayer

@onready var coins_label: Label = $VBoxContainer/CoinsLabel
@onready var seeds_label: Label = $VBoxContainer/SeedsLabel

# Inventory elements
@onready var inventory_close_button: Button = $InventoryCloseButton
@onready var inventory: MarginContainer = $Inventory
@onready var inventory_items: ItemList = $Inventory/DashedBorder/Contents/Items

func _ready() -> void:
	Items.item_bought.connect(_add_item_to_inventory)
	
	Magic.magic_update.connect(update_magic_icons)
	Magic.mana_update.connect(func(): $BottomLeftUI/HBoxContainer/Mana.value = Magic.mana)
	if Magic.unlocked:
		update_magic_icons()
	
	if Global.current_stage_node.get("supports_radiation") == true:
		$BottomLeftUI/HBoxContainer/Radiation.visible = true

	# Inventory setup
	inventory_items.focus_entered.connect(func(): inventory_items.release_focus())
	inventory.focus_entered.connect(func(): inventory.release_focus())
	$Inventory/DashedBorder/Contents.focus_entered.connect(func(): $Inventory/DashedBorder/Contents.release_focus())
	
	for item: int in Items.bought_items:
		_add_item_to_inventory(item)

func update_magic_icons() -> void:
	# Set up the two icons for magic
	if not Magic.unlocked: return
	var Magic1: TextureRect = $BottomLeftUI/HBoxContainer/Magic/Magic1/icon
	var Magic2: TextureRect = $BottomLeftUI/HBoxContainer/Magic/Magic2/icon
	Magic1.texture = null
	Magic2.texture = null
	var Slot1: String = ""
	var Slot2: String = ""
	for spell: String in Magic.spells:
		if Magic.spells[spell].slot == 1:
			Slot1 = spell
		elif Magic.spells[spell].slot == 2:
			Slot2 = spell
	if not Slot1.is_empty():
		Magic1.texture = load(Magic.spells[Slot1].icon)
	if not Slot2.is_empty():
		Magic2.texture = load(Magic.spells[Slot2].icon)

func _process(_delta: float) -> void:
	coins_label.text = "Coins: " + Items.stringify_price(Global.coins, false)
	seeds_label.text = "Seeds: %d / %d" % [Global.seeds_collected, Global.seeds_this_stage]
	$HealthBar.value = (Global.player.health / Global.player.max_health) * 100
	if Global.seeds_collected >= Global.seeds_this_stage:
		$AllSeedsCollectedLabel.show()
		Global.player.toggle_base_arrow(true)

	# TODO: This is unnecessary repetition every tick
	$BottomLeftUI/HBoxContainer/Magic.visible = Magic.unlocked
	$BottomLeftUI/HBoxContainer/Radiation.value = Global.player_radiation
	
func _unhandled_key_input(event: InputEvent) -> void:
	if event.is_action_pressed("show_items"):
		inventory.visible = not inventory.visible
		inventory_close_button.visible = inventory.visible

func _add_item_to_inventory(id: int) -> void:
	var cnode: Node2D = inventory_items.get_node_or_null(Items.all_items[id][Items.NAME])
	if cnode != null:
		# Increase the count of the items existing of that type in the inventory
		cnode.get_child(0).text = str(Items.bought_items.count(id))
	else:
		_create_inventory_item(id)

func _create_inventory_item(id: int) -> void:
	# Create a new node to represent this newly bought item
	#var t: TextureRect = TextureRect.new()
	#t.texture = load(Items.all_items[id][Items.IMAGE_PATH])
	#t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	#t.expand_mode = TextureRect.EXPAND_FIT_HEIGHT
	#t.size = Vector2(80,80)
	#t.custom_maximum_size = Vector2(80, 80)
	#t.custom_minimum_size = Vector2(80, 80)
	#t.name = Items.all_items[id][Items.NAME]
	#
	#var l: Label = Label.new()
	#l.add_theme_font_size_override('larger_font', 32)
	#l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	#l.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	#l.size = Vector2(40,40)
	#l.text = "1"
	#l.position = Vector2(40,40)
	#t.add_child(l)
	var t: Panel = InventoryItem.new()
	t.image = load(Items.all_items[id][Items.IMAGE_PATH])
	inventory_items.add_child(t)
