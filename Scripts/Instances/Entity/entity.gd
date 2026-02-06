extends RigidBody2D
class_name Entity


signal entity_entered(entity: Entity);
signal entity_exited(entity: Entity);

signal ally_entered(entity: Entity);
signal ally_exited(entity: Entity);
signal enemy_entered(entity: Entity);
signal enemy_exited(entity: Entity);
signal neutral_entered(entity: Entity);
signal neutral_exited(entity: Entity);

signal dealt_damage();
#signal died();

signal spawn_requested(new_entity: Entity); # kind of hell


#enum ShapeState { ENABLED, DISABLED }
#enum ProxyState { ENABLED, MONITORING, MONITORABLE, DISABLED }

#enum ShapeState { ENABLED, DISABLED }
enum Team { ENEMY = -1, NEUTRAL = 0, PLAYER = 1 }


#const COLLISION_BODY := 1;
#const COLLISION_PROXY_ := 2;
#const COLLISION_

# Components

@export var sprite: EntitySprite;

@export var collision_shape: CollisionShape2D;
@export var collision_proxy: Area2D;

var collision_proxy_shape: CollisionShape2D;

# Descriptors
var team:= Team.NEUTRAL;

# Stats
var health:= CappedValue.new();



func _init():
	
	_bind_entity_detection_signal(body_entered, handle_entity_entered);
	_bind_entity_detection_signal(body_exited, handle_entity_exited);
	
	_bind_entity_alignment_detection_signals(entity_entered, ally_entered, enemy_entered, neutral_entered);
	_bind_entity_alignment_detection_signals(entity_exited, ally_exited, enemy_exited, neutral_exited);
func _ready() -> void:
	
#	if collision_shape:
#		set_inertia(1.0/PhysicsServer2D.body_get_direct_state(get_rid()).inertia);
	if collision_proxy:
		_init_collision_proxy(collision_proxy);
func _process(delta: float) -> void:
	pass;

func _bind_entity_detection_signal(body_signal: Signal, callback: Callable) -> void:
	body_signal.connect(
		func(body: Node):
			if body is Entity:
				#entity_signal.emit(body);
				callback.call(body);
	);
func _bind_entity_alignment_detection_signals(entity_signal: Signal, ally_signal: Signal, enemy_signal: Signal, neutral_signal: Signal):
	
	entity_signal.connect(
		
		func(entity: Entity):
			
			if is_ally(entity):
				ally_signal.emit(entity);
			elif is_enemy(entity):
				enemy_signal.emit(entity);
			else:
				neutral_signal.emit(entity);
		
	);
func _bind_proxy_detection_signal(area_signal: Signal, callback: Callable) -> void: # prob don't use
	
	area_signal.connect(
		func(area: Node):
			
			if area is Area2D:
				
				var parent: Node;
				
				if parent and parent is Entity:
					callback.call(parent);
	);
func _get_proxy_collision_shape() -> CollisionShape2D:
	
	for child in collision_proxy.get_children():
		if child is CollisionShape2D:
			return child;
	
	return null;
func _init_collision_proxy(proxy: Area2D) -> void:
	
	collision_proxy = proxy;
	_bind_entity_detection_signal(proxy.body_entered, handle_entity_entered);
	_bind_entity_detection_signal(proxy.body_exited, handle_entity_exited);
	#_bind_proxy_detection_signal(proxy.area_entered, handle_entity_entered);
	#_bind_proxy_detection_signal(proxy.area_exited, handle_entity_exited);
	# Something colliding with the proxy is treated as if it collided with the entity itself
	
	# Give the proxy a collision shape if it doesn't have one
	collision_proxy_shape = _get_proxy_collision_shape();
	
	if collision_proxy_shape == null:
		
		collision_proxy_shape = CollisionShape2D.new();
		collision_proxy_shape.set_shape(collision_shape.get_shape());
		proxy.add_child(collision_proxy_shape);
func _create_collision_proxy(collision_layer: int, collision_mask: int) -> void:
	
	var proxy:= Area2D.new();
	
	proxy.set_collision_layer(collision_layer);
	proxy.set_collision_mask(collision_mask);
	
	_init_collision_proxy(proxy);
	add_child(proxy);

func clone():
	pass;

#func get_speed() -> float:
#	return speed;
func get_team() -> int:
	return team;

func is_ally(entity: Entity) -> bool:
	return team * entity.get_team() > 0;
func is_enemy(entity: Entity) -> bool:
	return team * entity.get_team() < 0;
func is_not_ally(entity: Entity) -> bool:
	return !is_ally(entity);
func is_not_enemy(entity: Entity) -> bool:
	return !is_enemy(entity);

func is_enemy_team() -> bool:
	return team < 0;
func is_neutral_team() -> bool:
	return team == 0;
func is_player_team() -> bool:
	return team > 0;

# Physics Methods
#func set_collision_state(collision_state: CollisionState, proxy_state: ProxyState) -> void:
#	set_collision_enabled(new_state & COLLISION_BODY);
#	set_proxy_enabled(new_state & COLLISION_PROXY);

func handle_body_entered(body: Node) -> void:
	if body is Entity:
		handle_entity_entered(body);
func handle_body_exited(body: Node) -> void:
	if body is Entity:
		handle_entity_exited(body);
func handle_entity_entered(entity: Entity) -> void:
	entity_entered.emit(entity);
func handle_entity_exited(entity: Entity) -> void:
	entity_exited.emit(entity);

#func set_collision_state(shape_state: ShapeState, proxy_state: ProxyState) -> void:
#	set_shape_state(ShapeState.ENABLED);
#	set_proxy_state(proxy_state);
#func set_shape_state(new_state: ShapeState) -> void:
#	set_shape_enabled(new_state != ShapeState.DISABLED);
#	set_collision_detection_enabled(new_state == ShapeState.ENABLED);
#func set_proxy_state(new_state: ProxyState) -> void:
#	set_proxy_enabled(new_state != ProxyState.DISABLED);
#	set_proxy_monitorable(new_state == ProxyState.ENABLED or new_state == ProxyState.MONITORABLE);
#	set_proxy_monitoring(new_state == ProxyState.ENABLED or new_state == ProxyState.MONITORING);

func set_contact_monitoring(new_monitoring: bool) -> void:
	set_contact_monitor(new_monitoring);
func enable_contact_monitoring(max_contacts = max_contacts_reported) -> void:
	set_contact_monitoring(true);
	set_max_contacts_reported(max_contacts);
func disable_contact_monitoring() -> void:
	set_contact_monitoring(false);

func set_collision_enabled(new_enabled: bool) -> void:
	if collision_shape != null:
		collision_shape.set_disabled.call_deferred(!new_enabled);
func enable_collision() -> void:
	set_collision_enabled(true);
func disable_collision() -> void:
	set_collision_enabled(false);

func set_collision_detection_enabled(new_enabled: bool, max_contacts:= max_contacts_reported) -> void:
	set_max_contacts_reported(max_contacts);
	set_contact_monitor(new_enabled);

func set_proxy_monitoring(new_monitoring: bool) -> void:
	if collision_proxy != null:
		collision_proxy.set_monitoring(new_monitoring);
func set_proxy_monitorable(new_monitorable: bool) -> void:
	if collision_proxy != null:
		collision_proxy.set_monitorable(new_monitorable);
func set_proxy_enabled(new_enabled: bool) -> void:
	
	if collision_proxy_shape != null:
		collision_proxy_shape.set_disabled.call_deferred(!new_enabled);
func enable_proxy() -> void:
	set_proxy_enabled(true);
func disable_proxy() -> void:
	set_proxy_enabled(false);

#func _seek_upright(state: PhysicsDirectBodyState2D, righting_power: float) -> void:
#	state.angular_velocity += (state.transform.get_rotation() * -righting_power);
#func _force_angular_damp(damp:= angular_damp) -> void:
#
func _damp_factor(damp: float, step: float) -> float:
	return max(0.0, 1.0 - damp * step);
func _force_linear_damp(state: PhysicsDirectBodyState2D, damp:= linear_damp, snap:= 0.0) -> void:
	
	if state.linear_velocity.length_squared() <= snap * snap:
		state.set_linear_velocity(Vector2.ZERO);
	else:
		state.linear_velocity *= _damp_factor(damp, state.get_step());
func _force_angular_damp(state: PhysicsDirectBodyState2D, damp:= angular_damp, snap:= 0.0) -> void:
	
	if abs(state.get_angular_velocity()) <= snap:
		state.set_angular_velocity(0.0);
	else:
		state.angular_velocity *= _damp_factor(damp, state.get_step());
func _seek_rotation(state: PhysicsDirectBodyState2D, angle: float, power: float, linear:= 0.5, constant:= 0.0) -> void:
	#Utils.angle_difference(angle, get_rotation())
#	apply_torque(power * Utils.smart_lerp_angle_delta(
#		get_rotation(), angle, linear, constant
#	));
	#apply_torque(target_angular_velocity - angular_velocity);
	
	#var friction:= 0.9;
	#var target_angular_velocity:= power * sin(0.5 * Utils.angle_difference(angle, get_rotation()));
	var target_angular_velocity:= 1/PI * power * Utils.angle_difference(angle, get_rotation());
	state.angular_velocity += Utils.smart_lerp_delta(
		state.angular_velocity, target_angular_velocity, linear, constant, 0.0, 0.0, state.get_step()
	);
	#state.angular_velocity *= (1.0 - state.get_step() * friction);
	#state.angular_velocity -= (state.angular_velocity * 0.1);
	#var _target_angular_velocity:= power * sin(Utils.angle_difference(angle, get_rotation()));
	#print(_target_angular_velocity/power);
	
#	apply_torque(power * Utils.smart_lerp_delta(
#		get_rotation(), angle, linear, constant
#	));
	
#	apply_torque(Utils.smart_lerp_delta(
#		get_angular_velocity(), _target_angular_velocity, linear, constant
#	));
func _seek_upright(state: PhysicsDirectBodyState2D, power: float, linear:= 0.5, constant:= 0.0) -> void:
	_seek_rotation(state, 0.0, power, linear, constant);
func _sway(state: PhysicsDirectBodyState2D, direction: Vector2, sway: float, power: float, linear: float, constant: float) -> void:
	_seek_rotation(state, direction.x * sway, power, linear, constant);
#func _seek_angle(angle: float, power: float, linear:= 0.5, constant:= 0.0) -> void:
#	#Utils.angle_difference(angle, get_rotation())
##	apply_torque(power * Utils.smart_lerp_angle_delta(
##		get_rotation(), angle, linear, constant
##	));
#	#apply_torque(target_angular_velocity - angular_velocity);
#
#	var _target_angular_velocity:= power * sin(Utils.angle_difference(angle, get_rotation()));
#	print(_target_angular_velocity/power);
#
##	apply_torque(power * Utils.smart_lerp_delta(
##		get_rotation(), angle, linear, constant
##	));
#
#	apply_torque(Utils.smart_lerp_delta(
#		get_angular_velocity(), _target_angular_velocity, linear, constant
#	));
#func _seek_upright(power: float, linear:= 0.5, constant:= 0.0) -> void:
#	_seek_angle(0.0, power, linear, constant);
func _seek_linear_velocity(state: PhysicsDirectBodyState2D, direction: Vector2, speed: float, linear: float, constant: float) -> void:
	
	state.set_linear_velocity(
		Utils.smart_lerp_vector(
			state.get_linear_velocity(),
			direction * speed,
			linear,
			constant,
			0.0,
			0.0,
			state.get_step()
		)
	);
	
func _move(direction: Vector2, move_speed: float) -> void:
	apply_central_force(direction.normalized() * move_speed);

func handle_damage(amount: float) -> void:
	#if health != null:
	health.change_value(-amount);






func push_away_from(where: Vector2, power: float) -> Vector2:
	var impulse: Vector2 = power * (get_position() - where).normalized();
	apply_central_impulse(impulse);
	return impulse;
func pull_towards(where: Vector2, power: float) -> Vector2:
	#apply_central_impulse((where - get_position()).normalized() * power);
	return push_away_from(where, -power);

#static func register(new_entity: Node):
#
#	new_entity.set_meta("components", []);
#static func get_components(entity: Node) -> Array[]:
#	return entity.get_meta("components")
