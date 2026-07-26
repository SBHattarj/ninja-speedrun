extends CanvasLayer
@export
var max_speed_color: Color
@export
var zero_speed_color: Color

@export
var prong: Sprite2D
@export
var color_mix_mod: float
@export
var player: Player

var movement_block_handler := Signals.make_movement_block_handler()

var prong_material: ShaderMaterial:
	set(val):
		prong.material = val
		prong_material = val

func _ready() -> void:
	if prong == null: return
	if prong_material == null:
		prong_material = prong.material
	prong_material = prong_material.duplicate()

func _process(delta: float) -> void:
	if player == null: return
	if movement_block_handler.is_blocked:
		prong.rotation = 0
		prong_material.set_shader_parameter("desired_color", zero_speed_color)
		return
	var max_speed := player.max_speed
	var speed := player.velocity.length()
	var speed_ratio := speed/max_speed
	prong_material.set_shader_parameter("desired_color", zero_speed_color.lerp(max_speed_color, speed_ratio*color_mix_mod))
	prong.rotation = speed_ratio*2*PI
	
	
