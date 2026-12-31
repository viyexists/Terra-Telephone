## Container for magic stuff
extends Node

signal magic_update
signal mana_update
signal max_mana_update
# TODO: Menu to switch magic between slots
# TODO: MAYBE adding spells into heidi's shop
# These TODOs are listed within `docs/Magic.md` as well,
# If you've completed any of them, please update the TODO items accordingly

# Slots which are not [1, 2] aren't usable in game
# Players can only hold two spells at once
# Other spells are just...in inventory i guess
# Don't modify the slot field as it can mess up grimoir collection
var spells: Dictionary[String, Spell] = {
	"Turn Oranges into Apples": new_spell(
		"res://assets/custom/orangetoappleicon.png",
		TurnOrangeTreesIntoAppleTrees,
		5,
		2.0,
		TurnOrangeTreesIntoAppleTreesCheck
	),
	"Shove": new_spell(
		"res://assets/terra_assets/sprites/environment/cloud3.webp",
		Shove,
		15,
		7.5
	),
	"Ghost Mode": new_spell(
		"res://assets/custom/Ghost.png", #placeholder
		GhostMode,
		20,
		10.0,
	),
	"Dice": new_spell(
		"res://assets/custom/Dice.png", #placeholder
		Dice,
		10,
		5.0,
	),
	"TP To Base": new_spell(
		"res://assets/custom/Teleport.png", #placeholder
		BaseTP,
		5,
		20.0,
	)
}

class Spell:
	var icon: String
	var function: Callable
	var mana: int
	## In seconds
	var cooldown: float
	var check_castable: Callable
	var unlocked: bool
	var slot: int
	
	var _cooldownTimer: Timer = Timer.new()
	
	func _init(_icon: String, _function: Callable, _mana: int, _cooldown: float, _check_castable: Callable = func():return true, _unlocked: bool = false, _slot: int = 0) -> void:
		self.icon = _icon
		self.function = _function
		self.mana = _mana
		self.cooldown = _cooldown
		self.check_castable = _check_castable
		self.unlocked = _unlocked
		self.slot = _slot
		
		self._cooldownTimer.wait_time = self.cooldown
		self._cooldownTimer.one_shot = true
func new_spell(_icon: String, _function: Callable, _mana: int, _cooldown: float, _check_castable: Callable = func():return true, _unlocked: bool = false, _slot: int = 0) -> Spell:
	var spell = Spell.new(_icon, _function, _mana, _cooldown, _check_castable, _unlocked, _slot)
	add_child(spell._cooldownTimer)
	return spell

## Returns the spell in a given slot
func spell_in_slot(slot: int):
	for spell: Spell in spells.values():
		if spell.slot == slot:
			return spell

var mana: float = 100.0
var maxMana: float = 100.0
var infinite_mana: bool = false
var experience: float = 0.0 # Invisible to the player, used with stuff like items
							# The more experience, the less mana the player spends on spells

# If any spells are unlocked (faster to access than looping through EVERY spell)
var unlocked: bool = false

# Literally just unlocks it in there this did not need a separate function
# But conventions from `coin.gd` made me do it
func collect_grimoire(spell_name: String) -> void:
	var spell: Spell = spells[spell_name]

	Items.all_items[6][Items.FOR_SALE] = true # Grimoires for sale
	if spell.unlocked: return
	var highestSlot: int = -INF
	for spellf: Spell in spells.values(): # spell was already used so i just labeled it spellf
		if spellf.slot > highestSlot:
			highestSlot = spellf.slot
	highestSlot += 1
	spell.unlocked = true
	spell.slot = highestSlot
	unlocked = true
	magic_update.emit()
	
	Global.new_notification("New spell unlocked!", spell_name, "res://assets/custom/grimoire_temp.png")

# Actions for magic
func _input(event: InputEvent) -> void:
	if event.is_action_pressed("activate_magic"):
		var spell = spell_in_slot(1)
		if spell != null and spell.unlocked:
			cast_spell(spell)
		#for spell: String in spells:
			#if spells[spell].slot == 1 and spells[spell].unlocked:
				#cast_spell(spell)
	
	if event.is_action_pressed("switch_magic"):
		print("switched")
		for spell in spells.values():
			if spell.slot == 1 and spell.unlocked:
				spell.slot = 2
				magic_update.emit()
			elif spell.slot == 2 and spell.unlocked:
				spell.slot = 1
				magic_update.emit()

func _process(dt: float) -> void:
	mana = min(mana + 0.5 * (1.0 + experience) * dt, maxMana)
	mana_update.emit()

## Same as cast_spell but uses the name instead of the object
func cast_spell_by_name(spell_name: String) -> void:
	var spell = spells[spell_name]
	cast_spell(spell)

func cast_spell(spell: Spell) -> void:
	if not spell.unlocked:
		return
	var not_on_cooldown = spell._cooldownTimer.is_stopped()
	var enough_mana = mana >= spell.mana
	var castable = spell.check_castable.call()
	print(not_on_cooldown, spell._cooldownTimer.time_left, enough_mana, castable)
	if not_on_cooldown and enough_mana and castable:
		mana -= spell.mana * (1.0 - experience)
		mana_update.emit()
		spell._cooldownTimer.start()
		
		spell.function.call()

func TurnOrangeTreesIntoAppleTreesCheck() -> bool:
		var nearest: Array = get_nearest_in_group_from_player("orange_tree")
		var orange_tree: Node2D = nearest[0] # node
		var closest_distance: float = nearest[1] # distance
		if orange_tree == null: return false
		if closest_distance > (400.0 * 400.0): return false # compensate for squared distance
		
		return true

# Spell that turns the nearest orange tree into an apple tree
func TurnOrangeTreesIntoAppleTrees() -> void:
		var nearest: Array = get_nearest_in_group_from_player("orange_tree")
		var orange_tree: Node2D = nearest[0] # node
		orange_tree.add_to_group("changing")

		var initial_tree_position: Vector2 = orange_tree.global_position
		var shake_duration: float = 3
		var shake_count: int = 300
		var shake: float = 1.2

		for i: int in range(shake_count):
			if not is_instance_valid(orange_tree):
				return
			
			orange_tree.global_position = initial_tree_position + Vector2(randf_range(-shake, shake), randf_range(-shake, shake))
			shake *= 1.01
			await get_tree().create_timer(shake_duration / shake_count).timeout
		
		# Get and validate orange_tree
		if not is_instance_valid(orange_tree): return
		var parent: Node = orange_tree.get_parent()
		if not is_instance_valid(parent): return
		
		var apple_tree: Node2D = (load("res://features/environment/tree_apple.tscn") as PackedScene).instantiate() as Node2D
		parent.add_child(apple_tree)
		apple_tree.global_position = initial_tree_position
		orange_tree.queue_free()

func get_nearest_in_group_from_player(group: String) -> Array:
	var nearest_node: Node = null
	var shortest_distance: float = INF
	
	for node: Node in get_tree().get_nodes_in_group(group):
		if node is Node2D and not node.get_groups().has("changing"):
			var dist: float = Global.player.global_position.distance_squared_to((node as Node2D).global_position)
			if dist < shortest_distance:
				shortest_distance = dist
				nearest_node = node
	return [nearest_node, shortest_distance]

func Shove() -> void:
	print(Global.current_stage_node.get_tree().get_nodes_in_group("enemies"))
	for enemy: Enemy in Global.current_stage_node.get_tree().get_nodes_in_group("enemies"):
		var knockback: Vector2 = Global.player.global_position.direction_to(enemy.global_position) * 25.
		enemy._knockback += knockback

func GhostMode() -> void:
	var player: Player = Global.player
	var collision_box: CollisionShape2D = player.find_child("CollisionShape2D")
	var hitbox_collision_box: CollisionShape2D = player.find_child("Hitbox").find_child("CollisionShape2D")

	player.modulate = Color.from_rgba8(255, 255, 255, 100)
	collision_box.disabled = true
	hitbox_collision_box.disabled = true
	await get_tree().create_timer(4).timeout
	collision_box.disabled = false
	hitbox_collision_box.disabled = false
	player.modulate = Color.from_rgba8(255, 255, 255, 255)

func Dice() -> void:
	var spell_entity: Spell = spell_in_slot(0)
	var random_number = randi_range(1, 6)

	match random_number:
		1:
			Global.new_notification("Dice Spell", "1: Random mana!")
			mana = randf_range(0.0, maxMana)
		2:
			Global.new_notification("Dice Spell", "2: Halved HP..")
			Global.player.health /= 2.0
		3:
			Global.new_notification("Dice Spell", "3: Ghost Mode")
			GhostMode()
		4:
			Global.new_notification("Dice Spell", "4: Evaporation")
			spell_entity.free()
		5:
			Global.new_notification("Dice Spell", "5: Teleportation")
			var tree_pool = get_tree().get_nodes_in_group("apple_tree") + get_tree().get_nodes_in_group("orange_tree")
			var random_tree = tree_pool.pick_random()
			Global.player.global_position = random_tree.global_position + 100
		6:
			Global.new_notification("Dice Spell", "6: Reroll")
			spell_entity._cooldownTimer.stop()

func BaseTP():
	Global.player.global_position = Global.base_position + Vector2(0, 100)

## Increases max mana
func update_max_mana(max_mana: float) -> void:
	print("in Magic: max=", max_mana)
	maxMana = max_mana
	mana = maxMana
	if infinite_mana: mana = 99999999999
	else: mana = maxMana
	mana_update.emit()
	max_mana_update.emit()
