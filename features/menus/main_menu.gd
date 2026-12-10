extends Control

const BUTTON_SCROLL_SPEED: float = 100
const BUTTON_ROTATION_SPEED: float = 0.2

var buttons: Array[Button]
@onready var button_funcs: Array[Callable] = [func(): add_child(Global.menus["level_select"].instantiate()), func(): add_child(Global.menus["options_menu"].instantiate()), get_tree().quit]

## Set initial button positions
func _ready() -> void:
	# Create buttons
	var start_button: Button = Button.new()
	var settings_button: Button = Button.new()
	var quit_button: Button = Button.new()
	start_button.text = "Start"
	start_button.name = "StartButton"
	settings_button.text = "Options"
	settings_button.name = "SettingsButton"
	quit_button.text = "Quit"
	quit_button.name = "QuitButton"
	buttons = [start_button, settings_button, quit_button]
	
	# Load button properties
	var offset: float = get_viewport_rect().size.x / 3
	for i: int in range(buttons.size()):
		var button: Button = buttons[i]
		button.pivot_offset.x = 115.0
		button.pivot_offset.y = 30.0
	
		button.add_theme_font_size_override("font_size", 48)
		button.size.x = 229.0
		button.size.y = 67.0
		button.position.x = 200 + (i * 200)
		button.position.y = 535.0
		button.position.x = offset * (i + 0.5) - button.size.x / 2
		button.rotation = randf() * 360
		button.pressed.connect(button_funcs[i])
		button.set_meta("i", i)
		add_child(button)
	
	# Audio
	var background_music_player: AudioStreamPlayer2D = AudioStreamPlayer2D.new()
	background_music_player.stream = load("res://assets/terra_assets/sounds/music/town.mp3")
	background_music_player.bus = "Music"
	add_child(background_music_player)
	background_music_player.play()

## Scroll and rotate buttons
func _process(delta: float) -> void:
	for button: Button in buttons:
		# Update position and rotation
		button.position.x += delta * BUTTON_SCROLL_SPEED
		button.rotation += delta * BUTTON_ROTATION_SPEED
		
		# Make its replacement
		if not button.has_meta("gone") and button.position.x > get_viewport_rect().size.x - button.size.x:
			var dupe: Button = button.duplicate()
			dupe.position.x = -dupe.size.x
			dupe.pressed.connect(button_funcs[dupe.get_meta("i")])
			buttons.append(dupe)
			add_child(dupe)
			button.set_meta("gone", true)
		
		# Remove the original
		if button.has_meta("gone") and button.position.x > get_viewport_rect().size.x:
			buttons.erase(button)
			button.queue_free()
