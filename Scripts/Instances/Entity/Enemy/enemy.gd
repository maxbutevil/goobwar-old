extends Entity
class_name Enemy


#signal state_changed(old: State, new: State);

signal died();
signal cleanup();


#signal state_changed(old: State, new: State);

#@onready var sprite: EntitySprite = $Sprite;
#@onready var collision_shape: CollisionShape2D = $CollisionShape2D;

#@export var navigation_agent: NavigationAgent2D;

@export var max_health: float;

@export var speed: float;
@export var acceleration_linear: float;
@export var acceleration_constant: float;

@export var contact_damage: float;
@export var contact_push_power: float;

@export var immunity_time:= 0.3;

@export var score_value:= 1;

@onready var immunity_timer:= ImmunityTimer.new(immunity_time, self);

#enum State {
#	ACTIVE,
#	DEAD
#}

#var state:= State.ACTIVE;

#var health: CappedValue;

var target: Entity;
var target_velocity:= Vector2.ZERO;


func _init():
	
	super();
	
	team = Team.ENEMY;
	
	#set_linear_damp(3.0);
	#set_angular_damp(1.0);
	
	_init_signals();
func _init_signals() -> void:
	health.value_changed.connect(
		
		func(old_value: float, new_value: float):
			
			if new_value < old_value:
				sprite.blink(Color(1.3, 0.5, 0.5), 0.25);
			
	);
	health.depleted.connect(
		func():
			
			disable_collision();
			sprite.fade_out(0.3);
			
			died.emit();
			await get_tree().create_timer(0.3).timeout;
			cleanup.emit();
			
	);
	
	entity_entered.connect(
		func(entity: Entity):
			
			if entity is Goober:
				entity.handle_enemy_contact(self);
				#handle_goober_contact(entity);
			
	);
	
#	state_changed.connect(
#		func(old_state: State, new_state: State):
#
#			if old_state == State.DEAD:
#				collision_shape.set_disabled.call_deferred(false);
#			elif new_state == State.DEAD:
#				collision_shape.set_disabled.call_deferred(true);
#
#	);
	
	
#	entity_entered.connect(
#		func(entity: Entity):
#
#			if entity is Castle and entity.state == State.ACTIVE:
#				if state == State.ACTIVE:
#					handle_damage(entity.get_contact_damage());
#					entity.handle_damage(get_contact_damage());
#					push_away_from(entity.get_position(), entity.get_contact_push_power());
#	);

func _ready():
	super();
	
	#health = CappedValue.new(max_health);
	health.set_value_and_max(max_health);
	
	enable_contact_monitoring(8);
	
	#navigation_agent.set_max_
	
func _ready_signals() -> void:
	
	#navigation_agent.velocity_computed.connect(
		#func(safe_velocity: Vector2):
			#set_target_direction(safe_velocity);
	#);
	pass;

func get_contact_damage() -> float:
	return contact_damage;
func get_contact_push_power() -> float:
	return contact_push_power;

func set_target(new_target: Entity) -> void:
	target = new_target;
func has_target() -> bool:
	return target != null;
func get_target() -> Entity:
	return target;
#func _set_target_direction(direction: Vector2, _speed:= speed) -> void:
	#target_velocity = direction.normalized() * _speed;

#func _seek_velocity(state: PhysicsDirectBodyState2D, direction: Vector2):
	#
	#_seek_linear_velocity(state, velocity, speed, 2.0, 20.0);
	#_sway(state, velocity, 0.4, 160.0, 2.0, 0.02);
func _get_direction_to_target() -> Vector2:
	
	if !has_target():
		return Vector2.ZERO;
	
	return position.direction_to(target.get_position());
func _physics_process(delta: float):
	
	#super(delta);
	#_seek_upright(200.0);
	#_seek_target();
	pass;
func _integrate_forces(state: PhysicsDirectBodyState2D):
	
	#if !has_target():
		#return;
	
	#set_target_direction(position.direction_to(target.get_position()));
	
	var direction:= _get_direction_to_target();
	
	#_seek_linear_velocity(state, direction, speed, 2.0, 20.0);
	_sway(state, direction, 0.4, 160.0, 2.0, 0.02);
	_seek_linear_velocity(
		state,
		direction,
		speed,
		acceleration_linear,
		acceleration_constant
	);

func start_immunity(time:= immunity_time) -> void:
	immunity_timer.start(time);
func handle_damage(amount: float) -> void:
	
	if amount <= 0.001:
		return;
	if immunity_timer.time_left > 0.001:
		return;
	
	start_immunity();
	super(amount);

#func handle_damage(amount: float):
#
#	if amount <= 0.0:
#		return;
#	if immunity_timer.time_left > 0.0:
#		return;
#
#	super(amount);

func handle_death() -> void:
	
	#set_state(State.DEAD);
	disable_collision();
	sprite.fade_out(0.3);
	
	died.emit();
	await get_tree().create_timer(0.3).timeout;
	cleanup.emit();
	#get_parent().remove_child(self);
	#queue_free();









