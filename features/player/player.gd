@tool
class_name Player
extends CharacterBody2D

## Sent when we want to delete this stage e.g death or continuing
signal end_stage
signal reached_balloon

var max_health: float = 10
var moving_to_balloon: bool = false
var target: Vector2
var levelBalloon: Base

@onready var ui: UI = $UI

# Debug
@export var vignette_enabled: bool = true:
	set(v):
		vignette_enabled = v
		# Annoying when you're trying to see stuff in the map, debug only
		# or to be used on really bright maps where the vignette doesn't fit
		$UI/TextureRect.visible = vignette_enabled

## How fast the player walks. This is occasionally modified by external sources.
@export var walk_speed: float = 800.0
@export var sprint_speed: float = 1020.0
@export var health: float
@export var camera_x_offset: float = 0.0
@export var camera_y_offset: float = 0.0

# The player body and clothes are separate sprites.
@onready var player_body: AnimatedSprite2D = $Sprite/PlayerBody
@onready var player_clothes: AnimatedSprite2D = $Sprite/PlayerClothes

## Player sound effects 
@onready var audio_player: AudioStreamPlayer = $AudioPlayer
@onready var cam: Camera2D = $Camera2D

## If the controls are inverted, up is down, right is left, etc.
## This is caused when you obtain a certain item.
var speed: float = 0.0
var is_controls_inverted: bool = false
var is_dead: bool = false

func _ready() -> void:
	$Camera2D.offset.x = camera_x_offset
	$Camera2D.offset.y = camera_y_offset
	if Engine.is_editor_hint(): return
	play_animation(AnimationType.IDLE)
	$UI.visible = true
	Global.player = self
	Global.player_immune = false
	health = max_health
	$ArrowToBase.hide()
	$SeedLabel.hide()
	
	use_items()
	
	# Subarea handling
	if Global.pending_spawn != null:
		global_position = Global.pending_spawn
		Global.pending_spawn = null
		$Camera2D.reset_smoothing()

func _process(_delta: float) -> void:
	if not Engine.is_editor_hint(): $ArrowToBase.look_at(Global.base_position)

func _physics_process(delta: float) -> void:
	if Engine.is_editor_hint(): return
	if moving_to_balloon:
		play_animation(AnimationType.WALK)
		global_position = global_position.move_toward(target, speed)
		
		if global_position.distance_to(target) < 2.0:
			global_position = target
			play_animation(AnimationType.IDLE)
			reached_balloon.emit()
		return
	var input_direction: Vector2 = Input.get_vector("left", "right", "up", "down")
	
	if is_controls_inverted:
		input_direction *= -1
	
	var sprint: bool = Input.is_action_pressed("sprint")
	if sprint:
		speed = sprint_speed
		Global.trigger_safe_achievement("Sprint", "Use sprint")
	else:
		speed = walk_speed
	
	velocity = input_direction * speed
	
	if input_direction.x > 0:
		flip_sprite(false)
	elif input_direction.x < 0:
		flip_sprite(true)
		
	play_animation(AnimationType.IDLE if velocity == Vector2.ZERO else AnimationType.WALK)
	
	move_and_slide()
	
	if Global.player_radiation > 100.0:
		take_damage(0.003 * Global.player_radiation * delta) # Radiation damage
		Global.trigger_safe_achievement("Radiation Damage", "Take radiation damage")

enum AnimationType {
	IDLE, WALK
}
var animations: Array[String] = ["idle", "walk"]

func play_animation(type: Player.AnimationType) -> void:
	player_body.play(animations[type])
	player_clothes.play(animations[type])

func flip_sprite(flipped: bool) -> void:
	if flipped:
		#player_body.flip_h = true
		#player_clothes.flip_h = true
		$Sprite.scale.x = -1
	else:
		#player_body.flip_h = false
		#player_clothes.flip_h = false
		$Sprite.scale.x = 1

func toggle_base_arrow(on: bool) -> void:
	if on: $ArrowToBase.show()
	else: $ArrowToBase.hide()

func take_damage(damage_taken: float) -> void:
	if Global.player_immune: return
	
	# Take damage effect
	var tween: Tween = get_tree().create_tween()
	tween.tween_property(self, "modulate", Color(1.0, 0.586, 0.525, 1.0), 0.1)
	tween.tween_property(self, "modulate", Color.WHITE, 0.1)
	tween.tween_property(self, "modulate", Color(1.0, 0.534, 0.469, 1.0), 0.1)
	tween.tween_property(self, "modulate", Color.WHITE, 0.1)
	Global.play_sound("res://assets/music-sfx/sfx/hit.wav")
	
	$Camera2D.add_trauma(10)
	
	health -= damage_taken
	if health <= 0: die()

func die() -> void:
	if is_dead:
		return
	is_dead = true
	Global.trigger_safe_achievement("Die", "Die in a level")
	$Hitbox.set_deferred("monitoring", false)
	$Hitbox.set_deferred("monitorable", false)
	var tween: Tween = get_tree().create_tween()
	tween.tween_property(self, "rotation", 6*PI, 1)
	tween.parallel().tween_property($Sprite, "position", Vector2(1000, 1000), 1)
	await tween.finished
	self.hide()
	self.set_physics_process(false)
	end_stage.emit()
	Global.coins = 0
	Items.bought_items.clear()

func show_seed_collected() -> void:
	$SeedLabel.show()
	await get_tree().create_timer(2).timeout
	$SeedLabel.hide()

func show_collectable_collected(id: int):
	Global.new_notification("Collectable found!", Global.collectables[id].name)
	#$CollectLabel.text = "You collected a " + name + " collectable!"
	#$CollectLabel.show()
	#await get_tree().create_timer(4).timeout
	#$CollectLabel.hide()
	
func show_fake_seed_collected() -> void:
	$FakeSeedLabel.show()
	await get_tree().create_timer(2).timeout
	$FakeSeedLabel.hide()

# Set target for moving to the balloon
# Actually moves in _process
func go_to_balloon(balloon: Base) -> Vector2:
	levelBalloon = balloon
	
	for point: int in [1, 2]:
		var posA: Vector2 = levelBalloon.get_node("Start/Left" if point == 1 else "End/Left").global_position
		var posB: Vector2 = levelBalloon.get_node("Start/Right" if point == 1 else "End/Right").global_position
		
		target = posA if global_position.distance_squared_to(posA) <= global_position.distance_squared_to(posB) else posB 
		z_index = 20 if point == 1 else 1
		
		flip_sprite(global_position.direction_to(target).x < 0)
			
		self.get_node("CollisionShape2D").set_deferred("disabled", true)
		moving_to_balloon = true
		
		Global.trigger_safe_achievement("Level Beater", "Beat a level")
		
		while global_position.distance_to(target) > 2.0:
			await get_tree().physics_frame
		
		global_position = target
		# moving to balloon isnt set to false to prevent player inputs
		# this should've been called from base.gd as part of the finishing animation stuff
		play_animation(AnimationType.IDLE)
	return target

# This function was written by john
func walk_path(points: Array[Vector2], z_during: int = -1, z_after: int = -1, z_path: Array[int] = []) -> void:
	get_node("CollisionShape2D").set_deferred("disabled", true)
	if z_during != -1: z_index = z_during
	for i: int in points.size():
		if i < z_path.size(): z_index = z_path[i]
		target = points[i]
		flip_sprite(global_position.direction_to(points[i]).x < 0)
		moving_to_balloon = true
		while global_position.distance_to(target) > 2.0:
			await get_tree().physics_frame
	moving_to_balloon = false
	play_animation(AnimationType.IDLE)
	get_node("CollisionShape2D").set_deferred("disabled", false)
	if z_after != -1: z_index = z_after

## Camera zoom function with tween
func cam_zoom(target_zoom: Vector2, time: float) -> void:
	var tween: Tween = get_tree().create_tween()
	tween.tween_property(cam, "zoom", target_zoom, time)

# DEPRECATED
# Was a TODO but retrying a level just uses die() which brings you back to the main menu
# die() is fine but this can be continued if you want to use respawn
func respawn() -> void:
	# Resetting everything that was changed
	$Hitbox.set_deferred("monitoring", true)
	$Hitbox.set_deferred("monitorable", true)
	$Sprite.position = Vector2.ZERO
	$Sprite.rotation = 0
	self.show()

func clear_item_effects() -> void:
	speed = 5.5
	is_controls_inverted = 0
	Magic.maxMana = 100

func use_items() -> void:
	clear_item_effects()
	# Applying the shop item effects
	for item: int in Items.bought_items:
		match Items.all_items[item][Items.ITEM_EFFECT]:
			"slowness": speed /= 2
			"super speed": speed *= 2
			"inverted controls": is_controls_inverted = true
			"increase max mana": Magic.update_max_mana(Magic.maxMana + 25)
			"give random spell": Magic.collect_grimoire(["Shove"].pick_random())
