class_name StateMachine
extends Node
## Generic Finite State Machine for Player controllers, Zombie AI, and UI flows.

signal state_changed(previous_state: State, new_state: State)

## Optional initial state node. If left empty, the first child State is used.
@export var initial_state: State = null

## The entity controlled by this state machine (defaults to parent node).
@export var actor: Node = null

var current_state: State = null
var _states: Dictionary = {}


func _ready() -> void:
	if actor == null:
		actor = get_parent()

	for child: Node in get_children():
		if child is State:
			var state_node: State = child as State
			var key: StringName = StringName(state_node.name.to_lower())
			_states[key] = state_node
			state_node.state_machine = self
			state_node.actor = actor

	if initial_state == null and not _states.is_empty():
		initial_state = _states.values()[0] as State

	if initial_state != null:
		current_state = initial_state
		current_state.enter({})


func _process(delta: float) -> void:
	if current_state != null:
		current_state.update(delta)


func _physics_process(delta: float) -> void:
	if current_state != null:
		current_state.physics_update(delta)


func _unhandled_input(event: InputEvent) -> void:
	if current_state != null:
		current_state.handle_input(event)


## Transitions to a child state by case-insensitive node name.
func transition_to(target_state_name: StringName, context: Dictionary = {}) -> void:
	var key: StringName = StringName(String(target_state_name).to_lower())
	if not _states.has(key):
		push_warning("StateMachine '%s': unknown target state '%s'." % [name, target_state_name])
		return

	var next_state: State = _states[key] as State
	if next_state == current_state:
		return

	var prev_state: State = current_state
	if prev_state != null:
		prev_state.exit()

	current_state = next_state
	current_state.enter(context)
	state_changed.emit(prev_state, current_state)
