extends CharacterBody2D
class_name Enemy

## The type of enemy
@export var type:String = 'blargh'
## Speed of the enemy, player default is 800.0
@export var speed: float = 600.0

## Spam these 2 values with 9's for the old linear movement
@export var acceleration: float = 99999.0
@export var friction: float = 99999.0

## internal: The number of areas the player is in
var _player_in_area: int = 0

# internal knockback tracker
var _knockback: Vector2 = Vector2.ZERO

## How quickly the enemy recovers from knockback
@export var knockback_resistance: float = 1.0


@export_category("Attacks")
## The list of attacks this enemy can make
## Attack nodes MUST be added for them to be registered
@export var attack_list: Array[EnemyAttack]
## Time in between attack attempts
@export var attack_cooldown: float = 0.5
var current_cooldown = 0.0

# Note that the shark has a z index of 60

func _ready() -> void:
	for attack in attack_list:
		attack.enemy = self


func _physics_process(delta: float) -> void:
	if Global.player == null: return
	
	# Movement
	var player_relative_direction: Vector2 = (Global.player.global_position - global_position).normalized()
	var rate: float = acceleration if player_relative_direction != Vector2.ZERO else friction
	var base_velocity: Vector2 = (velocity - _knockback).move_toward(player_relative_direction * speed, rate * delta)
	velocity = velocity.move_toward(player_relative_direction * speed, friction * delta)
	
	$Sprite.scale.x = 1 if velocity.x >= 0 else -1
	
	# Knockback
	_knockback = _knockback.move_toward(Vector2.ZERO, knockback_resistance * delta)
	velocity = base_velocity + _knockback

	print(Global.player.global_position, global_position)
	move_and_slide()

func _process(delta: float) -> void:
	if _player_in_area and current_cooldown <= 0.0:
		var attack = attack_list.pick_random()
		if attack:
			if attack.attempt_attack():
				current_cooldown = attack_cooldown
	current_cooldown -= delta
