@tool
class_name ButtonController extends CharacterController

@export
var vertical_acceleration: float
@export
var deceleration_modifier: float
@export
var jump_acceleration: float
@export
var jump_velocity: float
@export
var jump_velocity_mod: float = 50.0
@export
var jump_decceleration: float
@export
var jump_time: float
@export
var cayotee_time: float
@export
var jump_accept_time: float

var movement_block_handler := Signals.make_movement_block_handler()

const button_controller_meta := &"ButtonController_meta"

class ButtonControllerMeta:
	var vertical_acceleration: float = 0
	var cayotee_timer: Timer
	var jump_timer: Timer
	var jump_accept_timer: Timer
	var horizontal_acceleration: float
	var can_jump: bool = true
	var connected_callable_press: Callable
	var connected_callable_release: Callable
	func get_vertical_acceleration(character: ControlledCharacter, deceleration_modifier: float) -> float:
		if is_zero_approx(character.velocity.x):
			return vertical_acceleration
		var velocity_direction := ceili(character.velocity.x/absf(character.velocity.x))
		if is_zero_approx(vertical_acceleration):
			return -velocity_direction
		var acceleration_direction := ceili(vertical_acceleration/absf(vertical_acceleration))
		if velocity_direction != acceleration_direction:
			return vertical_acceleration*deceleration_modifier
		return vertical_acceleration
	
	func set_horizontal_acceleration(jump_acceleration: float):
		if not can_jump: return
		if not cayotee_timer.is_stopped():
			cayotee_timer.stop()
			cayotee_timer.timeout.emit()
		can_jump = false
		horizontal_acceleration = jump_acceleration
		jump_timer.start()

func set_button_controller_meta(character: ControlledCharacter) -> ButtonControllerMeta:
	if character.has_meta(button_controller_meta):
		var button_controller_meta_var = character.get_meta(button_controller_meta)
		if button_controller_meta_var is ButtonControllerMeta:
			return null
	
	var meta := ButtonControllerMeta.new()
	var cayotee_timer := Timer.new()
	cayotee_timer.ignore_time_scale = true
	cayotee_timer.wait_time = cayotee_time
	cayotee_timer.one_shot = true
	character.add_child(cayotee_timer)
	meta.cayotee_timer = cayotee_timer
	var jump_timer := Timer.new()
	jump_timer.ignore_time_scale = true
	jump_timer.wait_time = jump_time
	jump_timer.one_shot = true
	character.add_child(jump_timer)
	meta.jump_timer = jump_timer
	var jump_accept_timer = Timer.new()
	jump_accept_timer.ignore_time_scale = true
	jump_accept_timer.wait_time = jump_accept_time
	jump_accept_timer.one_shot = true
	character.add_child(jump_accept_timer)
	meta.jump_accept_timer = jump_accept_timer
	character.set_meta(button_controller_meta, meta)
	return meta

func get_character_meta(character: ControlledCharacter) -> ButtonControllerMeta:
	return character.get_meta(button_controller_meta) as ButtonControllerMeta

func register(character: ControlledCharacter) -> void:
	character.physics_process_controllers.add(self)
	var meta := set_button_controller_meta(character)
	if meta == null: return
	meta.connected_callable_press = _on_direction_pressed.bind(character)
	Signals.player_direction_button_pressed.connect(meta.connected_callable_press)
	meta.connected_callable_release = _on_direction_released.bind(character)
	Signals.player_direction_button_released.connect(meta.connected_callable_release)

func unregister(character: ControlledCharacter) -> void:
	var meta := get_character_meta(character)
	Signals.player_direction_button_pressed.disconnect(meta.connected_callable_press)
	Signals.player_direction_button_released.disconnect(meta.connected_callable_release)
	character.remove_meta(button_controller_meta)

func _on_direction_pressed(direction: Signals.DirectionButtons, character: ControlledCharacter):
	if not character.can_process():
		return
	var meta := get_character_meta(character)
	match direction:
		Signals.DirectionButtons.UP:
			#if not meta.can_jump: return
			meta.jump_accept_timer.start()
		Signals.DirectionButtons.LEFT:
			meta.vertical_acceleration = Input.get_axis("left", "right")
		Signals.DirectionButtons.RIGHT:
			meta.vertical_acceleration = Input.get_axis("left", "right")

func _on_direction_released(direction: Signals.DirectionButtons, character: ControlledCharacter):
	var meta := get_character_meta(character)
	match direction:
		Signals.DirectionButtons.UP:
			if meta.jump_timer.is_stopped(): return
			meta.jump_timer.stop()
			meta.jump_timer.timeout.emit()
		Signals.DirectionButtons.LEFT:
			meta.vertical_acceleration = Input.get_axis("left", "right")
		Signals.DirectionButtons.RIGHT:
			meta.vertical_acceleration = Input.get_axis("left", "right")

func _physics_process(character: ControlledCharacter, delta: float) -> void:
	if movement_block_handler.is_blocked: return
	var meta := get_character_meta(character)
	if not is_zero_approx(meta.horizontal_acceleration) and character.is_on_floor():
		meta.horizontal_acceleration = 0
	if character.is_on_floor() and meta.cayotee_timer.is_stopped():
		meta.can_jump = true
	if not meta.jump_accept_timer.is_stopped() and meta.can_jump:
		meta.jump_accept_timer.stop()
		meta.jump_accept_timer.timeout.emit()
		character.velocity.y = -jump_velocity-character.velocity.length()/jump_velocity_mod
		meta.set_horizontal_acceleration(jump_acceleration)
		meta.jump_timer.start()
		meta.can_jump = false
	if meta.jump_timer.is_stopped() and not character.is_on_floor():
		meta.horizontal_acceleration -= jump_decceleration*delta
	if not character.is_on_floor() and meta.can_jump and meta.cayotee_timer.is_stopped():
		meta.cayotee_timer.start()
		meta.cayotee_timer.timeout.connect(func(): meta.can_jump = character.is_on_floor(), CONNECT_ONE_SHOT)
	if character.is_on_floor() and not meta.cayotee_timer.is_stopped():
		meta.cayotee_timer.stop()
		meta.cayotee_timer.timeout.emit()
	character.velocity.y -= meta.horizontal_acceleration*delta
	character.velocity.x += meta.get_vertical_acceleration(character, deceleration_modifier)*vertical_acceleration*delta
