@abstract
class_name CharacterController extends Resource

@abstract
func register(character: ControlledCharacter) -> void

@abstract
func unregister(character: ControlledCharacter) -> void

func _process(character: ControlledCharacter, delta: float) -> void:
	pass

func _physics_process(character: ControlledCharacter, delta: float) -> void:
	pass
