extends PanelContainer
class_name NotificationPopup

@export var icon: String
@export var title: String
@export var description: String

class Notification:
	var icon: String
	var title: String
	var description: String
	
	func _init(_title: String, _description: String = "", _icon: String = "") -> void:
		icon = _icon
		title = _title
		description = _description
	
	func get_popup() -> NotificationPopup:
		var notif = NotificationPopup.new()
		notif.icon = icon
		notif.title = title
		notif.description = description
		
		return notif

func _ready() -> void:
	custom_minimum_size = Vector2(500, 70)
	add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	
	var notif = NinePatchRect.new()
	notif.texture = load("res://assets/terra-derived/ui/primarystitchedninebox.png")
	notif.patch_margin_left = 24
	notif.patch_margin_top = 24
	notif.patch_margin_right = 24
	notif.patch_margin_bottom = 24
	notif.axis_stretch_horizontal = NinePatchRect.AXIS_STRETCH_MODE_TILE
	notif.axis_stretch_vertical = NinePatchRect.AXIS_STRETCH_MODE_TILE
	
	var hbox = HBoxContainer.new()
	hbox.position = Vector2(17, 7)
	hbox.add_theme_constant_override("separation", 9)
	
	var img = TextureRect.new()
	print(icon)
	if icon == "":
		img.visible = false
	else:
		img.texture = load(icon)
	img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	img.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT
	img.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	img.size_flags_vertical = Control.SIZE_EXPAND_FILL
	img.offset_transform_enabled = true
	img.offset_transform_position = Vector2(0, 6)
	hbox.add_child(img)
	
	var vbox = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", -3)
	
	var title_label = Label.new()
	title_label.text = title
	title_label.add_theme_font_size_override("font_size", 28)
	vbox.add_child(title_label)
	
	var description_label = Label.new()
	description_label.text = description
	vbox.add_child(description_label)
	
	hbox.add_child(vbox)
	notif.add_child(hbox)
	add_child(notif)
	
	print(get_tree_string_pretty())
