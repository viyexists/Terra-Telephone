extends Node2D

@onready var player: Player = $"../Player"
@onready var text: Label = $Label
@onready var inrange: bool
@onready var anim: AnimationPlayer = $AnimationPlayer
@onready var speaking = Global.player_speaking
@onready var vanish: AudioStreamPlayer = $"../Area2D/AudioStreamPlayer"

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if (inrange == true) :
		if Input.is_action_just_pressed("interact"):
			if speaking == false :
				player.play_idle_animation()
				Global.player_attack = false
				DialogueManager.show_dialogue_balloon(load("res://features/Dialogues/well.dialogue"),"start")
				player.set_physics_process(false)
				speaking =true
				text.visible = false
				await DialogueManager.dialogue_ended
				speaking = false
				anim.play("vanish")
				vanish.play(1.4)
				player.set_physics_process(true)
				await get_tree().create_timer(1).timeout
				Global.player_attack = true
				queue_free()
			else :
				pass


func _on_area_2d_body_entered(body: Node2D) -> void:
	if not body is Player :return
	text.visible = true
	inrange=true
	anim.play("seen")
	
	


func _on_area_2d_body_exited(body: Node2D) -> void:
	if not body is Player : return
	text.visible = false
	inrange = false
