extends Control

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	for idx: int in range(Global.levels.size()):
		print(Global.levels)
		var level: Dictionary = Global.levels[idx]
		var b: Button = Button.new()
		b.connect("pressed", func() -> void: _load_level(idx, level.path as String))
		b.custom_minimum_size = Vector2(10,10)
		b.text = '%s - %s' % [idx, level.name]
		%LevelSelect.add_child(b)
	for id: int in range(len(Items.all_items)):
		var item: Array = Items.all_items[id]
		print(item)
		var b: Button = Button.new()
		var i = TextureRect.new()
		i.texture = load(Items.all_items[id][Items.IMAGE_PATH])
		i.custom_maximum_size = Vector2(35, 35)
		i.offset_transform_enabled = true
		i.offset_transform_position = Vector2(2.5, 2.5)
		b.custom_minimum_size = Vector2(40, 40)
		b.connect("pressed", func() -> void: give_item(id))
		b.add_child(i)
		%Items.add_child(b)

func give_item(id: int) -> void:
	Items.buy(id, true)
	Global.player.use_items()
	print(id)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _load_level(level_idx: int, level_path: String)->void:
	Global.load_new_scene_reset_seeds(level_path, self)
	Global.current_stage = level_idx


#func _on_gotolevel_pressed() -> void:
	##%LevelSelectPanel.visible = not %LevelSelectPanel.visible
	#%GotoLevel.folded = not %GotoLevel.folded

func _on_enter_shop_pressed() -> void:
	Global.load_new_scene("res://features/stages/shop.tscn", self)

func _on_infinity_money_pressed() -> void:
	Global.infinite_coins = $MenuBackground2/DashedBorder/Contents/HFlowContainer/VFlowContainer/InfinityMoney.button_pressed


func _on_end_level_pressed() -> void:
	Global.seeds_collected = Global.seeds_this_stage

func _on_infinite_mana_pressed() -> void:
	Magic.infinite_mana = $MenuBackground2/DashedBorder/Contents/HFlowContainer/VFlowContainer/InfinityMana.button_pressed
	Magic.update_max_mana(Magic.maxMana)


func _on_god_mode_pressed() -> void:
	Global.player_immune = $MenuBackground2/DashedBorder/Contents/HFlowContainer/VFlowContainer/GodMode.button_pressed
	
func _unhandled_key_input(event: InputEvent) -> void:
	if event.is_action_pressed("show_debug"):
		visible = (not visible) and Global.debug
