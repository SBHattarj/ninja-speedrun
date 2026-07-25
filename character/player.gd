class_name Player extends ControlledCharacter

signal teleported()

@export
var camera: Camera2D

@export
var normal_zooom_level_speed := 500.0

@export
var zoom_level_change_speed := 0.1

enum State {
	GROUNDED,
	SOARING,
	FALLING,
	DAMAGE
}
enum Direction {
	LEFT,
	RIGHT
}
enum Modifier {
	NONE,
	WALK
}

@export
var state_animation_name: Dictionary[State, String] = {
	State.GROUNDED: "grounded",
	State.SOARING: "soaring",
	State.FALLING: "falling",
	State.DAMAGE: "damage"
}
@export
var direction_animation_name: Dictionary[Direction, String] = {
	Direction.LEFT: "left",
	Direction.RIGHT: "right"
}
@export
var modifier_animation_name: Dictionary[Modifier, String] = {
	Modifier.WALK: "walk"
}
@export
var animation_seperator := "_"
@export
var sprite: AnimatedSprite2D
@export
var speed_scale_mod := 2.0
@export
var velocity_log_speed_scale_mod := 7.0
@export
var timeout_sprite: AnimatedSprite2D

var current_state := State.GROUNDED:
	set(val):
		if val == current_state: return
		current_state = val
		play_animation()
var current_direction := Direction.RIGHT:
	set(val):
		if val == current_direction: return
		current_direction = val
		play_animation()

var current_modifier := Modifier.NONE:
	set(val):
		if val == current_modifier:
			return
		current_modifier = val
		play_animation()

var movement_block_handler := Signals.make_movement_block_handler()

func play_animation():
	if sprite == null: return
	var state_animation: String = state_animation_name.get(
		current_state, state_animation_name[State.GROUNDED]
	)
	var direction_animation: String = direction_animation_name.get(
		current_direction, direction_animation_name[Direction.RIGHT]
	)
	var modifier_animation: String = modifier_animation_name.get(
		current_modifier, ""
	)
	var animation_name := state_animation+animation_seperator+direction_animation
	if modifier_animation != "":
		animation_name += animation_seperator+modifier_animation
	if sprite.sprite_frames == null: return
	if not sprite.sprite_frames.has_animation(animation_name): return
	sprite.play(animation_name)

func set_state():
	if movement_block_handler.is_blocked:
		current_state = State.DAMAGE
		return
	if is_on_floor():
		current_state = State.GROUNDED
		return
	if velocity.y > 0:
		current_state = State.FALLING
		return
	current_state = State.SOARING

func set_direction():
	if velocity.x > 0:
		current_direction = Direction.RIGHT
		return
	current_direction = Direction.LEFT

func set_modifier():
	if not is_on_floor():
		current_modifier = Modifier.NONE
		return
	if is_zero_approx(velocity.length()):
		current_modifier = Modifier.NONE
		return
	if movement_block_handler.is_blocked:
		current_modifier = Modifier.NONE
	current_modifier = Modifier.WALK

func set_speed_scale():
	if sprite == null: return
	sprite.speed_scale = speed_scale_mod/Engine.time_scale*log(velocity.length())/velocity_log_speed_scale_mod

func _ready() -> void:
	super()
	movement_block_handler.full_unblock.connect(set_state)

func set_next_zoom_level(zoom_level: float, delta: float):
	if timeout_sprite != null:
		if timeout_sprite.is_playing():
			return
	var current_zoom_level := camera.zoom.x
	var zoom_level_change := zoom_level-current_zoom_level
	if abs(zoom_level_change) > zoom_level_change_speed*delta:
		zoom_level = current_zoom_level+zoom_level_change_speed*delta*zoom_level_change/abs(zoom_level_change)
	camera.zoom = Vector2(zoom_level, zoom_level)

func set_time_scale():
	if movement_block_handler.is_blocked:
		Engine.time_scale = 1
		return
	Engine.time_scale = min(max_speed/velocity.length()/10, 1)

func _physics_process(delta: float) -> void:
	super(delta)
	set_modifier()
	if not is_zero_approx(velocity.length()):
		set_time_scale()
		set_speed_scale()
		set_state()
		set_direction()
	if camera == null: return
	if not is_zero_approx(velocity.length()):
		var zoom_level := minf(normal_zooom_level_speed/velocity.length(), 1.5)
		set_next_zoom_level(zoom_level, delta)
	set_next_zoom_level(1.5, delta)
	camera.position = (velocity/4).limit_length(1100)
	camera.position_smoothing_speed = clampf((velocity.length()-camera.position.length())/1000, 5, 20)

func play_timeout():
	if timeout_sprite == null: return
	timeout_sprite.frame = 0
	Engine.time_scale = 1
	var tween := get_tree().create_tween()
	tween.tween_property(timeout_sprite, "modulate", Color(timeout_sprite.modulate, 1.0), 0.3)
	tween.play()
	var result := await AsyncUtils.wait_any([
		func(): await tween.finished,
		func(): await teleported
	])
	tween.stop()
	if result == 1:
		timeout_sprite.modulate.a = 0
		return
	if timeout_sprite.sprite_frames == null:
		timeout_sprite.modulate.a = 0
		return
	if not timeout_sprite.sprite_frames.has_animation("timeout"):
		timeout_sprite.modulate.a = 0
		return
	timeout_sprite.play("timeout")
	await AsyncUtils.wait_any([
		func(): await timeout_sprite.animation_finished,
		func(): await teleported
	])
	timeout_sprite.modulate.a = 0

func teleport(pos: Vector2):
	velocity = Vector2.ZERO
	global_position = pos
	camera.position = Vector2.ZERO
	camera.reset_smoothing()
	teleported.emit()
