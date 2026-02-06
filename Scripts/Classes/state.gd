class_name StateValue

signal changed(old_value, new_value);

var value;

func _init(options: Array):
	pass;

func set_value():
	pass;

func equals(check_value) -> bool:
	return value == check_value;
func equals_any(check_values: Array) -> bool:
	return check_values.has(value);








