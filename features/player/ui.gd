extends CanvasLayer
class_name UI

@onready var coins_label: Label = $VBoxContainer/CoinsLabel
@onready var seeds_label: Label = $VBoxContainer/SeedsLabel

# Inventory elements
@onready var inventory: MarginContainer = $Inventory
@onready var inventory_items: HBoxContainer = $Inventory/DashedBorder/Contents/Items
#var advancement_delete_timer: Timer

var notifications: Array[NotificationPopup.Notification] = []
var notification_timer: Timer
var notifier_busy = false

func _ready() -> void:
	Items.item_bought.connect(_add_item_to_inventory)
	
	Magic.magic_update.connect(update_magic_icons)
	Magic.max_mana_update.connect(update_max_mana)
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
	
	# Advancements stuff
	notification_timer = Timer.new()
	notification_timer.one_shot = true
	notification_timer.timeout.connect(hide_notification)
	add_child(notification_timer)

func update_magic_icons() -> void:
	# Set up the two icons for magic
	if not Magic.unlocked: return
	$BottomLeftUI/HBoxContainer/Magic.visible = true
	var Magic1: TextureRect = $BottomLeftUI/HBoxContainer/Magic/Magic1/icon
	var Magic2: TextureRect = $BottomLeftUI/HBoxContainer/Magic/Magic2/icon
	Magic1.texture = null
	Magic2.texture = null
	for spell: Magic.Spell in Magic.spells.values():
		if spell.slot == 1:
			Magic1.texture = load(spell.icon)
		elif spell.slot == 2:
			Magic2.texture = load(spell.icon)

func _process(_delta: float) -> void:
	coins_label.text = "Coins: " + Items.stringify_coins(Global.coins)
	seeds_label.text = "Seeds: %d / %d" % [Global.seeds_collected, Global.seeds_this_stage]
	$HealthBar.value = (Global.player.health / Global.player.max_health) * 100
	if Global.seeds_collected >= Global.seeds_this_stage:
		$AllSeedsCollectedLabel.show()
		Global.player.toggle_base_arrow(true)

	# TODO: This is unnecessary repetition every tick
	#$BottomLeftUI/HBoxContainer/Magic.visible = Magic.unlocked
	$BottomLeftUI/HBoxContainer/Radiation.value = Global.player_radiation
	
	var active_spell = Magic.spell_in_slot(1)
	if active_spell:
		%MagicCooldown.value = active_spell._cooldownTimer.time_left / active_spell.cooldown
	
func _unhandled_key_input(event: InputEvent) -> void:
	if event.is_action_pressed("show_items"):
		# Toggle inventory visibility
		inventory.visible = not inventory.visible
	if event.is_action_pressed("show_debug"):
		$Debug.visible = not $Debug.visible

func _add_item_to_inventory(id: int) -> void:
	var cnode = inventory_items.get_node_or_null(Items.all_items[id][Items.NAME])
	if cnode != null:
		# Increase the count of the items existing of that type in the inventory
		cnode.get_child(1).text = str(Items.bought_items.count(id))
	else:
		_create_inventory_item(id)

func _create_inventory_item(id: int) -> void:
	var t: Panel = (load("res://features/player/inventory_item.tscn") as PackedScene).instantiate()
	t.image = load(Items.all_items[id][Items.IMAGE_PATH])
	t.id = id
	inventory_items.add_child(t)

func new_notification(title: String, description: String, icon: String = "") -> void:
	notifications.push_back(NotificationPopup.Notification.new(title, description, icon))
	if not notifier_busy:
		show_notification()

func show_notification() -> void:
	notifier_busy = true
	$Notifications.add_child(notifications[0].get_popup())
	var tween = create_tween()
	tween.tween_property($Notifications, "position", Vector2(0.0, 0.0), 0.5)
	tween.tween_callback(notification_timer.start)
func hide_notification() -> void:
	var tween = create_tween()
	tween.tween_property($Notifications, "position", Vector2(0.0, -100.0), 0.5)
	tween.tween_callback(func():
		$Notifications.remove_child($Notifications.get_child(0))
		notifications.pop_front()
		if notifications.is_empty():
			notifier_busy = false
		else:
			show_notification()
	)
	

#func show_advancement(title: String, description: String) -> void:
	#$Notifications/Achievements/Title.text = title
	#$Notifications/Achievements/Description.text = description
	#$Notifications/Achievements.visible = true
	#
	#print("Showing advancement")
	#
	#advancement_delete_timer.start(3.0)

func update_max_mana() -> void:
	var max_mana = Magic.maxMana
	# I accedentally managed to hide the mana bar when infinite, neat
	if Magic.infinite_mana: max_mana = 99999999999
	$BottomLeftUI/HBoxContainer/Mana.max_value = max_mana
	@warning_ignore("narrowing_conversion")
	$BottomLeftUI/HBoxContainer/Mana.custom_minimum_size.y = (94./100.) * float(max_mana)
