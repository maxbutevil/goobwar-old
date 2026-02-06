extends Timer
class_name ImmunityTimer


func _init(time: float, parent: Node = null):
	
	set_wait_time(time);
	set_one_shot(true);
	
	if parent:
		parent.add_child(self);

