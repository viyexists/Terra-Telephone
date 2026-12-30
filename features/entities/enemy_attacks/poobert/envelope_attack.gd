extends EnemyAttack

@export var envelope: PackedScene

func attack() -> void:
	if envelope:
		var e: Node2D = envelope.instantiate()
		e.target = Global.player.global_position
		e.source = self.global_position
		e.global_position = self.global_position
		e.damage = damage
		e.scale *= 1 + randf_range(0.0, 0.5)
		Global.current_stage_node.add_child(e)
