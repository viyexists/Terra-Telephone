extends Control

const SETTINGS_PATH: String = "user://settings.cfg"
var config: ConfigFile = ConfigFile.new()
@onready var volume_label: Label = $MenuBackground/DashedBorder/SettingsBackground/GeneralPage/SettingKeys/Volume
@onready var volume_slider: HSlider = $MenuBackground/DashedBorder/SettingsBackground/GeneralPage/SettingValues/Volume

enum Pages {
	General,
	Controls,
}
@onready var SECTION_BUTTONS: Dictionary[Pages, Button] = {
	Pages.General: $General,
	Pages.Controls: $Controls,
}
@onready var SECTION_PAGES: Dictionary[Pages, HBoxContainer] = {
	Pages.General: %GeneralPage,
	Pages.Controls: %ControlsPage,
}
var current_page: Pages

# Settings
var MASTER_VOLUME_BUS_INDEX: int = AudioServer.get_bus_index("Master")
var MASTER_VOLUME: float = db_to_linear(AudioServer.get_bus_volume_db(MASTER_VOLUME_BUS_INDEX)) * 100

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	load_settings()
	volume_slider.value = MASTER_VOLUME
	for button in get_tree().get_nodes_in_group("BindButtons"):
		button.connect("bind_changed", _on_bind_changed)
	
	set_page(Pages.General)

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


func unset_page(page: Pages) -> void:
	SECTION_PAGES[page].visible = false
	SECTION_BUTTONS[page].button_pressed = false
	SECTION_BUTTONS[page].position.y = 49

func set_page(page: Pages) -> void:
	current_page = page
	
	SECTION_PAGES[page].visible = true
	SECTION_BUTTONS[page].button_pressed = true
	SECTION_BUTTONS[page].position.y += 10

func goto_page(page: Pages) -> void:
	if current_page == page:
		return
	unset_page(current_page)
	set_page(page)

func _on_general_button_pressed() -> void:
	goto_page(Pages.General)

func _on_controls_button_pressed() -> void:
	goto_page(Pages.Controls)

func _on_bind_changed() -> void:
	save_settings()
