@tool
extends Control
class_name SpeechEngine

## Child SpeechBubbles listen to this and free themselves when emitted.
signal messages_interrupted

@export_range(0.01,10,0.01) var TIME_FOR_CHARACTER_TO_APPEAR: float = 0.03
@export_range(0,60,0.1) var TIME_UNTIL_SPEECH_BUBBLE_GONE: float = 3
@export_range(0,120,5) var TEXT_BACKGROUND_MARGIN: float = 30
@export_range(0,96,1) var FONT_SIZE: int = 64:
	set(s): FONT_SIZE = _set_font_size(s)
@export var Audio: AudioStreamPlayer2D

## Holds the messages queued for playing
var message_queue: Array[String] = []
var current_bubble: SpeechBubble

var disabled: bool = false

class SpeechBubble extends Panel:
	signal message_completed

	# Configurable styling options.
	# Configured from SpeechEngine, but defaults are also included here.
	var TIME_FOR_CHARACTER_TO_APPEAR: float = 0.03
	var TIME_UNTIL_SPEECH_BUBBLE_GONE: float = 3.0
	var TEXT_BACKGROUND_MARGIN: float = 30
	var FONT_SIZE: int = 64
	var AudioInstance: AudioStreamPlayer2D
	
	var timer: Timer
	var label: Label
	var message: String = ''
	## Disables the typing animation. Mostly for use within the editor.
	## DO NOT SET TO TRUE WHEN USING WITH OTHER NON STATIC MESSAGES
	## IT *WILL NOT* FREE ITSELF
	var _static: bool = false
	
	func _init(audio: AudioStreamPlayer2D) -> void:
		AudioInstance = audio
	
	func _ready() -> void:
		# Listen to if a message intterupts others
		self.get_parent().connect('messages_interrupted', _interrupt)
		
		if not _static:
			# setup timer, a new character appears every itnerval
			AudioInstance.play()
			timer = Timer.new()
			timer.autostart = false
			timer.wait_time = TIME_FOR_CHARACTER_TO_APPEAR
			timer.connect('timeout', _show_next_character)
			self.add_child(timer)
		
		# configuring label/text
		label = Label.new()
		label.hide()
		label.add_theme_font_size_override("font_size", FONT_SIZE)
		label.z_index = 5
		label.text = message
		label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		
		self.add_child(label)
		# styling
		self.size = label.size + Vector2(TEXT_BACKGROUND_MARGIN, TEXT_BACKGROUND_MARGIN/2)
		label.size = self.size
		
		if not _static:
			await get_tree().process_frame
			label.visible_characters = 0
			timer.start()
		
		label.show()
		self.show()
	
	## Shows the next character.
	## DO NOT CALL BY ITSELF
	func _show_next_character() -> void:
		label.visible_characters += 1
	
		if label.visible_characters >= len(message):
			# if entire message is displayed, go through message complete routine
			# timer is stopped for safety, it might fire while being freed
			AudioInstance.stop()
			timer.stop()
			await get_tree().create_timer(TIME_UNTIL_SPEECH_BUBBLE_GONE).timeout
			if not is_inside_tree(): return
			message_completed.emit()
			self.queue_free()
	
	## If a message interrupts others, kill all current SpeechBubbles
	func _interrupt() -> void:
		# timer is stopped for safety, it might fire while being freed
		timer.stop()
		self.queue_free()

func _ready() -> void:
	## Generates the placeholder message for placement in the editor.
	## Only in the editor (you do not need to add any functionality to remove it)
	if Engine.is_editor_hint():
		var b: SpeechBubble = SpeechBubble.new(Audio)
		b._static = true
		b.message = "Message will appear here"
		b.FONT_SIZE = FONT_SIZE
		add_child(b)

	
## This function displays the message in a text bubble.
## It can be used one after the other as it will wait for a previous
## message to be complete before starting itself.
func say(message: String, interrupt_previous_messages: bool = false) -> void:
	if disabled:
		return
	if interrupt_previous_messages:
		message_queue.clear()
		messages_interrupted.emit()
		current_bubble = null
	message_queue.append(message)
	_next_message()
	if interrupt_previous_messages:
		await current_bubble.message_completed

## Internal method to display the next message
func _next_message()->void:
	# if a message is currently playing
	if current_bubble:
		return
	var message = message_queue.pop_front()
	# check if a message is queued for playing
	if not message:
		return
		
	# generate a new SpeechBubble
	var bubble: SpeechBubble = SpeechBubble.new(Audio)
	bubble.TIME_FOR_CHARACTER_TO_APPEAR = TIME_FOR_CHARACTER_TO_APPEAR
	bubble.TIME_UNTIL_SPEECH_BUBBLE_GONE = TIME_UNTIL_SPEECH_BUBBLE_GONE
	bubble.FONT_SIZE = FONT_SIZE
	bubble.message = message
	bubble.connect('message_completed', _on_message_completed)
	current_bubble = bubble
	add_child(bubble)

## Listens to the SpeechBubbles completed signal
func _on_message_completed()->void:
	current_bubble = null
	_next_message()
	
func _set_font_size(s: int) -> int:
	if Engine.is_editor_hint():
		if get_child_count() > 0:
			get_child(0).free()
		var b: SpeechBubble = SpeechBubble.new(Audio)
		b._static = true
		b.message = "Message will appear here"
		b.FONT_SIZE = FONT_SIZE
		add_child(b)
	return s
