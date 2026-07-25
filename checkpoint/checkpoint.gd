extends Area2D
class_name Checkpoint

signal reached()

@export
var timeout: int = 10
@export
var wall: StaticBody2D
@export
var wall_offset: Vector2 = Vector2(-100, 0)
@export
var audio_player: AudioStreamPlayer
@export
var reach_jingle: AudioStream
@export
var pitch_range: RangeResource

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func go_to(character: Player):
	character.teleport(global_position-wall_offset)
	_on_body_entered(character)

func slide_wall():
	if wall == null: return
	wall.global_position = global_position-wall_offset

func _on_body_entered(body: Node2D):
	if body is not Player: return
	reached.emit()
	play_audio()
	Signals.checkpoint_reached_emit(timeout)
	if timeout < 0: return
	slide_wall()
	

func play_audio():
	if audio_player == null: return
	if reach_jingle == null: return
	if audio_player.playing:
		return
	audio_player.stream = reach_jingle
	if pitch_range != null:
		audio_player.pitch_scale = pitch_range.get_random_in_range()
	audio_player.play()
