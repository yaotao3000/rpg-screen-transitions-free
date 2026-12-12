extends ColorRect
## Attach to a full-rect ColorRect. Supply two textures before calling play().
signal finished
@export_range(0.002, 0.35) var smoothness := 0.035
@export var edge_glow_color := Color(1.0, 0.68, 0.2, 0.8)
var _fx := ShaderMaterial.new()
var _tween: Tween

func _ready() -> void:
	_fx.shader = preload("mask_transition.gdshader")
	material = _fx
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func set_scenes(a: Texture2D, b: Texture2D) -> void:
	_fx.set_shader_parameter("scene_a", a)
	_fx.set_shader_parameter("scene_b", b)

func seek(value: float) -> void:
	_fx.set_shader_parameter("progress", clampf(value, 0.0, 1.0))
	_fx.set_shader_parameter("smoothness", smoothness)
	_fx.set_shader_parameter("edge_glow_color", edge_glow_color)

func play(mask: Texture2D, seconds := 0.7, reverse := false) -> void:
	if _tween and _tween.is_valid():
		_tween.kill()
	_fx.set_shader_parameter("mask_tex", mask)
	_fx.set_shader_parameter("reverse", reverse)
	seek(0.0)
	_tween = create_tween()
	_tween.tween_method(seek, 0.0, 1.0, maxf(seconds, 0.001))
	_tween.tween_callback(finished.emit)
