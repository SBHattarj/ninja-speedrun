@tool
class_name BumpController extends CharacterController

@export
var bump_sound: AudioStream
@export
var pitch_max := 1.4
@export
var pitch_min := 0.6

func register(character: ControlledCharacter) -> void:
	character.physics_process_controllers.add(self)

func unregister(_character: ControlledCharacter) -> void:
	pass

func _physics_process(character: ControlledCharacter, _delta: float) -> void:
	if bump_sound == null: return
	if is_zero_approx(character.velocity.x): return
	for i in range(character.get_slide_collision_count()):
		var collison := character.get_slide_collision(i)
		var normal := collison.get_normal()
		if normal.x/character.velocity.x < 0:
			Signals.play_audio("bump", bump_sound, randf_range(pitch_min, pitch_max))
			return
