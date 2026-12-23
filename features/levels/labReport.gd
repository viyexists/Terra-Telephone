extends Node2D

@onready var label: Label = $Label
@onready var inrange: bool = false

# TODO: What are these ?!? (use the res://names)
var ballon = preload('uid://bj0xxomj40jgt')
const books = [
	preload("uid://c0d6b4piptkyb"),
	preload("uid://bik212ua3bmsf"),
	preload("uid://nc6uxaxjhfsi"),
	preload("uid://dms0d7aywlc2g"),
	preload("uid://du6n8s34uwr8r"),
	preload("uid://gtjvs4wwfpn1"),
	preload("uid://b5awmvvajgh71")
	]
const badfox = preload("uid://c1moaxe27sca7")
# yes i did this bc I am lazy

	


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	if inrange == true:
		var main_scene := get_tree().current_scene
		
		if Input.is_action_just_pressed("interact") and Global.player_speaking==false:
			var book = books[Global.nextNum]
			label.visible = false
			Global.player_attack = false
			Global.player_speaking = true
			main_scene.get_node("Enemies").process_mode = Node.PROCESS_MODE_DISABLED
			DialogueManager.show_dialogue_balloon_scene(ballon, book, "start")
			await DialogueManager.dialogue_ended
			Global.nextNum =  Global.nextNum + 1
			Global.player_attack=true
			Global.player_speaking = false
			get_tree().paused = false
			remove_child($interac)
			Global.check_vanish = true
			var enemy := badfox.instantiate() # or your label scene
			main_scene.get_node("Enemies").process_mode = Node.PROCESS_MODE_ALWAYS
			main_scene.get_node("Enemies").add_child(enemy)



func _on_area_2d_body_entered(body: Node2D) -> void:
	if not body is Player:
		return
	$Label.visible = true
	inrange = true
	


func _on_area_2d_body_exited(body: Node2D) -> void:
	if not body is Player:
		return
	$Label.visible = false
	inrange = false
