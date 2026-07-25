extends "res://menus/tab.gd"

@export
var no_checkpoint_text := "No Checkpoints"
@export
var no_checkpoint_label: Label
@export
var checkpoint_button_placeholder_node: Node:
	set(val):
		if val is not InstancePlaceholder:
			return
		checkpoint_button_placeholder_node = val
@export
var main_container: Control

var checkpoint_button_placeholder: InstancePlaceholder:
	get(): return checkpoint_button_placeholder_node

func _enter_tree() -> void:
	if Core.reached < 0:
		no_checkpoint_label.text = no_checkpoint_text
		return
	no_checkpoint_label.text = ""
	for i in range(Core.reached+1):
		var button: CheckpointButton = CheckpointButton.new()
		button.text = "Checkpoint " + str(i+1)
		button.checkpoint_index = i
		main_container.add_child(button)
		main_container.move_child(button, -2)
		

func _ready() -> void:
	super()
	
