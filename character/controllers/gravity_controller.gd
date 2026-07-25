@tool
class_name GravityController extends CharacterController

@export
var gravity := 10

@export
var velocity_gravity_mod := 20

func register(character: ControlledCharacter) -> void:
	character.physics_process_controllers.add(self)

func unregister(character: ControlledCharacter) -> void:
	pass

func _physics_process(character: ControlledCharacter, delta: float) -> void:
	if character.is_on_floor(): return
	character.velocity.y += (gravity+character.velocity.length()/velocity_gravity_mod)*delta
