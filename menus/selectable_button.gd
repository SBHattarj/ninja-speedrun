class_name SelectableButton extends Button

var stream: AudioStream = load("res://music/ui_select.wav")

func _ready() -> void:
	if get_index() == 0:
		grab_focus()
	var parent = get_parent()
	if parent == null: return
	var next_sibling := get_sibling(1)
	var prev_sibling := get_sibling(-1)
	if prev_sibling.get_index() >= get_index():
		grab_focus()
	focus_neighbor_top = get_path_to(prev_sibling)
	focus_neighbor_bottom = get_path_to(next_sibling)
	Signals.player_interact_pressed.connect(_on_select_outer)
	pressed.connect(_on_select_outer)
	focus_entered.connect(func(): Signals.play_audio("button_select", stream, randf_range(0.8, 1.2), 4))

func get_sibling(interval := 1) -> SelectableButton:
	var index := get_index()+interval
	var parent: Node = get_parent()
	if parent == null: return null
	if index < 0:
		index += parent.get_child_count()
	index %= parent.get_child_count()
	var sibling: Node = parent.get_child(index)
	while sibling is not SelectableButton:
		index += interval
		if index < 0:
			index += parent.get_child_count()
		index %= parent.get_child_count()
		sibling = parent.get_child(index)
	return sibling

func _on_select_outer() -> void:
	if not can_process(): return
	if not has_focus(): return
	if not button_pressed: return
	play_press_button()
	_on_select()

func play_press_button():
	Signals.play_audio("button_press", stream, randf_range(0.8, 1.2), 4)

func _on_select() -> void:
	pass
