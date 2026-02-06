extends Stage

@onready var transition:= $%Transition;
#var battle: Battle;




func _init():
	
	super();
	
	open();
	activate();

func _ready():
	
	await Utils.wait(0.2);
	await to_root_stage(preload("res://Scenes/Stage/battle.tscn").instantiate());
		
	
#	for i in 10:
#		await to_root_stage(preload("res://Scenes/Stage/battle.tscn").instantiate());
#		#await Utils.wait(1.0);

func to_root_stage(substage: Stage, fleeting_parent: Node = self):
	
	deactivate();
	transition.start();
	await transition.peaked;
	set_root_stage(substage, fleeting_parent);
	await transition.finished;
	activate();

#func _process(delta: float):
#	pass
