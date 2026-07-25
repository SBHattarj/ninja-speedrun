class_name Root extends Node

class FileHandler:
	var file: FileAccess
	var first_load: bool = false
	var is_flush_scheduled: bool = false
	var file_mutex := Mutex.new()
	var write_queue := Signals.RegisterableAsyncQueue.new()
	var importance := 0
	signal deferer_signal
	
	func _init(file: FileAccess, first_load: bool):
		self.file = file
		self.first_load = first_load
	
	static func load(path: String, first_load_cb: Callable = func(): return) -> FileHandler:
		var first_load := not FileAccess.file_exists(path)
		if first_load:
			first_load_cb.call()
			FileAccess.open(path, FileAccess.WRITE_READ).close()
		var file = FileAccess.open(path, FileAccess.READ_WRITE)
		return FileHandler.new(file, first_load)
	
	func get_buffer(loc: int, size: int) -> PackedByteArray:
		if file == null: return PackedByteArray()
		if not file.is_open(): return PackedByteArray()
		file.seek(loc)
		return file.get_buffer(size)
	func get_length() -> int:
		return file.get_length()
	func get_path() -> String:
		return file.get_path()
	func set_buffer(loc: int, data: PackedByteArray, importance := 0):
		_queued_set_buffer.call(loc, data, importance)
	
	var _queued_set_buffer := write_queue.register(_set_buffer)
	func _set_buffer(loc: int, data: PackedByteArray, importance := 0):
		if file == null: return
		if not file.is_open(): return
		self.importance = max(self.importance, importance)
		while not file_mutex.try_lock():
			deferer_signal.emit.call_deferred()
			await deferer_signal
		if get_length() < (loc+data.size()):
			file.resize(loc+data.size())
		file.seek(loc)
		file.store_buffer(data)
		file_mutex.unlock()
		if is_flush_scheduled: return
		is_flush_scheduled = true
		deferred_flush()
	
	func deferred_flush():
		await Signals.get_tree().process_frame
		flush()
	
	func flush():
		if file == null: return
		if not file.is_open(): return
		file_mutex.lock()
		file.flush()
		is_flush_scheduled = false
		importance = 0
		file_mutex.unlock()
	
	func close():
		file_mutex.lock()
		file.close()
		file_mutex.unlock()

var current_countdown: int = 0

@export
var main_menu_placeholder_node: Node

var main_menu_placeholder: InstancePlaceholder:
	get():
		if main_menu_placeholder_node is not InstancePlaceholder:
			return null
		return main_menu_placeholder_node

@export
var dramatic_show_placeholder: Node
@export
var player: Player

@export
var excelent_time_limit: int = 5
@export
var excelent_time_text: String = "Well Done"
@export
var normal_time_limit: int = 3
@export
var normal_time_text: String = "Good"
@export
var late_time_text: String = "Go Faster"

var save_file_path := "user://save.dat"
var save_file: FileHandler:
	get():
		if save_file != null: return save_file
		save_file = FileHandler.load(save_file_path)
		return save_file
var meta_game_key := "mav-5869"

@export
var checkpoints: Array[Checkpoint]
@export
var menu: PauseMenu
@export
var main_menu: CanvasItem
@export
var initial_player_position: Node2D
@export
var wall: StaticBody2D
@export
var initial_wall_position: Node2D
@export
var count_down: CountDownTimer
@export
var initial_count_down: int = 10


func _ready() -> void:
	load_save()
	if main_menu_placeholder != null:
		main_menu_placeholder.create_instance()
	Signals.save.connect(save)
	Signals.restart_root.connect(restart)
	get_tree().paused = true
	menu.process_mode = Node.PROCESS_MODE_DISABLED
	player.process_mode = Node.PROCESS_MODE_ALWAYS
	
	for data in ArrayUtils.enumerate(checkpoints):
		var checkpoint: Checkpoint = data.item
		var index: int = data.index
		checkpoint.reached.connect(checkpoint_reached.bind(index))
	Signals.countdown_change.connect(
		func (value: int):
			await get_tree().process_frame
			self.current_countdown=value
	)
	Signals.go_to_checkpoint.connect(go_to_checkpoint)
	if not OS.has_feature("web"): return
	JavaScriptBridge.eval("localStorage.setItem('{0}-start', '1')".format([meta_game_key]))
	
func get_text() -> String:
	if current_countdown > excelent_time_limit:
		return excelent_time_text
	if current_countdown > normal_time_limit:
		return normal_time_text
	return late_time_text

func checkpoint_reached(index: int):
	if index <= Core.reached: return
	Core.reached = index
	if dramatic_show_placeholder is not InstancePlaceholder: return
	var placeholder: InstancePlaceholder = dramatic_show_placeholder
	var shower: DramaticShowAnimation = placeholder.create_instance()
	shower.text = get_text()
	if index < (len(checkpoints)-1):
		return
	if not OS.has_feature("web"): return
	JavaScriptBridge.eval("localStorage.setItem('{0}-challenge', '1')".format([meta_game_key]))
	JavaScriptBridge.eval("localStorage.setItem('{0}-complete', '1')".format([meta_game_key]))

func go_to_checkpoint(index: int):
	checkpoints[index].go_to(player)

func restart(dont_open_menu := false, teleport := false):
	print(dont_open_menu)
	if teleport:
		wall.global_position = initial_wall_position.global_position
		player.teleport(initial_player_position.global_position)
		count_down.value = initial_count_down+Core.timer_buffer*2
	if not dont_open_menu:
		await Signals.unpausing_done
		print("not here?")
		get_tree().paused = true
		menu.process_mode = Node.PROCESS_MODE_DISABLED
		player.process_mode = Node.PROCESS_MODE_ALWAYS
		main_menu_placeholder.create_instance()
		main_menu.process_mode = Node.PROCESS_MODE_WHEN_PAUSED
		main_menu.visible = true
		return
	print("??")
	player.process_mode = Node.PROCESS_MODE_INHERIT
	main_menu.process_mode = Node.PROCESS_MODE_DISABLED
	menu.process_mode = Node.PROCESS_MODE_WHEN_PAUSED
	main_menu.visible = false
	get_tree().paused = false
		

func save():
	save_file.set_buffer(0, Core.to_bytes(), true)

func load_save():
	Core.from_bytes(save_file.get_buffer(0, Core.binary_converter.length))
