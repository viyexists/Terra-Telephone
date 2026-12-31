class_name Base
extends Obstacle

## Sent when we want to move on e.g got all seeds
signal end_stage

var ended_stage: bool = false
var tween_end_offset: Vector2 = Vector2(1500, -5000)

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Global.base_position = self.global_position
	
	$Ratticus.play("angry")
	$SpeechEngine.say("YOU REMEMBER YOUR MISSION, RIGHT?")
	$SpeechEngine.say("GET THE SEEDS. AVOID THE ENEMY.")
	$SpeechEngine.say("RETURN HERE WHEN YOU ARE FINISHED.")

# Back, Ratticus, Front
const behind = [5, 6, 7]
const inside = [-5, -3, 10]
const front = [-7, -6, -5]

func _process(_delta: float) -> void:
	var layers: Array
	if ended_stage:
		layers = inside
	elif Global.player.global_position.y < global_position.y:
		layers = behind
	else:
		layers = front
	$BalloonBack.z_index = layers[0]
	$Ratticus.z_index = layers[1]
	$BalloonFront.z_index = layers[2]

func _on_area_2d_body_entered(body: Node2D) -> void:
	if body == Global.player:
		if (Global.seeds_collected >= Global.seeds_this_stage and not ended_stage) || true:
			ended_stage = true
			var player_target = await Global.player.go_to_balloon(self)
			$SpeechEngine.say("FINALLY, YOU GOT THE SEEDS. LET'S LEAVE, QUICK", true)
			await get_tree().create_timer(1).timeout
			get_parent().add_sibling(load("res://features/stages/level_complete_screen.tscn").instantiate())
			Global.player_immune = true
			
			var new_tween = create_tween()
			new_tween.set_parallel(true)
			new_tween.set_trans(Tween.TRANS_CUBIC)
			new_tween.set_ease(Tween.EASE_IN)
			
			new_tween.tween_property(self, "global_position:x", self.global_position.x + tween_end_offset.x, 3)
			new_tween.tween_property(self, "global_position:y", self.global_position.y + tween_end_offset.y, 5)
			new_tween.tween_property(Global.player, "global_position:x", player_target.x + tween_end_offset.x, 3)
			new_tween.tween_property(Global.player, "global_position:y", player_target.y + tween_end_offset.y, 5)

			await get_tree().create_timer(3).timeout
			end_stage.emit()
		else:
			if ended_stage: return
			$SpeechEngine.say("PONCHO! WHAT ARE YOU DOING? GET ME THE SEEDS, QUICK!!")
			$SpeechEngine.say("WELL WHAT ARE YOU WAITING FOR?")
			$SpeechEngine.say("GET ON IT AND DON'T LET IT CATCH YA")
