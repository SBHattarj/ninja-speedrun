class_name ControlledCharacter extends CharacterBody2D

@export
var controllers: CharacterControllerSet = CharacterControllerSet.new()

@export
var max_speed: float = 10000
@export
var min_speed = 10

var process_controllers: CharacterControllerSet = CharacterControllerSet.new()

var physics_process_controllers: CharacterControllerSet = CharacterControllerSet.new()

func _ready() -> void:
	for controller in controllers:
		controller.register(self)

func register_controller(controller: CharacterController) -> void:
	controller.register(self)
	controllers.add(controller)
	

func unregister_controller(controller: CharacterController) -> void:
	controller.unregister(self)
	controllers.delete(controller)
	process_controllers.delete(controller)
	physics_process_controllers.delete(controller)

func _process(delta: float) -> void:
	for controller in process_controllers:
		controller._process(self, delta)

func _physics_process(delta: float) -> void:
	for controller in physics_process_controllers:
		controller._physics_process(self, delta)
	velocity = velocity.limit_length(max_speed)
	if abs(velocity.x) < min_speed:
		velocity.x = 0
	move_and_slide()
	
func _exit_tree() -> void:
	for controller in controllers:
		unregister_controller(controller)
