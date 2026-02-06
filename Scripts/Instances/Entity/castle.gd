extends Entity
class_name Castle





signal completed();

signal state_changed(old_state: State, new_state: State);


enum State { NEW, INACTIVE, PENDING, PROGRESSING, COMPLETED }

@export var radius:= 400.0;
@export var time:= 20.0;

@export var player_detector: Area2D;
@export var player_detector_shape: CollisionShape2D;

var progress:= CappedValue.new();

var state: State = State.NEW;

func _init():
	super();
	_init_signals();
func _init_signals() -> void:
	
	state_changed.connect(
		func(old_state: State, new_state: State):
			
			#const IDLE_COLOR:= Color(0.5, 0.5, 0.5);
			
			const COLOR_PENDING:= Color(0.7, 0.7, 0.7);
			
			const COLOR_COMPLETED:= Color(1.0, 1.0, 1.0);
			const COLOR_COMPLETED_BLINK:= Color(0.7, 1.5, 0.7);
			
			match old_state:
				State.PENDING:
					sprite.unhighlight(COLOR_PENDING);
				State.COMPLETED:
					print_debug("Castle probably should not uncomplete.");
					sprite.unhighlight(COLOR_COMPLETED);
			
			match new_state:
				State.PENDING:
					sprite.highlight(COLOR_PENDING);
				State.COMPLETED:
					
					sprite.highlight(COLOR_COMPLETED);
					sprite.blink(COLOR_COMPLETED_BLINK, 0.5);
					
					var radius_tween:= create_tween().set_ease(Tween.EASE_IN_OUT);
					radius_tween.tween_method(set_radius, radius, radius * 1.1, 0.1);
					radius_tween.tween_method(set_radius, radius * 1.1, 0.0, 0.4);
					
					player_detector_shape.set_disabled.call_deferred(true);
					completed.emit();
			
	);
	
	progress.maximized.connect(
		func():
			set_state(State.COMPLETED);
	);
func _ready() -> void:
	super();
	_ready_signals();
	
	var shape:= CircleShape2D.new();
	shape.set_radius(radius);
	player_detector_shape.set_shape(shape);
	
	progress.set_max(time);
	set_state(State.PENDING);
func _ready_signals() -> void:
	
	player_detector.body_entered.connect(
		func(body: Node):
			
			if Utils.error(body is Player):
				return;
			if Utils.error(state == State.PENDING):
				return;
			
			set_state(State.PROGRESSING);
			
	);
	player_detector.body_exited.connect(
		func(body: Node):
			
			if Utils.error(body is Player):
				return;
			
			if state == State.PROGRESSING:
				set_state(State.PENDING);
			
	);
func _draw() -> void:
	draw_circle(Vector2.ZERO, radius, Color(0.0, 0.0, 0.0, 0.3));
func _process(delta: float) -> void:
	
	if state == State.PROGRESSING:
		progress.change_value(delta);

func set_state(new_state: State) -> void:
	
	if state != new_state:
		
		var old_state:= state;
		state = new_state;
		
		state_changed.emit(old_state, new_state);
func set_radius(new_radius: float) -> void:
	
	radius = new_radius;
	queue_redraw();

func activate() -> void:
	pass;
func deactivate() -> void:
	pass;



