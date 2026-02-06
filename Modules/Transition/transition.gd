extends ColorRect
class_name Transition

signal started();
signal peaked();
signal finished();


@export_range(0.0, 2.0) var time:= 1.0;
#@export_range(-1.0, 1.0) var peak:= 0.5;

@export var _shader: Shader;

var _tween: Tween;

func _init():
	
	#set_anchors_and_offsets_preset(PRESET_FULL_RECT);
	set_anchors_preset(PRESET_FULL_RECT);
	set_color(Color.TRANSPARENT);
	set_mouse_filter(MOUSE_FILTER_IGNORE);
	
	set_visible(false);
	set_process(false);
func _ready():
	
	set_anchors_and_offsets_preset(PRESET_FULL_RECT); # control node rework and its consequences
	
	if !material:
		material = ShaderMaterial.new();
		material.set_shader(_shader);
	
	_set_progress(-1.0);

func is_active() -> bool:
	return _tween and _tween.is_running();
func start() -> void:
	
	#stop();
	
	if Utils.error(!is_active(), "Transition started while already active."):
		return;
	
	_tween = create_tween();
	_tween.tween_method(_set_progress, -1.0, 0.0, time * 0.5);
	_tween.tween_callback(_peak);
	_tween.tween_method(_set_progress, 0.0, 1.0, time * 0.5);
	_tween.tween_callback(_finish);
	
	_start();
	
func stop() -> void:
	
	if is_active():
		_tween.stop();
		_finish();
	
	_tween = null;

func _start() -> void:
	set_visible(true);
	set_process(true);
	started.emit();
func _peak() -> void:
	peaked.emit();
func _finish() -> void:
	
	if _tween:
		_tween.stop();
		_tween = null;
	
	set_visible(false);
	set_process(false);
	#_set_progress(0);
	
	finished.emit();

func _set_progress(progress: float) -> void:
	material.set_shader_parameter("progress", progress);



#shader_material.set_shader_parameter("pixel_size", _get_pixel_size());

#connect("resized",Callable(self,"_on_resized"));

#func _get_pixel_size():
#	return Vector2(
#		1/size.x if size.x > 0 else 0.01,
#		1/size.y if size.y > 0 else 0.01
#	);
#	pass;
#
#func _on_resized():
#	shader_material.set_shader_parameter("pixel_size", _get_pixel_size());





