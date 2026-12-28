extends Control

const BUTTON_SCROLL_SPEED: float = 100
const BUTTON_ROTATION_SPEED: float = 0.2

var buttons: Array[Button]
@onready var button_funcs: Array[Callable] = [
	func(): add_child(Global.menus["level_select"].instantiate()),
	func(): add_child(Global.menus["options_menu"].instantiate()),
	func(): add_child(Global.menus["achievements_menu"].instantiate()),
	func(): add_child(Global.menus["collectables_menu"].instantiate()),
	get_tree().quit
]
var buttons_container: Control

## Set initial button positions
func _ready() -> void:
	# Just in case _ready() is called again
	buttons.clear()
	
	# Buttons container
	buttons_container = Control.new()
	add_child(buttons_container)
	
	# Create all the buttons
	var buttons_to_create: Array[String] = ["Start", "Options", "Achievements", "Collectables", "Quit"]
	var offset: float = get_viewport_rect().size.x / buttons_to_create.size()
	for i: int in buttons_to_create.size():
		var button: Button = Button.new()
		button.text = buttons_to_create[i]
		button.name = button.text + "Button"
		button.pivot_offset.x = 115.0
		button.pivot_offset.y = 30.0
		button.add_theme_font_size_override("font_size", 48)
		button.size.x = 240.0
		button.size.y = 67.0
		button.position.y = 520.0
		button.position.x = (offset * (i + 0.5)) - (button.size.x / 2)
		button.rotation = (randf_range(0.99, 1.01) * (i as float / buttons_to_create.size() as float)) * 360
		button.pressed.connect(button_funcs[i])
		button.set_meta("i", i)
		
		buttons.append(button)
		buttons_container.add_child(button)
	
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
			buttons_container.add_child(dupe)
			button.set_meta("gone", true)
		
		# Remove the original
		if button.has_meta("gone") and button.position.x > get_viewport_rect().size.x:
			buttons.erase(button)
			button.queue_free()

func _unhandled_key_input(event: InputEvent) -> void:
	if event.is_action_pressed("show_debug"):
		$Debug.visible = not $Debug.visible
