extends Panel
class_name DramaticShowAnimation

@export
var player: AnimationPlayer
@export
var label: Label

@export_multiline()
var text: String:
	set(val):
		if text == val: return
		text = val
		if label == null: return
		label.text = text

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if label != null:
		label.text = text
	if player == null: return
	player.play("show")
	player.animation_finished.connect(func(_name): queue_free(), CONNECT_ONE_SHOT)
	
