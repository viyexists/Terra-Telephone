extends Button
class_name InputRemapButton

# thank you https://www.youtube.com/watch?v=of9O44xr0Go

signal bind_changed

## Action name
@export var action: String
## Index of keybind in action
@export var action_event_index: int = 0

const MOUSE_BUTTON_NAMES = {
	1: "LMB",
	2: "RMB",
	3: "MMB",
}

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	custom_minimum_size = Vector2(40, 20)
	toggle_mode = true
	_toggled(false)

func _toggled(toggled_on: bool) -> void:
	if !action or !InputMap.has_action(action):
		return
	
	if toggled_on:
		text = "press a key"
		return
	
	if action_event_index >= InputMap.action_get_events(action).size():
		text = "unasigned"
		return
	
	var input = InputMap.action_get_events(action)[action_event_index]
	if input is InputEventKey:
		if input.physical_keycode != 0:
			text = OS.get_keycode_string(input.physical_keycode)
		else:
			text= OS.get_keycode_string(input.keycode)
	elif input is InputEventMouseButton:
		text = MOUSE_BUTTON_NAMES[input.button_index]

func _unhandled_key_input(event: InputEvent) -> void:
	if !InputMap.has_action(action) or !is_pressed():
		return
	
	if event.is_pressed():
		var action_events_list = InputMap.action_get_events(action)
		if action_event_index < action_events_list.size():
			InputMap.action_erase_event(action, action_events_list[action_event_index])
		InputMap.action_add_event(action, event)
		action_event_index = InputMap.action_get_events(action).size()-1
		button_pressed = false
		release_focus()
		bind_changed.emit()

func _input(event: InputEvent) -> void:
	if !InputMap.has_action(action) or !is_pressed():
		return
	
	if event is InputEventMouseButton:
		var action_events_list = InputMap.action_get_events(action)
		if action_event_index < action_events_list.size():
			InputMap.action_erase_event(action, action_events_list[action_event_index])
		InputMap.action_add_event(action, event)
		action_event_index = InputMap.action_get_events(action).size()-1
		button_pressed = false
		release_focus()
		bind_changed.emit()
