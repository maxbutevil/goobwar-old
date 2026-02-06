class_name TweenTrack

const BASE_TWEEN_DURATION:= 0.2;
const BASE_BLINK_DURATION:= 0.3;
const BASE_BLINK_RAMP := 0.3;

var node: Node;
var property: String;

var _tween: Tween;
var _target;

var _base_tween_duration:= BASE_TWEEN_DURATION;
var _base_blink_duration:= BASE_BLINK_DURATION;
var _base_blink_ramp:= BASE_BLINK_RAMP;

func _init(_node: Node, _property: String):
	node = _node;
	property = _property;

func _kill_tween(_finish:= false) -> bool:
	
	if _tween == null:
		return false;
	
	if _tween.is_running():
	
		if _finish:
			_tween.custom_step(10000.0);
		
		_tween.kill();
		_tween = null;
		return true;
	
	_tween = null;
	return false;
func kill_tween() -> bool:
	return _kill_tween(false);
func finish_tween() -> bool:
	return _kill_tween(true);

func _refresh_tween(finish_current:= false) -> void:
	_kill_tween(finish_current);
	_tween = node.create_tween();
func _tween_to(target, duration:= _base_tween_duration, finish_current:= true) -> void:
	_refresh_tween(finish_current);
	_tween.tween_property(node, property, target, duration);
func _tween_to_target(duration:= _base_tween_duration, finish_current:= true) -> void:
	_tween_to(_target, duration, finish_current);

func set_target_notween(new_target) -> void:
	_target = new_target;
func set_target(new_target, tween_duration:= _base_tween_duration, finish_current:= true) -> void:
	_target = new_target;
	_tween_to_target(tween_duration, finish_current);

func scale_target(factor: float, tween_duration:= _base_tween_duration) -> void:
	set_target(_target * factor, tween_duration);

func blink(blink_target, duration:= _base_blink_duration, ramp:= _base_blink_ramp) -> void:
	
	ramp = clamp(ramp, 0.0, 0.5);
	
	_refresh_tween();
	_tween.tween_property(node, property, blink_target, duration * ramp);
	_tween.tween_interval(duration * (1.0 - ramp * 2.0));
	_tween.tween_property(node, property, _target, duration * ramp);



