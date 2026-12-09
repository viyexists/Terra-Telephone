extends Node2D

@onready var label: Label = $Label
@onready var inrange :bool =false
var ballon = preload('uid://bj0xxomj40jgt')
const book = preload("uid://5xcc2onwmda3")
@onready var base: Base = $"../Base"



# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	if inrange ==true:
		if Input.is_action_just_pressed("interact") and Global.player_speaking==false:
			label.visible = false
			Global.player_attack = false
			Global.player_speaking = true
			DialogueManager.show_dialogue_balloon_scene(ballon,book,"start")
			await  DialogueManager.dialogue_ended
			Global.player_attack=true
			Global.player_speaking = false


func _on_area_2d_body_entered(body: Node2D) -> void:
	if not body is Player :
		return
	label.visible=true
	inrange = true

		


func _on_area_2d_body_exited(body: Node2D) -> void:
	if not body is Player :
		return
	label.visible=false
	inrange = false
