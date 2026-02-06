class_name SpawnTable

var entries: Array[Entry];


func add(scene: PackedScene, cost: float, frequency: float, enabled:= true):
	entries.append(Entry.new(scene, cost, frequency, enabled));

func _get_enabled_entries() -> Array[Entry]:
	
	var enabled_entries: Array[Entry];
	
	for entry in entries:
		if entry.is_enabled():
			enabled_entries.append(entry);
	
	return enabled_entries;
func _get_weights(_entries:= _get_enabled_entries()) -> Array[float]:
	
	var weights: Array[float] = [];
	
	for entry in _entries:
		if entry.is_enabled():
			weights.append(entry.frequency);
	
	return weights;
func _pick_entry(_entries:= entries, weights:= _get_weights(_entries)) -> Entry:
	return Utils.weighted_random(_entries, weights);
func _get_spawns(budget: float, _entries: Array[Entry], _weights: Array[float], _spawns: Array[PackedScene]) -> Array[PackedScene]:
	
	var entry:= _pick_entry(_entries);
	
	if entry.cost > budget:
		
		var r:= randf();
		
		if r > budget/entry.cost:
			return _spawns;
	
	_spawns.append(entry.scene);
	return _get_spawns(budget - entry.cost, _entries, _weights, _spawns);
func get_spawns(budget: float) -> Array[PackedScene]:
	var _entries:= _get_enabled_entries();
	return _get_spawns(budget, _entries, _get_weights(_entries), []);

class Entry:
	
	var scene: PackedScene;
	var cost: float;
	var frequency: float;
	
	var enabled: bool;
	
	func _init(_scene: PackedScene, _cost: float, _frequency: float, _enabled:= true):
		scene = _scene;
		cost = _cost;
		frequency = _frequency;
		
		enabled = _enabled;
	
	func set_enabled(new_enabled: bool) -> void:
		enabled = new_enabled;
	func enable() -> void:
		set_enabled(true);
	func disable() -> void:
		set_enabled(false);
	
	func is_enabled() -> bool:
		return enabled;
