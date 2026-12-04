extends Base

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Global.base_position = self.global_position
	
	var player = get_parent().get_node("Player")
	await get_tree().process_frame
	player.set_physics_process(false)
	player.flip_sprite(true)
	#added this check the prev levels didnt have since ion need enemies this time
	##remove it if you need enemies it owuld be redundant
	if get_parent().get_node_or_null("Enemies") != null:
		for enemy in get_parent().get_node("Enemies").get_children():
			enemy.speed = 0
	
	$Ratticus.play("angry")
	await $SpeechEngine.say("PONCHO LISTEN TO ME", true)
	await $SpeechEngine.say("HEIDI SAID THERE WERE SEEDS INSIDE THE POWER PLANT", true)
	await $SpeechEngine.say("IT'S A LITTLE BIT RUN DOWN BUT YOU'LL MAKE DO", true)
	
	player.set_physics_process(true)
	

	await $SpeechEngine.say("ALSO DO NOT PRESS AN 'A ZED 5'", true)
	await $SpeechEngine.say("IT'S RADIOACTIVE SO HURRY", true)
	await $SpeechEngine.say("RETURN HERE WHEN YOU ARE FINISHED", true)
