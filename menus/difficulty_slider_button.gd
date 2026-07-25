class_name DifficultySliderButton extends SliderSelectableButton

func get_difficulty() -> String:
	var difficulty = Core.Difficulty.find_key(roundi(slider.value))
	if difficulty == null: return "Unknown"
	return difficulty.to_lower().capitalize()
func sync_text():
	if slider == null: return
	var difficult 
	text = base_text + " " + get_difficulty()
