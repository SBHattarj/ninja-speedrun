@tool
extends CharacterController
class_name PushbackController

@export
var push_speed := 40000.0
@export
var push_sound: AudioStream
@export
var push_sound_pitch_range: RangeResource
@export
var stun_time := 0.2

var characters: ControlledCharacterSet = ControlledCharacterSet.new()

func _init() -> void:
	Signals.pushback.connect(_on_start_push)

func register(character: ControlledCharacter) -> void:
	characters.add(character)

func unregister(character: ControlledCharacter) -> void:
	characters.delete(character)

func _on_start_push():
	var id := Signals.global_id_generator.get_id()
	Signals.movement_block_emit(id)
	var runners: Array[Callable] = []
	for character in characters:
		if character is Player:
			character.velocity = Vector2.ZERO
			if not await player_zoom_animation(character):
				continue
		character.velocity = Vector2.from_angle(-3*PI/4)*push_speed
		runners.append(wait_until_on_floor.bind(character))
	await AsyncUtils.run_together(runners)
	var timer = Signals.get_timer("CharacterPushBackController", -1)
	timer.start()
	timer.wait_time = stun_time
	await timer.timeout
	Signals.movement_unblock_emit(id)
	Signals.global_id_generator.return_id(id)

func wait_until_on_floor(character: ControlledCharacter) -> void:
	await character.get_tree().process_frame
	while not character.is_on_floor():
		await character.get_tree().process_frame

func player_zoom_animation(player: Player) -> bool:
	if player.camera == null: return true
	var tween := player.get_tree().create_tween()
	tween.tween_property(player.camera, "zoom", Vector2(4, 4), 0.5)
	tween.play()
	await tween.finished
	var result := await AsyncUtils.wait_any([
		player.play_timeout,
		func(): await player.teleported
	])
	if result == 1:
		return false
	Signals.play_audio("push back", push_sound, push_sound_pitch_range.get_random_in_range())
	return true
