class_name Tab extends Node

var prev_tab: PackedScene

@export
var keep_loaded: bool = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if keep_loaded: return
	Signals.unpausing_done.connect(queue_free)
