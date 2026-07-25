class_name PauseMenu extends Panel

enum State {
	Paused,
	Unpaused,
	Unpausing
}
var state: State = State.Unpaused

@export
var pause_menu: Node

var pause_menu_placeholder: InstancePlaceholder:
	get():
		if pause_menu is not InstancePlaceholder: return null
		return pause_menu

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	modulate.a = 0
	process_mode = Node.PROCESS_MODE_WHEN_PAUSED
	Signals.player_back_pressed.connect(_on_back_pressed)
	Signals.unpause.connect(_on_back_pressed.bind(false))


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _on_back_pressed(was_back_pressed := true):
	var tween := get_tree().create_tween()
	tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	if state == State.Paused:
		tween.tween_property(self, "modulate", Color(modulate, 0), 0.3)
		state = State.Unpausing
		await tween.finished
		state = State.Unpaused
		get_tree().paused = false
		Signals.unpausing_done_emit()
		return
	if state != State.Unpaused or get_tree().paused or not was_back_pressed:
		return
	get_tree().paused = true
	if pause_menu_placeholder != null:
		pause_menu_placeholder.create_instance()
	tween.tween_property(self, "modulate", Color(modulate, 1), 0.3)
	tween.play()
	state = State.Paused
	await Signals.player_back_pressed
	tween.stop()
	
