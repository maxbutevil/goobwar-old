extends Enemy
class_name Splitter


func _init() -> void:
	
	died.connect(
		func():
			
			const SPLIT_SCENE: PackedScene = preload("res://Scenes/Instances/Entity/Enemies/small.tscn");
			
			var splits: Array[Enemy] = [ SPLIT_SCENE.instantiate(), SPLIT_SCENE.instantiate() ];
			
			#for split: Enemy in splits:
			#	split.set_position(stage.gd)
			
			
	);

