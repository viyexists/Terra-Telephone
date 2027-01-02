extends Node

## Set to true to enable pressing ` to have a debug screen
const debug: bool = false

var player: Player

## Is the player immune to damage? Used when the level ends so the player doesn't die when they finish.
var player_immune: bool = false
var nextNum: int = 0
var player_inventory: Array[int]
var player_radiation: float = 0.0

# a variable to check wheather player wants to attavk when pressing mouse since violence is not alwyas the answer :<
var player_attack : bool = true
var check_vanish : bool = false

var current_stage: int = 0
var current_stage_node: Node
var pending_spawn: Variant = null

# Handles smooth audio switching
var volume: float = 100.0
var audio_player: AudioStreamPlayer = AudioStreamPlayer.new()
var audio_player_1: AudioStreamPlayer = AudioStreamPlayer.new()
var audio_player_2: AudioStreamPlayer = AudioStreamPlayer.new()
var current_audio_player: int = 1
var playback: AudioStreamPlaybackPolyphonic

var cached_sounds: Dictionary[String, Resource] = {}

func next_stage() -> int:
	return (current_stage + 1) % len(levels)

# Is player in dialogue?
# Remember to remove this/ to set this as false after player dialogue is over 
var player_speaking: bool = false

## The location of the place to return to; used for the arrow to point towards
var base_position: Vector2

## Where to return the player to (position wise) on subarea exit
var return_position: Array[Dictionary] = []

## All the achievements the player gets
var achievements: Array[Dictionary]

## Queue of notifications to display
var notifications: Array[NotificationPopup.Notification] = []
signal notification_received
func new_notification(title: String, description: String, icon: String = "") -> void:
	notifications.push_back(NotificationPopup.Notification.new(title, description, icon))
	notification_received.emit()

# ~~TODO: Maybe format this into a Dictionary[String, Dictionary] so like "Tutorial": {"path":"res://features/levels/tutorial_stage.tscn", "seeds": 3, "unlocked": true} so that the level name would be the key~~
## level/stage array. Stores the available levels and their status
## A locked stage needs its previous stages completed first.
var levels: Array[Dictionary] = [
	{"name": "Tutorial", "path": "res://features/levels/tutorial_stage.tscn", "seeds": 3, "unlocked": true},
	{"name": "Arrival", "path": "res://features/levels/1.tscn", "seeds": 3, "unlocked": true},
	{"name": "Kiev Oblast", "path": "res://features/levels/2.tscn", "seeds": 5, "unlocked": false},
	{"name": "Dreams..", "path": "res://features/levels/3.tscn", "seeds": 0, "unlocked": false},
	{"name": "The Hand That Feeds You", "path": "res://features/levels/4.tscn", "seeds": 7, "unlocked": false}
	
	# Feel free to move the Kiev Oblast level further down, it's a little bit long
]

var collectables: Array[Dictionary] = [
	{"name": "Yaoi Simulation", "icon": "uid://ub6e0k7wd2nf", "unlocked": false},
	{"name": "Lemion Industries Subsidiary Poster", "icon": "uid://do7evm8rt3rpo", "unlocked": false},
	{"name": "Niko Owl", "icon": "uid://d3y27cbbfsif8", "unlocked": false},
	{"name": "Dewn", "icon": "uid://dmfh87prby8cx", "unlocked": false},
	{"name": "Random Poster", "icon": "uid://b3r0sthpxck2g", "unlocked": false},
	{"name": "Lemion Industries AI Pitch", "icon": "uid://b36bw0gjvt2rc", "unlocked": false},
	{"name": "Re's Employee ID Card", "icon": "uid://caok2kbs1r72d", "unlocked": false},
	{"name": "Polish cow", "icon": "uid://cj5hvxvufmvsv", "unlocked": false}
]
## How many coins the player owns, stored as a int with the two decimal places moved up (100 is 1.00 and 1099 is 10.99)
var coins: int = 0
var infinite_coins: bool = false

## Seeds collected on the current stage
var seeds_collected: int = 0
var fake_seeds_collected: int = 0
## Seeds needed to end the level
var seeds_this_stage: int = 0

@onready var screen_size: Vector2 = get_viewport().get_visible_rect().size

# Menus
@onready var menus: Dictionary = {
	"level_select": preload("res://features/menus/level_select.tscn"),
	"options_menu": preload("res://features/menus/options_menu.tscn"),
	"loading_screen": preload("res://features/menus/loading_screen.tscn"),
	"achievements_menu": preload("res://features/menus/achievements_menu.tscn"),
	"collectables_menu": preload("res://features/menus/collectables.tscn")
}

func _ready() -> void:
	# Set the background to green (so that green doesn't flash on startup)
	RenderingServer.set_default_clear_color(Color.from_rgba8(0x4c, 0x82, 0x33))
	setup_audio()
	return

	# Load previous session
	var config: ConfigFile = ConfigFile.new()
	if config.load("user://game_save.cfg") == OK:
		# @Nullable, do not add type
		var unlocked_stages = config.get_value("", "unlocked_stages")
		if unlocked_stages != null:
			for entry in (unlocked_stages as Dictionary[String, bool]):
				for level in levels:
					if level.get("name") == entry:
						level.set("unlocked", unlocked_stages[entry])
		coins = config.get_value("", "coins", 0)
		achievements = config.get_value("", "achievements", [] as Array[Dictionary])
		collectables = config.get_value("", "collectables", collectables)
		Items.bought_items = config.get_value("", "items", [] as Array[int])

## Adds a achievement if not already awarded
func trigger_safe_achievement(title: String, description: String) -> void:
	print("Attempted to get advancement")
	
	if not has_achievement(title, description):
		trigger_achievement(title, description)

## Adds a achievement (doesn't care whether or not its already been added)
func trigger_achievement(title: String, description: String) -> void:
	print("Got advancement")
	
	award_achievement(title, description)
	
	#var current = get_tree().current_scene
	new_notification("ACHEIVEMENT!! " + title, description)

## Checks whether or not this achievement has already been awarded
func has_achievement(title: String, description: String) -> bool:
	for achievement in achievements:
		if achievement.title == title and achievement.description == description:
			return true
	return false

## Adds the achievement and puts it into the savefile
func award_achievement(title: String, description: String) -> void:
	print("Saving advancement")
	achievements.append({"title": title, "description": description, "time": Time.get_unix_time_from_system()})
	save_game()

func save_game() -> void:
	var config: ConfigFile = ConfigFile.new()
	var unlocked_stages: Dictionary[String, bool] = {}
	for level in levels:
		unlocked_stages.set(level.get("name"), level.get("unlocked"))
	config.set_value("", "unlocked_stages", unlocked_stages)
	config.set_value("", "coins", coins)
	config.set_value("" ,"achievements", achievements)
	config.set_value("" ,"collectables", collectables)
	config.set_value("", "items", Items.bought_items)
	config.save("user://game_save.cfg")

func coin_collected() -> void:
	coins += 100
	trigger_safe_achievement("Coins!", "Collect a coin")
	save_game()

func seed_collected() -> void:
	trigger_safe_achievement("Seeds!", "Collect a seed")
	seeds_collected += 1
	player.show_seed_collected()

# for lore reasons this is a function to collect fake seeds, and bc I'm lazy and this seemed the easist way to do it...
func fake_seed_collected() -> void:
	trigger_safe_achievement("Tricked!", "Collect a FAKE seed")
	fake_seeds_collected += 1
	print(Global.fake_seeds_collected)
	player.show_fake_seed_collected()

func collectable_collected(id: int) -> void:
	trigger_safe_achievement("Shiny!", "Find a collectable")
	collectables[id].unlocked = true
	player.show_collectable_collected(id)

# Load new scene resetting current seed and level seed count
# Used for going into new levels
func load_new_scene_reset_seeds(scene_to_load: String, scene_came_from: Node) -> void:
	seeds_collected = 0
	load_new_scene(scene_to_load, scene_came_from)

# Loads a new scene without resetting current seed and level seed count
# Used for subareas
func load_new_scene(scene_to_load: String, scene_came_from: Node) -> void:
	print(coins)
	_drop_parked()
	var loading_screen: CanvasLayer = menus["loading_screen"].instantiate()
	loading_screen.scene_to_change_to = scene_to_load
	get_tree().change_scene_to_node(loading_screen)
	scene_came_from.queue_free()

func _drop_parked() -> void:
	for entry in return_position:
		if is_instance_valid(entry.get("node")):
			entry.node.queue_free()
		for parked in entry.subarea.values():
			if is_instance_valid(parked):
				parked.queue_free()
	return_position.clear()
	pending_spawn = null

func _entry_for(outer: Node):
	for entry in return_position:
		if entry.node == outer:
			return entry
	return null

func _show_scene(node: Node) -> void:
	get_tree().root.add_child(node)
	get_tree().current_scene = node
	var found = node.find_child("Player", true, false)
	if found is Player:
		player = found

func enter_subarea(path: String, from: Node) -> void:
	var entry = _entry_for(from)
	if entry == null:
		entry = {"scene": from.scene_file_path, "node": from, "pos": Vector2.ZERO, "subarea": {}, "inside": false}
		return_position.push_back(entry)
	entry.pos = player.global_position
	entry.inside = true
	get_tree().root.remove_child(from)
	var key = ResourceUID.ensure_path(path)
	if is_instance_valid(entry.subarea.get(key)):
		var parked: Node = entry.subarea[key]
		entry.subarea.erase(key)
		_show_scene.call_deferred(parked)
		change_song(parked)
		return
	var loading_screen: CanvasLayer = menus["loading_screen"].instantiate()
	loading_screen.scene_to_change_to = path
	get_tree().root.add_child(loading_screen)

func exit_subarea(from: Node) -> void:
	for i in range(return_position.size() - 1, -1, -1):
		var entry: Dictionary = return_position[i]
		if not entry.inside: continue
		
		entry.inside = false
		entry.subarea[from.scene_file_path] = from
		get_tree().root.remove_child(from)
		_show_scene.call_deferred(entry.node)
		change_song(entry.node)
		return
	push_warning("No return :<")

# These 2 functions change songs between 2 scenes
func fade_in_or_out(fading_audio_player: AudioStreamPlayer, is_in: bool, duration: float = 1.5) -> void:
	var tween := fading_audio_player.create_tween()
	var start_linear := 0.0001 if is_in else clampf(db_to_linear(fading_audio_player.volume_db), 0.0001, 1.0)
	var end_linear := db_to_linear(remap(volume, 0.0, 100.0, -80.0, -15.0)) if is_in else 0.0001

	fading_audio_player.volume_db = linear_to_db(start_linear)
	tween.tween_method(func(val: float) -> void: fading_audio_player.volume_db = linear_to_db(val), start_linear, end_linear, duration)
	if not is_in: tween.tween_callback(fading_audio_player.stop)

func update_audio_players(new_song: Resource):
	if Global.current_audio_player == 1:
		Global.current_audio_player = 2;
		Global.audio_player_2.stream = new_song
		fade_in_or_out(Global.audio_player_1, false)
		fade_in_or_out(Global.audio_player_2, true)
		Global.audio_player_2.play()
	else:
		Global.current_audio_player = 1;
		Global.audio_player_1.stream = new_song
		fade_in_or_out(Global.audio_player_1, true)
		fade_in_or_out(Global.audio_player_2, false)
		Global.audio_player_1.play()

func change_song(root_node: Node):
	if Global.audio_player_1.get_parent() == null:
		get_tree().root.add_child(Global.audio_player_1)
		get_tree().root.add_child(Global.audio_player_2)
	else:
		Global.audio_player_1.reparent(get_tree().root)
		Global.audio_player_2.reparent(get_tree().root)

	Global.update_audio_players(root_node.get_meta("song") if root_node.get_meta("song") != null else load("res://assets/music-sfx/sfx/silence.ogg"))

# New audio system that can support multiple sfx at once (2 functions)
func setup_audio() -> void:
	if audio_player == null: return
	if audio_player.get_parent() == null: add_child(audio_player)
	if not (audio_player.stream is AudioStreamPolyphonic):
		var poly = AudioStreamPolyphonic.new()
		poly.polyphony = 16
		audio_player.stream = poly
	if not audio_player.playing: audio_player.play()
	playback = audio_player.get_stream_playback() as AudioStreamPlaybackPolyphonic

func play_sound(sound_path: String) -> void:
	var stream
	if playback == null or sound_path.is_empty(): return

	if cached_sounds.has(sound_path):
		stream = cached_sounds[sound_path]
	else:
		var loaded_sound = load(sound_path) as AudioStream
		stream = loaded_sound
		cached_sounds[sound_path] = loaded_sound
	if stream != null: playback.play_stream(stream, 0.0, 0.0, 1.0)