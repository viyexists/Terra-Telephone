extends Node

@onready var chain: AudioStreamPlayer = $"../Backgrouond/ColorRect/AudioStreamPlayer"

@onready var dark: ColorRect = $"../Backgrouond/ColorRect"
@onready var animation_player: AnimationPlayer = $"../Backgrouond/ColorRect/AnimationPlayer"
var fade_in = preload("uid://bj0ukvtof84t7")
@onready var player: Player = $"../Player"

#audiooo
@onready var pop: AudioStreamPlayer = $AudioStreamPlayer

func _no_dark() -> void:
	animation_player.play("fadeout")
	
func eerie():
	pop.play()
	print("it works")
	
##dialogues for the scene , look up dialogue manager addon documentaion for details
func _dialogue():
	player.set_physics_process(false)
	Global.player_attack = false
	DialogueManager.show_dialogue_balloon(fade_in, "start", [self]) #for upcoming terrarians the fade in is te dialogue file name not a variable or somethin
	await  DialogueManager.dialogue_ended
	_no_dark()
	chain.play(1)
	await get_tree().create_timer(2).timeout
	player.set_physics_process(true)
	Global.player_attack=true
	
	
func _ready():
	_dialogue()
