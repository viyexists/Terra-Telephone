extends Panel
class_name Achievement

@export var title: String
@export var description: String
@export var time: float

func refresh() -> void:
	get_child(0).text = title
	get_child(1).text = description
	# TODO: Show achievement time in some element

func set_achievement(title: String, description: String, time: float) -> void:
	self.title = title
	self.description = description
	self.time = time
	refresh()
