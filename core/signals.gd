@tool
extends Node

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

class IdGenerator:
	var next_id: int = 0
	var free_ids: Set = Set.new()
	func get_id() -> int:
		if free_ids.is_empty():
			var id := next_id
			next_id += 1
			return id
		var id: int = free_ids.values()[0]
		free_ids.delete(id)
		return id
	func return_id(id: int):
		free_ids.add(id)
class IdAwaiter:
	signal id_await(arg: Array)
	var search_id: int
	var id_index: int
	var s: Signal
	func _init(s: Signal, search_id: int, id_index: int):
		self.s = s
		self.search_id = search_id
		self.id_index = id_index
		s.connect(id_await_caller)

	func id_await_caller(...arg):
		var id = arg[id_index]
		if id != search_id: return
		s.disconnect(id_await_caller)
		arg.remove_at(id_index)
		id_await.emit(arg)

class BlockHandler:
	signal full_unblock
	signal start_block
	var block_ids := Set.new()
	var is_blocked: bool:
		get(): return not block_ids.is_empty()
	func _init(block_signal: Signal, unblock_signal: Signal):
		block_signal.connect(_on_block)
		unblock_signal.connect(_on_unblock)
	func _on_block(id: int):
		if not is_blocked:
			start_block.emit()
		block_ids.add(id)
	func _on_unblock(id: int):
		block_ids.delete(id)
		if not block_ids.is_empty(): return
		full_unblock.emit()
	func wait_for_unblock() -> void:
		if not is_blocked: return
		await full_unblock
	func force_unblock() -> void:
		if block_ids.is_empty():
			return
		block_ids.clear()
		full_unblock.emit()
class RegisterableAsyncQueue:
	var ids := Set.new()
	var last_id := -1
	signal end_signal(id)
	var has_item: bool:
		get(): return not ids.is_empty()
	func wait_queue(id: int):
		if not has_item:
			ids.add(id)
			last_id = id
			return
		var current_last_id = last_id
		ids.add(id)
		last_id = id
		await Signals.wait_for_id(end_signal, current_last_id)
	func register(c: Callable) -> Callable:
		var wrapper := func(...args):
			var id := Signals.global_id_generator.get_id()
			await wait_queue(id)
			var result = await c.callv(args)
			end_signal.emit(id)
			ids.delete(id)
			Signals.global_id_generator.return_id(id)
			return result
		return wrapper

class RegisterableAsyncPriorityQueue:
	class Entry:
		var priority: int
		func _init(priority: int) -> void:
			self.priority = priority
	var tasks: Array[Entry] = []
	signal next_turn(id: int)
	func next_turn_emit(id: int):
		next_turn.emit(id)
	func add_task(entry: Entry):
		for i in range(len(tasks)):
			var task := tasks[i]
			if entry.priority > task.priority:
				tasks.insert(i, entry)
				return
		tasks.append(entry)
	
	func wait_for_turn(entry: Entry):
		add_task(entry)
		if len(tasks) <= 1:
			return
		await Signals.wait_for_id(next_turn, entry.get_instance_id())
	func task_done(entry: Entry):
		tasks.erase(entry)
		if len(tasks) < 1: return
		next_turn_emit(tasks[0].get_instance_id())
	func register(c: Callable) -> Callable:
		var wrapper := func(...args):
			var priority = args[-1]
			args.remove_at(-1)
			var entry := Entry.new(priority)
			await wait_for_turn(entry)
			var result: Variant = await c.callv(args)
			task_done(entry)
			return result
		return wrapper

func wait_for_id(s: Signal, id: int, id_index: int = 0) -> Array[Variant]:
	return await IdAwaiter.new(s, id, id_index).id_await

var global_id_generator := IdGenerator.new()

func register_ided_handler(c: Callable, starter: Signal, start_id_location: int, ender: Signal, returns_value: bool):
	var wrapper = func(...args):
		var id: int = args[start_id_location]
		args.remove_at(start_id_location)
		var result = await c.callv(args)
		await get_tree().process_frame
		if not returns_value:
			ender.emit(id)
			return
		ender.emit(id, result)
	starter.connect(wrapper)
	return wrapper

func register_object_ided_handler(c: Callable, starter: Signal, start_id_location: int, ender: Signal, returns_value: bool):
	var wrapper = func(...args):
		var id_obj: Object = args[start_id_location]
		var result = await c.callv(args)
		await get_tree().process_frame
		if not returns_value:
			ender.emit(id_obj.get_instance_id())
			return
		ender.emit(id_obj.get_instance_id(), result)
	starter.connect(wrapper)
	return wrapper
#region timers
enum TimerType {
	FIRST_INPUT_REDO,
	INPUT_REDO
}

var timers: Dictionary[String, Timer] = {}
var default_timer_time := 0.5
var timer_times: Dictionary[TimerType, float] = {
	TimerType.FIRST_INPUT_REDO: 0.3,
	TimerType.INPUT_REDO: 0.1
}

func get_timer(name: String, type: TimerType) -> Timer:
	if timers.has(name): return timers[name]
	var new_timer := Timer.new()
	new_timer.wait_time = timer_times.get(type, default_timer_time)
	new_timer.ignore_time_scale = true
	add_child(new_timer)
	timers[name] = new_timer
	return new_timer
#endregion
#region
var players: Dictionary[String, AudioStreamPlayer] = {}
func get_audio_player(name: String) -> AudioStreamPlayer:
	if players.has(name): 
		var player := players[name]
		return player
	var new_player := AudioStreamPlayer.new()
	new_player.bus = &"fx"
	add_child(new_player)
	players[name] = new_player
	return new_player
func play_audio(name: String, stream: AudioStream, pitch := -1.0, polyphany := 1) -> void:
	if stream == null: return
	var player := get_audio_player(name)
	if player.playing and polyphany <= 1:
		return
	if pitch > 0:
		player.pitch_scale = pitch
	if polyphany > 1:
		player.max_polyphony = polyphany
	player.stream = stream
	player.play()
#endregion
#region button

func do_button_redo(
	redo_callable: Callable,
	button_name: String,
	end_callable: Callable
):
	var first_redo_timer_name := "first_redo_button_%s" % button_name
	var first_redo_timer := get_timer(first_redo_timer_name, TimerType.FIRST_INPUT_REDO)
	first_redo_timer.stop()
	first_redo_timer.start()
	var wait_result := await AsyncUtils.wait_any([
		func(): await first_redo_timer.timeout,
		end_callable
	])
	if wait_result == 1:
		return
	redo_callable.call()
	var redo_timer_name := "redo_button_%s" % button_name
	var redo_timer := get_timer(redo_timer_name, TimerType.INPUT_REDO)
	redo_timer.stop()
	redo_timer.start()
	while true:
		wait_result = await AsyncUtils.wait_any([
			func(): await redo_timer.timeout,
			end_callable
		])
		if wait_result == 1:
			return
		redo_callable.call()
#region direction
enum DirectionButtons {
	UP,
	DOWN,
	LEFT,
	RIGHT
}

signal player_direction_button_pressed(button: DirectionButtons)

func player_direction_button_pressed_emit(button: DirectionButtons):
	player_direction_button_pressed.emit(button)
	start_direction_button_redo(button)

func start_direction_button_redo(button: DirectionButtons):
	do_button_redo(
		player_direction_button_redo_emit.bind(button),
		button_action_map[button],
		func(): await Signals.wait_for_id(player_direction_button_released, button)
	)
signal player_direction_button_redo(button: DirectionButtons)

func player_direction_button_redo_emit(button: DirectionButtons):
	player_direction_button_redo.emit(button)

signal player_direction_button_released(button: DirectionButtons)

func player_direction_button_released_emit(button: DirectionButtons):
	player_direction_button_released.emit(button)

const action_button_map: Dictionary[String, DirectionButtons] = {
	"up": DirectionButtons.UP,
	"down": DirectionButtons.DOWN,
	"left": DirectionButtons.LEFT,
	"right": DirectionButtons.RIGHT
}
var button_action_map: Dictionary[DirectionButtons, String] = (func():
	var map: Dictionary[DirectionButtons, String] = {}
	for key in action_button_map:
		map[action_button_map[key]] = key
	return map
).call()
#endregion
#region static_actions
signal player_interact_pressed
func player_interact_pressed_emit():
	player_interact_pressed.emit()

signal player_interact_redo
func player_interact_redo_emit():
	player_interact_redo.emit()
	start_player_interact_redo()
func start_player_interact_redo():
	do_button_redo(
		player_interact_redo_emit,
		"player_interact",
		func(): await player_interact_released
	)

signal player_interact_released
func player_interact_released_emit():
	player_interact_released.emit()

signal player_back_pressed
func player_back_pressed_emit():
	player_back_pressed.emit()

signal player_back_redo
func player_back_redo_emit():
	player_back_redo.emit()
	start_player_back_redo()
func start_player_back_redo():
	do_button_redo(
		player_back_redo_emit,
		"player_back",
		func(): await player_back_released
	)

signal player_back_released
func player_back_released_emit():
	player_back_released.emit()

signal player_finish_text_input_pressed
func player_finish_text_input_pressed_emit():
	player_finish_text_input_pressed.emit()

signal player_finish_text_input_redo
func player_finish_text_input_redo_emit():
	player_finish_text_input_redo.emit()
	start_player_finish_text_input_redo()
func start_player_finish_text_input_redo():
	do_button_redo(
		player_finish_text_input_redo_emit,
		"player_finish_text_input",
		func(): await player_finish_text_input_released
	)

signal player_finish_text_input_released
func player_finish_text_input_released_emit():
	player_finish_text_input_released.emit()
#endregion
func _input(event: InputEvent) -> void:
	if Engine.is_editor_hint():
		return
	if event.is_action_pressed("interact"):
		player_interact_pressed_emit()
	if event.is_action_released("interact"):
		player_interact_released_emit()
	if event.is_action_pressed("back"):
		player_back_pressed_emit()
	if event.is_action_released("back"):
		player_back_released_emit()
	if event.is_action_pressed("finish_text_input"):
		player_finish_text_input_pressed_emit()
	if event.is_action_released("finish_text_input"):
		player_finish_text_input_released_emit()
	for action in action_button_map.keys():
		if event.is_action_pressed(action):
			player_direction_button_pressed_emit(action_button_map[action])
		if event.is_action_released(action):
			player_direction_button_released_emit(action_button_map[action])
#endregion
#region countdown
signal countdown_change(val: int)
func countdown_change_emit(val: int) -> void:
	countdown_change.emit(val)
#endregion
#region movement
signal movement_block(id: int)
func movement_block_emit(id: int):
	movement_block.emit(id)
signal movement_unblock(id: int)
func movement_unblock_emit(id: int):
	movement_unblock.emit(id)

func make_movement_block_handler() -> BlockHandler:
	return BlockHandler.new(movement_block, movement_unblock)
#endregion

#region pushback
signal pushback()
func pushback_emit():
	pushback.emit()
#endregion

#region checkpoint
signal checkpoint_reached(new_timeout: int)
func checkpoint_reached_emit(new_timeout: int):
	checkpoint_reached.emit(new_timeout)

signal go_to_checkpoint(index: int)
func go_to_checkpoint_emit(index: int):
	go_to_checkpoint.emit(index)
#endregion

#region menu
signal unpause()
func unpause_emit():
	unpause.emit()
signal unpausing_done()
func unpausing_done_emit():
	unpausing_done.emit()
signal restart_root(dont_open_menu: bool, teleport: bool)
func restart_root_emit(dont_open_menu: bool, teleport := true) -> void:
	restart_root.emit(dont_open_menu, teleport)
#endregion

signal save()
func save_emit():
	save.emit()
