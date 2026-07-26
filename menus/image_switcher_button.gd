@tool
class_name ImageSwitcherButton extends SelectableButton


@export
var prefix: String = "":
	set(val):
		prefix = val
		sync()

@export
var images: Array[Texture]:
	set(val):
		images = val
		sync()
@export
var target: TextureRect:
	set(val):
		target = val
		sync()

@export
var current_image: int:
	set(val):
		current_image = val
		if current_image < 0:
			current_image += len(images)
		current_image %= len(images)
		sync()

func sync():
	text = prefix+str(current_image+1)
	if target == null: return
	target.texture = images[current_image]


func _ready() -> void:
	sync()
	if Engine.is_editor_hint():
		return
	super()
	Signals.player_direction_button_pressed.connect(_on_direction)
	Signals.player_direction_button_redo.connect(_on_direction)

func _on_direction(direction: Signals.DirectionButtons):
	if direction == Signals.DirectionButtons.LEFT:
		play_press_button()
		current_image -= 1
		return
	if direction == Signals.DirectionButtons.RIGHT:
		play_press_button()
		current_image += 1
		return

func _on_select() -> void:
	current_image += 1
