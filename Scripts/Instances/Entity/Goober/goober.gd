extends Entity
class_name Goober 





signal player_entered();

signal state_changed(old: State, new: State);

@export var initial_contact_damage:= 12.0;
@export var resting_contact_damage:= 0.0;

@export var initial_contact_push_power:= 400.0;
@export var resting_contact_push_power:= 200.0;


@export var active_time:= 1.8;
@export var throw_speed:= 1000.0;
@export var throw_speed_sensitivity:= 0.4;
@export var deceleration_linear:= 0.0;
@export var deceleration_constant:= 1000.0;

#@onready var active_timer: Timer = $ActiveTimer;
@export var active_timer: Timer;
#@onready var proxy: Area2D = $Proxy;

enum State {
	IDLE,
	ACTIVE,
	HELD,
	FOLLOWING
};


#@export var first_contact_damage: float = 20.0;


var state:= State.ACTIVE; # Start as active so we can properly "deactivate" on ready

var _speed_factor: float;
var _initial_angular_velocity: float;

func _init():
	
	super();
	
	team = Team.PLAYER;
	
	#set_linear_damp(4.0);
	set_angular_damp(2.0);
	#set_collision_state(ShapeState.ENABLED, ProxyState.DISABLED);
	_init_signals();
func _init_signals():
	
	state_changed.connect(
		func(old_state: State, new_state: State):
			
			const IDLE_COLOR:= Color(0.4, 0.4, 0.4);
			const FOLLOWING_COLOR:= Color(0.7, 0.7, 0.7);
			
			const FOLLOWING_Z_OFFSET:= -2;
			
			
			match old_state:
				
				State.IDLE:
					sprite.unhighlight(IDLE_COLOR);
				State.ACTIVE:
					#set_collision_state(ShapeState.DISABLED, ProxyState.MONITORABLE);
					disable_collision();
					active_timer.stop();
					
					# not sure if this is sane
					set_linear_velocity(Vector2.ZERO);
					set_angular_velocity(0.0);
					
				State.FOLLOWING:
					sprite.unhighlight(FOLLOWING_COLOR);
					z_index -= FOLLOWING_Z_OFFSET;
				#State.HELD:
				#	z_index -= HELD_Z_OFFSET;
			
			match new_state:
				
				State.IDLE:
					sprite.highlight(IDLE_COLOR);
				State.ACTIVE:
					
					enable_collision();
					active_timer.start(active_time);
					
					# not sure if this is necessary
					_update_speed_factor();
					
				State.FOLLOWING:
					sprite.highlight(FOLLOWING_COLOR);
					z_index += FOLLOWING_Z_OFFSET;
				#State.HELD:
				#	z_index += HELD_Z_OFFSET;
	);
	
	ally_entered.connect(
		func(entity: Entity):
			
			if state == State.IDLE and entity is Player:
				entity.handle_goober_pickup(self);
			
	);
#	enemy_entered.connect(
#		func(enemy: Entity):
#
#			if Utils.error(enemy is Enemy, "Goober collided with invalid enemy."):
#				return;
#
#			enemy.push_away_from(get_position(), get_current_contact_push_power());
#			enemy.handle_damage(get_current_contact_damage());
#	);

func _ready():
	
	super();
	
	enable_contact_monitoring(8);
	
	set_state(State.IDLE); # Notably weird, does the highlight animation after spawning
	active_timer.timeout.connect(func(): set_state(State.IDLE));
func _physics_process(delta: float):
	pass;
func _integrate_forces(state: PhysicsDirectBodyState2D):
	
	if get_state() != State.ACTIVE:
		return;
	
	_update_speed_factor();
	state.set_angular_velocity(_initial_angular_velocity * _speed_factor);
	_apply_deceleration(state);
func _apply_deceleration(state: PhysicsDirectBodyState2D) -> void:
	_seek_linear_velocity(state, Vector2.ZERO, 0.0, deceleration_linear, deceleration_constant);


func set_state(new_state: State):
	
	if state != new_state:
		
		var old_state:= state;
		state = new_state;
		
		state_changed.emit(old_state, new_state);
func get_state() -> State:
	return state;
#func is_at_rest() -> bool:
#	return linear_velocity.length_squared() <= 2;

func _update_speed_factor() -> void:
	_speed_factor = linear_velocity.length()/throw_speed;
func get_speed_factor() -> float:
	return _speed_factor;

func get_base_throw_speed() -> float:
	return throw_speed;

#func get_current_throw_speed_proportion() -> float:
	#return linear_velocity.length()/get_base_throw_speed();
func get_current_contact_damage() -> float:
	#return resting_contact_damage + (initial_contact_damage - resting_contact_damage) * get_current_throw_speed_proportion();
	return get_speed_factor() * (initial_contact_damage - resting_contact_damage) + resting_contact_damage;
func get_current_contact_push_power() -> float:
	#return resting_contact_push_power + (initial_contact_push_power - resting_contact_push_power) * get_current_throw_speed_proportion();
	return get_speed_factor() * (initial_contact_push_power - resting_contact_push_power) + resting_contact_push_power;

#func handle_enemy_contact(enemy: Enemy) -> void:
#
#	enemy.
#

func handle_picked_up() -> void:
	Utils.error(state == State.IDLE, "Goober picked up while in invalid state.");
	set_state(State.FOLLOWING);
func handle_up_next() -> void:
	Utils.error(state == State.FOLLOWING, "Goober up next from invalid state.");
	set_state(State.HELD);
func handle_thrown(thrower_velocity: Vector2, throw_direction: Vector2) -> void:
	
	if Utils.error(state == State.HELD, "Goober thrown while in invalid state."):
		return;
	
	
	
	# Physics changes
	var throw_velocity:= throw_direction * throw_speed * (
		1.0 + throw_speed_sensitivity * thrower_velocity.dot(throw_direction)
	);
	
	#set_angular_velocity(abs(throw_velocity.x * 0.01 + throw_velocity.y * 0.006) * (-1 if throw_velocity.x < 0 else 1));
	#_initial_angular_velocity = (-1.0 if throw_velocity.x < 0.0 else 1.0) * (
		#abs(throw_velocity.x * 0.010) + 
		#abs(throw_velocity.y * 0.008)
	#);
	
	#_initial_angular_velocity
	
	#set_angular_velocity((randf() - 0.5) * 2.0 * 3.0);
	#_initial_angular_velocity = (randf() - 0.5) * 2.0 * 30.0;
	_initial_angular_velocity = (8.0 + 12.0 * randf()) * (-1.0 if throw_velocity.x < 0.0 else 1.0);
	set_linear_velocity(throw_velocity);
	
	#apply_central_impulse(throw_force);
	
	# State changes
	set_state(State.ACTIVE);
	active_timer.start(active_time);

func handle_enemy_contact(enemy: Enemy) -> void:
	# note that this is called from enemies
	
	#if Utils.error(state == State.ACTIVE, "Goober collided with enemy while in invalid state."):
	#	return;
	
	if state != State.ACTIVE:
		return;
	
	# Keep these lines in this order so that splitter works
	enemy.push_away_from(get_position(), get_current_contact_push_power());
	enemy.handle_damage(get_current_contact_damage());


func lerp_position_to(where: Vector2, factor: float, linear:= 0.0, tolerance:= 0.0, snap_distance:= 2.0) -> void:
	
	# Tolerance = how close do we want it to get
	# Snap distance = just snap to the tolerance if we're within this distance
	
#	if state != State.HELD and state != State.FOLLOWING:
#		print_debug("Error: Attempting to pull goober that is not held.");
#		return;
	
#	var difference:= where - position;
#	var distance:= difference.length();
#
#	if distance <= tolerance:
#		return;
#
#	if distance - tolerance <= snap_distance: # snap if super close
#		position += difference.normalized() * (distance - tolerance);
#	else:
#		position += difference.normalized() * (distance - tolerance) * factor;
	
	if Utils.error(
		state == State.HELD or state == State.FOLLOWING,
		"Error: Attempting to pull goober in invalid state."
	):
		return;
	
	position = Utils.smart_lerp_vector(position, where, factor, linear, tolerance, snap_distance);
func lerp_rotation_to(target_rotation: float, factor: float) -> void:
	lerp_angle(rotation, target_rotation, factor);
func snap_to(target_position: Vector2, target_rotation: float) -> void:
	
	if Utils.error(
		state != State.HELD and state != State.FOLLOWING,
		"Error: Attempting to snap goober in invalid state."
	):
		return;
	
	set_position(target_position);
	set_rotation(target_rotation);

