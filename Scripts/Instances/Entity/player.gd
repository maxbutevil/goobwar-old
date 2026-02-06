class_name Player
extends Entity


@export var max_health:= 100.0;
@export var speed:= 600.0;
@export var acceleration_linear:= 4.0;
@export var acceleration_constant:= 100.0;

@export var immunity_time:= 0.3;
@export var throw_power_multiplier:= 1.0;

@export var goober_capacity:= 3;

@onready var immunity_timer:= ImmunityTimer.new(immunity_time, self);



var goobers: Array[Goober];
var _snap_held_goober: bool;

#var _target_velocity: Vector2;
#var _input_direction: Vector2;
#var _pending_impulse_force: Vector2;

func _init():
	
	super();
	
	team = Team.PLAYER;
	#speed = 700.0;
	
	#health = CappedValue.new(max_health);
	
	_init_signals();
func _init_signals() -> void:
	
	health.value_changed.connect(
		func(old_value: int, new_value: int):
			if new_value < old_value:
				sprite.blink(Color(1.3, 0.5, 0.5), 0.25);
	);
	health.depleted.connect(
		func():
			pass;
	);
	
	enemy_entered.connect(
		func(entity: Entity):
			
			if entity is Enemy:
				handle_enemy_contact(entity);
			
	);
func _ready() -> void:
	
	super();
	
	health.set_value_and_max(max_health);
	
	#set_angular_damp(2.0);
	#set_use_custom_integrator(true);
	
	enable_contact_monitoring(8);
	#set_shape_enabled(true);
func _process(delta: float) -> void:
	
	if Input.is_action_just_pressed("throw"):
		attempt_throw_goober();
func _physics_process(delta: float) -> void:
	
	# Right faster when not moving
	#_seek_upright(50000);
	#apply_torque(_target_velocity.x * 10);
	#_handle_movement();
	
	pull_goobers();
func _integrate_forces(state: PhysicsDirectBodyState2D) -> void:
	#var _target_angle:= _input_direction.x * MOVEMENT_ANGLE;
	#var _target_angle:= 0.0;
	#_seek_angle(state, _target_angle, 240.0, 0.5);
	_handle_movement_input(state);

func get_throw_power_multiplier() -> float:
	return throw_power_multiplier;

# Physics
func _get_input_direction() -> Vector2:
	return Input.get_vector(
		"move_left",
		"move_right",
		"move_up",
		"move_down"
	);
func _handle_movement_input(state: PhysicsDirectBodyState2D) -> void:
	
	const MOVEMENT_ANGLE:= 0.4;
	
	#_target_velocity = _get_target_velocity();
	var input_direction:= _get_input_direction();
	
	#var target_angle:= input_direction.x * MOVEMENT_ANGLE;
	
	_sway(state, input_direction, 0.4, 160.0, 3.0, 0.01);
	_seek_linear_velocity(
		state,
		input_direction,
		speed,
		acceleration_linear,
		acceleration_constant
	);
	
	
	#_seek_angle(state, target_angle, 160.0, 3.0, 0.01);
	_force_angular_damp(state, 0.5);
	
#	var target_linear_velocity:= input_direction * speed;
#
#	var acceleration: Vector2;
#	var torque: float;
#
#
#
#	if linear_velocity.length_squared() < speed * speed:
#		#_seek_angle(_target_angle, 240.0, 0.5, 0.02);
#		apply_central_force(Utils.smart_lerp_vector_delta(
#			linear_velocity, target_linear_velocity,
#			0.2, 1.0,
#			0.0, 0.1s
#		) * 16.0);
#	else:
#		#_seek_angle(_target_angle, 160.0);
#		apply_central_force(Utils.smart_lerp_vector_delta(
#			linear_velocity, target_linear_velocity,
#			0.36, 1.0,
#			0.0, 0.1
#		) * 16.0);
	
	
	
	#	_seek_angle(_input_direction.x * MOVEMENT_ANGLE, 200.0);
	#else:
	#_seek_angle(_input_direction.x * MOVEMENT_ANGLE, 300.0, 0.5, 2.0);
	#angular_velocity *= 0.98;
	
	#apply_torque(Utils.smart_lerp_delta(
	#	rotation, _input_direction.x * 0.6,
	#	0.5, 0.2
	#) * 40000.0);
	
	#state.apply_force(
		
	#);
	
	
	
#	state.set_linear_velocity(
#		Utils.smart_lerp_vector(
#			_target_velocity,
#			0.5 if state.linear_velocity.length_squared() < _target_velocity else 0.15
#		)
#
#	);
	
#	state.linear_velocity = state.linear_velocity.lerp(
#		_target_velocity,
#		0.5 if state.linear_velocity.length_squared() < _target_velocity.length_squared() else 0.15
#	); # speed up quickly, slow down slowly
	
	# right more quickly if not moving
	#state.angular_velocity += _target_velocity.x * 0.0008; # turn while moving left/right
	#state.angular_velocity *= 0.9;
	pass;


func push_away_from(where: Vector2, power: float, spin:= true) -> Vector2:
	var impulse:= super(where, power);
	
	if spin:
		apply_torque_impulse(
			6.0 * (-1.0 if impulse.x < 0.0 else 1.0) * (
				impulse.length() #abs(impulse.x) + abs(impulse.y)
			)
		);
	
	#state.angular_velocity += (-1 if _pending_impulse_force.x < 0 else 1) * (
	#	abs(_pending_impulse_force.x * 0.026) +
	#	abs(_pending_impulse_force.y * 0.022)
	#);
	return impulse;

# Enemy/Health Stuff
func handle_damage(amount: float) -> void:
	
	if immunity_timer.time_left > 0.001:
		return;
	
	immunity_timer.start(immunity_time);
	super(amount);
func handle_enemy_contact(enemy: Enemy) -> void:
	
	handle_damage(enemy.get_contact_damage());
	
	#var target_velocity:= enemy.get_contact_push_power() * enemy.get_position().direction_to(position);
	# some crazy pending push lerp bullshit that uses _integrate_forces, I guess
	
	push_away_from(enemy.get_position(), enemy.get_contact_push_power());

# Goober management
func handle_goober_pickup(goober: Goober) -> void:
	
	#if Utils.error(goober.state == Goober.State.IDLE, "Attempted to handle pickup of goober in invalid state."):
	#	return;
	
	attempt_pick_up_goober(goober);

func has_goober() -> bool:
	return !goobers.is_empty();
func get_held_goober() -> Goober:
	return goobers.front();
func attempt_pick_up_goober(goober: Goober) -> void:
	
	if goober.state == Goober.State.IDLE and goobers.size() < goober_capacity:
		pick_up_goober(goober);
func pick_up_goober(goober: Goober) -> void:
	
	goobers.push_back(goober);
	goober.handle_picked_up();
	
	if goobers.size() == 1:
		update_held_goober();
func attempt_throw_goober() -> Goober:
	return throw_goober() if has_goober() else null;
func throw_goober() -> Goober:
	
	if Utils.error(has_goober()):
		return;
	
	var direction: Vector2 = get_global_position().direction_to(get_global_mouse_position()).normalized();
	
	var goober: Goober = goobers.pop_front();
	goober.handle_thrown(get_linear_velocity()/speed, direction * throw_power_multiplier);
	
	if has_goober():
		goobers.front().handle_up_next();
	
	return goober;



func update_held_goober() -> void:
	
	if Utils.error(!goobers.is_empty()):
		return;
	
	var held_goober:= get_held_goober();
	
	if held_goober.get_state() != Goober.State.HELD:
		held_goober.handle_up_next();
		_snap_held_goober = false;


func pull_goobers() -> void:
	
	if goobers.is_empty():
		return;
	
	# Held goober
	var held_goober: Goober = goobers.front();
	
	if _snap_held_goober:
		held_goober.set_position(get_position());
		held_goober.set_rotation(get_rotation());
	else:
		held_goober.lerp_position_to(get_position(), 0.5);
		held_goober.lerp_rotation_to(get_rotation(), 0.2);
		
		if held_goober.get_position().distance_squared_to(get_position()) < 7 * 7:
			_snap_held_goober = true;
	
	# Following goobers
	for i in range(1, goobers.size()):
		goobers[i].lerp_position_to(goobers[i - 1].get_position(), 0.24, 0.5, 50.0);

#class GooberManager:
#
#	var goobers: Array[Goober];
#	var capacity: int;
#
#	func _init(_capacity: int):
#		capacity = _capacity;
#
#	func is_full() -> bool:
#		return goobers.size() >= capacity;




