extends Marker2D

@export var tomato: PackedScene
@export var attack_marker: Sprite2D #Marker2D
var current_attack = 'tomato'
var tomato_cooldown = 0.35
var charged_tomato_cooldown = 0.7
var current_cooldown = 0.0
var mana_cost = 2
var holding_attack_length = 0.0
var holding_attack = 0.0
# Player literally spawns tomatoes out of thin air so I decided to have it use mana
# Also made it fire faster (1.0 -> 0.35)

# Handles holding attack or just tapping it
func _input(event: InputEvent) -> void:
	if current_cooldown <= 0.0 and Global.player_attack == true:
		if event.is_action_pressed("attack"):
			holding_attack = true
		elif event.is_action_released("attack"):
			holding_attack = false
			if holding_attack_length <= 0.75:
				attack(current_attack)
			else:
				attack(current_attack, true)
			holding_attack_length = 0.0

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	var charge_bar: ProgressBar = Global.player.find_child("ChargeBar")	
	if holding_attack: holding_attack_length += delta

	charge_bar.value = holding_attack_length
	charge_bar.visible = holding_attack_length > 0.0
	current_cooldown -= delta

func attack(_a, powered: bool = false) -> void:
	var current_mana_cost = mana_cost
	if powered: current_mana_cost *= 3
	if Magic.mana < mana_cost: return
	var t = tomato.instantiate()
	t.global_position = self.global_position
	t.source = self.global_position
	t.target = get_global_mouse_position()
	if powered:
		t.speed = 2.0
		t.knockback_modifier = 30
		t.scale = t.scale * 2.5
		t.charged = true
	if Global.current_stage_node: Global.current_stage_node.add_child(t)
	current_cooldown = tomato_cooldown if !powered else charged_tomato_cooldown
	Magic.mana -= current_mana_cost
