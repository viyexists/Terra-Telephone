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
			cam.set_zoom(0.1,0.1)
			air.play(2)
			base_fade.play("base_fade")
			i += 1
			await base_fade.animation_finished
			base.queue_free()
			
