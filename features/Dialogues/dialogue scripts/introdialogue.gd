extends Node

@onready var chain: AudioStreamPlayer = $"../Backgrouond/ColorRect/AudioStreamPlayer"

@onready var dark: ColorRect = $"../Backgrouond/ColorRect"
@onready var animation_player: AnimationPlayer = $"../Backgrouond/ColorRect/AnimationPlayer"
var fade_in = preload("uid://bj0ukvtof84t7")


func _no_dark() -> void:
	animation_player.play("fadeout")
	
##dialogues for the scene , look up dialogue manager addon documentaion for details
func _dialogue():
	DialogueManager.show_dialogue_balloon(fade_in)
	await  DialogueManager.dialogue_ended
	_no_dark()
	chain.play()
# Called every frame. 'delta' is the elapsed time since the previous frame.

func _ready():
	_dialogue()
