extends CanvasLayer

## Set in [method Global.load_new_scene]
var scene_to_change_to: String

# Get element for use
@onready var progress_bar: ProgressBar = $MarginContainer/ProgressBar

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	print("now loading " + scene_to_change_to)
	self.layer = 100
	# Thread loading doesn't work on web
	ResourceLoader.load_threaded_request(scene_to_change_to, "", true)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	# $LoadingLabel.text += ". " # Can be added back later, but redundant
	
	# Get progress through the thread's "loaded" progress
	var progress: Array[float]
	ResourceLoader.load_threaded_get_status(scene_to_change_to, progress)
	progress_bar.value = progress[0]
	
	# If done loading
	if is_equal_approx(progress[0], 1.0):
		set_process(false)
		await get_tree().create_timer(1.0).timeout
		var scene: Node = (ResourceLoader.load_threaded_get(scene_to_change_to) as PackedScene).instantiate()
		if scene is Node2D: (scene as Node2D).z_index = 0
		get_tree().root.add_child(scene)
		if Global.audio_player_1.get_parent() == null:
			get_tree().root.add_child(Global.audio_player_1)
			get_tree().root.add_child(Global.audio_player_2)
		else:
			Global.audio_player_1.reparent(get_tree().root)
			Global.audio_player_2.reparent(get_tree().root)
		get_tree().current_scene = scene
		if scene.get_meta("song") != null: 
			Global.change_song(scene.get_meta("song")) 
		else:
			Global.change_song(load("res://assets/custom/silence.ogg"))
		var tween: Tween = get_tree().create_tween().set_parallel(true)
		tween.tween_property($BlackBackground, "modulate:a", 0, 1.5)
		tween.tween_property(progress_bar, "modulate:a", 0, 1.5)
		tween.tween_property($MarginContainer/LoadingLabel, "modulate:a", 0, 1.5)
		await tween.finished
		queue_free()