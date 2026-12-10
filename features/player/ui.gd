extends CanvasLayer

@onready var coins_label: Label = $VBoxContainer/CoinsLabel
@onready var seeds_label: Label = $VBoxContainer/SeedsLabel

func _ready() -> void:
	Items.item_bought.connect(_on_item_bought)
	
	Magic.magic_update.connect(setup_magic_icons)
	Magic.mana_update.connect(func(): $BottomLeftUI/HBoxContainer/Mana.value = Magic.mana)
	if Magic.unlocked:
		setup_magic_icons()
	
	if Global.current_stage_node.get("supports_radiation") == true:
		$BottomLeftUI/HBoxContainer/Radiation.visible = true

func setup_magic_icons() -> void:
	# Set up the two icons for magic
	if not Magic.unlocked: return
	var Magic1 = $BottomLeftUI/HBoxContainer/Magic/Magic1/icon
	var Magic2 = $BottomLeftUI/HBoxContainer/Magic/Magic2/icon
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
	coins_label.text = "Coins: %s" % Items.stringify_price(Global.coins, false)
	seeds_label.text = "Seeds: %d / %d" % [Global.seeds_collected, Global.seeds_this_stage]
	$HealthBar.value = (Global.player.health / Global.player.max_health) * 100
	if Global.seeds_collected >= Global.seeds_this_stage:
		$AllSeedsCollectedLabel.show()
		Global.player.toggle_base_arrow(true)

	$BottomLeftUI/HBoxContainer/Magic.visible = Magic.unlocked
	$BottomLeftUI/HBoxContainer/Radiation.value = Global.player_radiation
	
func _unhandled_key_input(event: InputEvent) -> void:
	$Inventory.visible = Input.is_action_pressed("show_items")

func _on_item_bought(id: int) -> void:
	var cnode = $Inventory/GridContainer.get_node_or_null(Items.all_items[id][Items.NAME])
	if cnode:
		# Increase the count of the items existing of that type in the inventory
		cnode.get_child(0).text = str(Items.bought_items.count(id))
	else:
		# Create a new node to represent this newly bought item
		var t = TextureRect.new()
		t.texture = load(Items.all_items[id][Items.IMAGE_PATH])
		t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		t.expand_mode = TextureRect.EXPAND_FIT_HEIGHT
		t.size = Vector2(80,80)
		t.custom_maximum_size = Vector2(80,80)
		t.custom_minimum_size = Vector2(80,80)
		t.name = Items.all_items[id][Items.NAME]
		
		var l = Label.new()
		l.add_theme_font_size_override('larger_font', 32)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		l.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
		l.size = Vector2(40,40)
		l.text = "1"
		l.position = Vector2(40,40)
		t.add_child(l)
		$Inventory/GridContainer.add_child(t)
