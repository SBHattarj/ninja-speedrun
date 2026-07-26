extends Node
class_name CountDownTimer

@export
var interval := 2.0
@export
var starting_value := 10

var is_timer_started := false

signal time_changed(value: int)

var timer: Timer = null:
	get():
		if timer != null: return timer
		timer = Timer.new()
		timer.wait_time = interval
		add_child(timer)
		return timer

var value: int = 10:
	set(val):
		if val == value: return
		value = val
		Signals.countdown_change_emit(value)
		time_changed.emit(value)

var movement_block_handler := Signals.make_movement_block_handler()

func _ready() -> void:
	timer.timeout.connect(decrement_value)
	movement_block_handler.start_block.connect(on_movement_block)
	movement_block_handler.full_unblock.connect(on_movement_unblock)
	Signals.checkpoint_reached.connect(on_timeout_changed)
	await get_tree().process_frame
	value = starting_value+Core.timer_buffer*2

func on_movement_block():
	timer.stop()
	value = starting_value+Core.timer_buffer*2

func on_movement_unblock():
	if not is_timer_started: return
	timer.start()

func on_timeout_changed(value_: int):
	if value_ < 0:
		timer.stop()
		is_timer_started = false
		return
	is_timer_started = true
	starting_value = value_
	self.value = value_+Core.timer_buffer*2
	if movement_block_handler.is_blocked: return
	timer.stop()
	timer.start()

func decrement_value(n: int = 1):
	value -= n
	if value == 0:
		Signals.pushback_emit()
