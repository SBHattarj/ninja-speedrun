class_name SliderSelectableButton extends SelectableButton


@export
var slider: Slider

@export
var step: float = 1

@export
var base_text: String:
	set(val):
		base_text = val
		sync_text()

func sync_text():
	if slider == null: return
	text = base_text + ": " + str(slider.value)

func _ready() -> void:
	super()
	sync_text()
	Signals.player_direction_button_pressed.connect(_direction_button)
	Signals.player_direction_button_redo.connect(_direction_button)
	slider.value_changed.connect(func(_value: int): sync_text())

func _direction_button(direction: Signals.DirectionButtons) -> void:
	if not has_focus(): return
	match direction:
		Signals.DirectionButtons.RIGHT:
			play_press_button()
			slider.value += step
		Signals.DirectionButtons.LEFT:
			play_press_button()
			slider.value -= step
