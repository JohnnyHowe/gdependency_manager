@abstract
extends SceneTree


## Returns action names mapped to callables or nested action dictionaries.
## Nested dictionaries define subcommands; callables receive the remaining command-line arguments.
@abstract
func get_actions() -> Dictionary


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()

	var action_candidates := get_actions()
	for arg_index in range(args.size()):
		var arg = args[arg_index]

		if not action_candidates.has(arg):
			push_error("Unknown action \"%s\"" % [arg])
			break

		var action = action_candidates[arg]

		if action is Dictionary:
			action_candidates = action
			continue

		elif action is Callable:
			_execute_action(action, args.slice(arg_index + 1))
			break

		else:
			push_error("Expected action to be a Callable or Dictionary! Got %s" % [action])
			break


func _execute_action(action: Callable, args: Array) -> void:
	if _assert_args_match_signature(action, args):
		action.callv(args)


## Returns whether the assertion passed
static func _assert_args_match_signature(callable: Callable, args: Array) -> bool:
	var min_arg_count := _get_callable_required_arg_count(callable)
	var max_arg_count := callable.get_argument_count()

	var arg_count: int = args.size()

	if arg_count < min_arg_count or max_arg_count < arg_count:
		push_error("%s expected %s to %s args but got %s!" % [callable, min_arg_count, max_arg_count, arg_count])
		return false

	return true


static func _get_callable_required_arg_count(callable: Callable) -> int:
	return _get_required_arg_count(
		callable.get_object(),
		callable.get_method()
	)

static func _get_required_arg_count(object: Object, method_name: StringName) -> int:
	var methods: Array[Dictionary] = object.get_script_method_list() if object is Script else object.get_method_list()
	for method: Dictionary in methods:
		if method["name"] == method_name:
			return method["args"].size() - method["default_args"].size()

	return -1 # Method not found
