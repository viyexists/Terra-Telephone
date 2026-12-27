extends Control

const SETTINGS_PATH: String = "user://settings.cfg"
var config: ConfigFile = ConfigFile.new()
@onready var volume_label: Label = $MenuBackground/DashedBorder/SettingsBackground/GeneralPage/SettingKeys/Volume
@onready var volume_slider: HSlider = $MenuBackground/DashedBorder/SettingsBackground/GeneralPage/SettingValues/Volume

# Settings
var MASTER_VOLUME_BUS_INDEX: int = AudioServer.get_bus_index("Master")
var MASTER_VOLUME: float = db_to_linear(AudioServer.get_bus_volume_db(MASTER_VOLUME_BUS_INDEX)) * 100

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	load_settings()
	volume_slider.value = MASTER_VOLUME
	for button in get_tree().get_nodes_in_group("BindButtons"):
		button.connect("bind_changed", _on_bind_changed)

func _on_close_button_pressed() -> void:
	self.queue_free()

# Someone please find a better way to handle inputs this CAN'T be the only way :sob:
func _on_volume_slider_value_changed(value: float) -> void:
	volume_label.text = "Volume: %d%%" % value
	MASTER_VOLUME = value
	AudioServer.set_bus_volume_db(MASTER_VOLUME_BUS_INDEX, linear_to_db(MASTER_VOLUME / 100))
	save_settings()

# esc event
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		self.queue_free()
		get_viewport().set_input_as_handled()


# Save settings
func save_settings() -> void:
	config.set_value("audio", "master_volume", MASTER_VOLUME)
	for bind in InputMap.get_actions():
		var button = InputMap.action_get_events(bind)
		config.set_value("controls", bind, button)
	var err: Error = config.save(SETTINGS_PATH)
	if err != OK:
		push_error("Settings miraculously failed to save")


# Load settings
func load_settings() -> void:
	var err: Error = config.load(SETTINGS_PATH)
	# if settings doesn't exist, make one
	if err != OK:
		save_settings()
		return
	
	MASTER_VOLUME = config.get_value("audio", "master_volume", 100)
	AudioServer.set_bus_volume_linear(MASTER_VOLUME_BUS_INDEX, MASTER_VOLUME)
	
	# TODO: Load controls


func _on_general_button_pressed() -> void:
	get_tree().set_group("Pages", "visible", false)
	get_tree().set_group("PageButtons", "button_pressed", false)
	%GeneralPage.visible = true
	$General.button_pressed = true

func _on_controls_button_pressed() -> void:
	get_tree().set_group("Pages", "visible", false)
	get_tree().set_group("PageButtons", "button_pressed", false)
	%ControlsPage.visible = true
	$Controls.button_pressed = true


func _on_bind_changed() -> void:
	save_settings()
