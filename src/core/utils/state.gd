class_name State
extends Node
## Base class for states managed by a StateMachine.

## Reference to the parent StateMachine (injected automatically).
var state_machine: StateMachine = null

## Reference to the owning entity node (injected automatically).
var actor: Node = null


## Called once when transitioning into this state.
func enter(_context: Dictionary = {}) -> void:
	pass


## Called once when transitioning out of this state.
func exit() -> void:
	pass


## Called on every _process frame while active.
func update(_delta: float) -> void:
	pass


## Called on every _physics_process tick while active.
func physics_update(_delta: float) -> void:
	pass


## Called on unhandled input while active.
func handle_input(_event: InputEvent) -> void:
	pass
