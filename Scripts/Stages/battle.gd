extends Stage
class_name Battle

var player: Player;

var castles: Array[Castle];
var goobers: Array[Goober];
var enemies: Array[Enemy];




func _init():
	super();
	_fleeting = true;
func _ready():
	
	#preload("res://Scenes/Instances/Entity/player.tscn").instantiate();
	_spawn_player();
	
	for i in 10:
		_spawn_goober(
			preload("res://Scenes/Instances/Entity/Goobers/medium.tscn").instantiate(),
			Vector2(i * 100, 0)
		);
	
	var types: Array[PackedScene] = [
		preload("res://Scenes/Instances/Entity/Enemies/small.tscn"),
		preload("res://Scenes/Instances/Entity/Enemies/medium.tscn"),
		preload("res://Scenes/Instances/Entity/Enemies/large.tscn")
	];
	
	for type in 1:
		for i in 6 - type * 2:
			_spawn_enemy(
				#preload("res://Scenes/Instances/Entity/Enemies/medium.tscn").instantiate(),
				types[type].instantiate(),
				Vector2(i * 100, 300 + type * 100)
			);
	
	_spawn_castle(
		preload("res://Scenes/Instances/Entity/castle.tscn").instantiate(),
		Vector2(0, -200)
	);

func _spawn_player() -> void:
	player = _spawn(preload("res://Scenes/Instances/Entity/player.tscn").instantiate());

func _spawn(entity: Entity, where:= entity.get_position()) -> Entity:
	
	if Utils.error(is_instance_valid(entity), "Attempted to spawn invalid entity instance."):
		return;
	if Utils.error(entity.get_parent() == null, "Attempted to spawn entity that already has a parent."):
		return;
	
	add_child(entity);
	entity.set_position(where);
	
	entity.spawn_requested.connect(_spawn); # kind of hell
	
	return entity;
func _despawn(entity: Entity) -> Entity:
	
	if Utils.error(is_instance_valid(entity), "Attempted to despawn invalid entity instance."):
		return;
	if Utils.error(entity.get_parent() == self, "Attempted to despawn entity that does not belong to this battle."):
		return;
	
	remove_child(entity);
	entity.queue_free();
	return entity;

func _spawn_castle(castle: Castle, where:= castle.get_position()) -> Castle:
	castles.append(castle);
	return _spawn(castle, where);
func _despawn_castle(castle: Castle) -> void:
	castles.erase(_despawn(castle));
func _spawn_goober(goober: Goober, where:= goober.get_position()) -> Goober:
	goobers.append(goober);
	return _spawn(goober, where);
func _despawn_goober(goober: Goober) -> void:
	goobers.erase(_despawn(goober));
func _spawn_enemy(enemy: Enemy, where:= enemy.get_position()) -> Enemy:
	enemy.set_target(player);
	enemies.append(enemy);
	
	enemy.cleanup.connect(_despawn_enemy.bind(enemy)); # despawn on "cleanup"
	
	return _spawn(enemy, where);
func _despawn_enemy(enemy: Enemy) -> void:
	enemies.erase(_despawn(enemy));



#func _ready():
#	player = preload("res://Scenes/Instances/Entity/player.tscn").instantiate();
#	add_child(player);
#
#	for i in 5:
#		spawn_goober();

func get_view() -> Rect2:
	var vp:= get_viewport_rect();
	return Rect2(player.get_position() - vp.size/2, vp.size);
func rect_from_points(start_x: float, start_y: float, end_x: float, end_y: float) -> Rect2:
	return Rect2(start_x, start_y, end_x - start_x, end_y - start_y);

func random_rect_point(rect: Rect2) -> Vector2:
	return Vector2(
		randf_range(rect.position.x, rect.end.x),
		randf_range(rect.position.y, rect.end.y)
	);
func random_rects_point(rects: Array[Rect2]) -> Vector2:
	
	var weights: Array[float];
	
	for rect in rects:
		if rect.has_area():
			weights.append(rect.get_area());
		else:
			weights.append(0.0);
	
	return random_rect_point(Utils.random_weighted(rects, weights));
func random_spawn_point(inside: Rect2, exclude: Rect2) -> Vector2:
	
	exclude = exclude.intersection(inside);
	
	return random_rects_point([
		rect_from_points(exclude.end.x, exclude.position.y, inside.end.x, inside.end.y),
		rect_from_points(inside.position.x, exclude.end.y, exclude.end.x, inside.end.y),
		rect_from_points(inside.position.x, inside.position.y, exclude.position.x, exclude.end.y),
		rect_from_points(exclude.position.x, inside.position.y, inside.end.x, exclude.position.y)
	]);


func _process(delta: float):
	pass
