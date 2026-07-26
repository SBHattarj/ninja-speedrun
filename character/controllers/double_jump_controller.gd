@tool
class_name WallJumpController extends CharacterController

@export
var horizontal_speed := 500
@export
var horizontal_speed_velocity_mod := 100

var movement_block_handler := Signals.make_movement_block_handler()

class DoubleJumpMeta:
	var vertical_speed_on_air := 0.0
	var is_on_wall := false

const double_jump_meta := &"WallJumpController_meta"

func add_double_jump_meta(character: ControlledCharacter) -> void:
	if character.has_meta(double_jump_meta):
		if character.get_meta(double_jump_meta) is DoubleJumpMeta:
			return
	character.set_meta(double_jump_meta, DoubleJumpMeta.new())

func register(character: ControlledCharacter) -> void:
	add_double_jump_meta(character)
	character.physics_process_controllers.add(self)

func unregister(character: ControlledCharacter) -> void:
	if character.has_meta(double_jump_meta):
		character.remove_meta(double_jump_meta)
	pass

func jump(character: ControlledCharacter) -> void:
	var meta: DoubleJumpMeta = character.get_meta(double_jump_meta)
	if meta == null: return
	if not meta.is_on_wall:
		return
	meta.is_on_wall = false
	if is_zero_approx(meta.vertical_speed_on_air):
		return
	character.velocity.x = -meta.vertical_speed_on_air
	character.velocity.y = min(-horizontal_speed, character.velocity.y)-character.velocity.length()/horizontal_speed_velocity_mod
	var button_controller_meta: ButtonController.ButtonControllerMeta = character.get_meta(ButtonController.button_controller_meta)
	if button_controller_meta == null: return
	if not button_controller_meta.cayotee_timer.is_stopped():
		button_controller_meta.cayotee_timer.stop()
		button_controller_meta.cayotee_timer.timeout.emit()
	button_controller_meta.jump_timer.start()



func _physics_process(character: ControlledCharacter, delta: float) -> void:
	if movement_block_handler.is_blocked: return
	var meta: DoubleJumpMeta = character.get_meta(double_jump_meta)
	if meta == null: return
	var button_meta: ButtonController.ButtonControllerMeta = character.get_meta(ButtonController.button_controller_meta)
	if button_meta == null: return
	if not meta.is_on_wall and character.is_on_wall_only():
		meta.is_on_wall = true
		button_meta.can_jump = false
	if not button_meta.jump_accept_timer.is_stopped() and meta.is_on_wall:
		button_meta.jump_accept_timer.stop()
		button_meta.jump_accept_timer.timeout.emit()
		jump(character)
	if character.is_on_floor():
		meta.is_on_wall = false
		meta.vertical_speed_on_air = character.velocity.x
		return
	
	if meta.is_on_wall and not character.is_on_wall_only():
		button_meta.cayotee_timer.start()
		button_meta.cayotee_timer.timeout.connect(func(): meta.is_on_wall = false, CONNECT_ONE_SHOT)
	if abs(character.velocity.x) > abs(meta.vertical_speed_on_air) or is_equal_approx(abs(character.velocity.x), abs(meta.vertical_speed_on_air)):
		meta.vertical_speed_on_air = character.velocity.x
