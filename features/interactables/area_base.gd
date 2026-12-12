extends Node
@onready var enterbase :bool
@onready var base_fade: AnimationPlayer = $"../Base/AnimationPlayer"
@onready var i = 0
@onready var base: Base = $"../Base"
@onready var air: AudioStreamPlayer = $AudioStreamPlayer
@onready var player: Player = $"../Player"

@onready var cam = player.get_node("Camera2D")

func _on_area_entered(area: Area2D) -> void:
	if area == Global.player.get_node("Hitbox"):
		if i == 0:
			enterbase = true
			print("entered working")
			player.cam_zoom(Vector2(0.2, 0.2), 0.5)
			player.set_physics_process(false)
			Global.player_attack = false
			player.play_animation(Player.AnimationType.IDLE) #had a bug where runing anime was runnnign  even where player supposed to stay still:skull:
			await get_tree().create_timer(1).timeout
			base_fade.play("base_fade")
			air.play(2)
			i += 1
			await get_tree().create_timer(2).timeout
			player.cam_zoom(Vector2(0.4, 0.4), 0.5)
			player.set_physics_process(true)
			Global.player_attack = true
			base.move_local_x(10000)
			base_fade.play_backwards("base_fade")
			
