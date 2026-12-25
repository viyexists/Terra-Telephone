## Container for magic stuff
extends Node

signal magic_update
signal mana_update
signal max_mana_update
# TODO: Menu to switch magic between slots
# TODO: UI to indicate to the player a grimoire has been picked up 
# TODO: MAYBE adding spells into heidi's shop
# These TODOs are listed within `docs/Magic.md` as well,
# If you've completed any of them, please update the TODO items accordingly

# "NAME": {"icon": path, "cooldown": float, "unlocked": bool, "slot": int}
# Slots which are not [1, 2] aren't usable in game
# Players can only hold two spells at once
# Other spells are just...in inventory i guess
# Please put the slot as 0 initially, otherwise it will probably break grimoire collection
var spells: Dictionary[String, Variant] = {
	"Turn Oranges into Apples": {
		"icon": "res://assets/custom/orangetoappleicon.png",
		"cooldown": 2.0, # seconds
		"unlocked": false,
		"slot": 0,
		"function": TurnOrangeTreesIntoAppleTrees,
		"mana": 5
	}
}

var mana: float = 100.0
var maxMana: float = 100.0
var infinite_mana: bool = false
var experience: float = 0.0 # Invisible to the player, used with stuff like items
							# The more experience, the less mana the player spends on spells

# If any spells are unlocked (faster to access than looping through EVERY spell)
var unlocked: bool = false

# Literally just unlocks it in there this did not need a separate function
# But conventions from `coin.gd` made me do it
func collect_grimoire(spell: String) -> void:
	if spells[spell].unlocked: return
	var highestSlot: int = -INF
	for spellf in spells.values(): # spell was already used so i just labeled it spellf
		if spellf.slot > highestSlot:
			highestSlot = spellf.slot
	highestSlot += 1
	spells[spell].unlocked = true
	spells[spell].slot = highestSlot
	unlocked = true
	magic_update.emit()

# Actions for magic
func _input(event: InputEvent) -> void:
	if event.is_action_pressed("activate_magic"):
		for spell: String in spells:
			if spells[spell].slot == 1 and spells[spell].unlocked:
				spells[spell].function.call()
	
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

# Spell that turns the nearest orange tree into an apple tree
func TurnOrangeTreesIntoAppleTrees() -> void:
	if not spells["Turn Oranges into Apples"].unlocked: return
	if not is_instance_valid(spells["Turn Oranges into Apples"].get("cooldownTimer")):
		var timer: Timer = Timer.new()
		timer.wait_time = spells["Turn Oranges into Apples"]["cooldown"]
		timer.one_shot = true
		add_child(timer)
		spells["Turn Oranges into Apples"]["cooldownTimer"] = timer
	if spells["Turn Oranges into Apples"]["cooldownTimer"].is_stopped():
		if mana < spells["Turn Oranges into Apples"].mana and not infinite_mana: return
		var nearest: Array = get_nearest_in_group_from_player("orange_tree")
		var orange_tree: Node2D = nearest[0] # node
		var closest_distance: float = nearest[1] # distance
		if orange_tree == null: return
		if closest_distance > (400.0 * 400.0): return  # compensate for squared distance
		orange_tree.add_to_group("changing")
		mana -= spells["Turn Oranges into Apples"].mana * (1.0 - experience) # Subtract some mana
		mana_update.emit()
		spells["Turn Oranges into Apples"]["cooldownTimer"].start()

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

## Increases max mana
func update_max_mana(max: int) -> void:
	print("in Magic: max=", max)
	maxMana = max
	mana = maxMana
	if infinite_mana: mana = 99999999999
	else: mana = maxMana
	mana_update.emit()
	max_mana_update.emit()
