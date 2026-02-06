class_name CappedValue

signal value_changed(old: float, new: float);
signal max_changed(old: float, new: float);

signal depleted();
signal maximized();


var value: float;
var max: float;


func _init(_value:= 0.0, _max:= _value):
	value = _value;
	max = _max;

func get_value() -> float:
	return value;
func get_max() -> float:
	return max;

func set_value_and_max(new_value: float, new_max:= new_value) -> void:
	
	var capped:= false;
	
	# maybe float stuff fucks with this
	# probably good enough
	if new_value >= new_max:
		new_value = new_max;
		capped = true;
	
	if value != new_value:
		
		var old_value:= value;
		value = new_value;
		
		value_changed.emit(old_value, new_value);
		
		if old_value > 0.0 and new_value <= 0.0:
			depleted.emit();
	
	if max != new_max:
		
		var old_max := max;
		max = new_max;
		
		max_changed.emit(old_max, new_max);
	
	if capped:
		maximized.emit();

func set_value(new_value: float) -> void:
	set_value_and_max(new_value, max);
func set_max(new_max: float) -> void:
	set_value_and_max(value, new_max);

func change_value_and_max(value_delta: float, max_delta:= value_delta) -> void:
	set_value_and_max(value + value_delta, max + max_delta);
func change_value(delta: float) -> void:
	change_value_and_max(delta, 0);
func change_max(delta: float) -> void:
	change_value_and_max(0, delta);



