extends CanvasLayer

@onready var options_container: HBoxContainer = $UI/OptionsContainer

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	# For ease of editing
	$BlackBackground.show()
	$UI.hide()
	
	# Opening Animation
	$AnimationPlayer.play("opening_animation")
	await $AnimationPlayer.animation_finished
	
	_randomise_shop_items()
	
	# Start
	$UI.show()
	get_tree().create_tween().tween_property($BlackBackground, "modulate:a", 0, 0.5)
	$SpeechEngine.say("Hello!")
	$SpeechEngine.say("Welcome to my shop! What would you like today?")
	
	for opt: ShopOption in options_container.get_children(true):
		opt.pressed.connect(option_chosen.bind(opt))
	
	$UI/ContinueButton.pressed.connect(func(): 
		# If there is a next stage, otherwise load the main menu
		if Global.current_stage + 1 < Global.levels.size():
			Global.current_stage = Global.next_stage()
			Global.load_new_scene(Global.levels[Global.current_stage].path, self)
		else:
			Global.current_stage = 0
			Global.load_new_scene("res://features/menus/main_menu.tscn", self)
		self.queue_free()
	)
	Global.coins += 1000
	$UI/CoinLabel.text = "Coins: " + Items.stringify_coins(Global.coins)

## Buy a item specified by the option element
func option_chosen(cur_option: ShopOption) -> void:
	if Items.buy(cur_option.id, Global.infinite_coins):
		cur_option.disabled = true
		$UI/CoinLabel.text = "Coins: " + Items.stringify_coins(Global.coins)
	else:
		$SpeechEngine.say("You don't have enough coins to buy this :<", true)
		print("Not enough coins to buy this ")
	cur_option.hide_popup()
	

## Reroll shop items
func _randomise_shop_items() -> void:
	for option: ShopOption in options_container.get_children():
		var random_item: Array = Items.all_items.pick_random()
		#option.title = random_item[Items.NAME]
		#option.cost = random_item[Items.COST]
		#option.image = load(random_item[Items.IMAGE_PATH])
		option.id = range(len(Items.all_items)).pick_random()
		option.update_option()

func _unhandled_key_input(event: InputEvent) -> void:
	if event.is_action_pressed("show_debug"):
		$Debug.visible = not $Debug.visible
