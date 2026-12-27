## Dispatches headless commands and maps their results to process exit codes.

@abstract
extends SceneTree


## Returns action names mapped to callables or nested action dictionaries.
## Nested dictionaries define subcommands; callables receive the remaining command-line arguments.
@abstract
func get_actions() -> Dictionary


## Returns a usage hint appended to argument count errors.
func get_usage(_action: String) -> String:
    return ""


func _initialize() -> void:
    quit(_run(OS.get_cmdline_user_args()))


## Walks the command tree and invokes the selected handler. Returns zero on success.
func _run(args: PackedStringArray) -> int:
    var actions := get_actions()
    for index in range(args.size()):
        var name := args[index]
        if not actions.has(name):
            printerr("Error: ", 'Unknown action "%s". Available actions: %s.' % [name, ", ".join(actions.keys())])
            return 1

        var action: Variant = actions[name]
        if action is Dictionary:
            actions = action
            continue
        if not action is Callable:
            printerr("Error: ", 'Invalid handler for action "%s". Expected a callable or subcommands.' % name)
            return 1

        var params := args.slice(index + 1)
        var maximum: int = action.get_argument_count()
        var minimum := _get_callable_required_arg_count(action)
        if minimum < 0:
            minimum = maximum
        if params.size() < minimum or params.size() > maximum:
            var expected := str(maximum) if minimum == maximum else "%d to %d" % [minimum, maximum]
            var noun := "argument" if maximum == 1 and minimum == 1 else "arguments"
            printerr("Error: ", 'Action "%s" expects %s %s, got %d.%s' % [name, expected, noun, params.size(), get_usage(name)])
            return 1
        var result: Variant = action.callv(params)
        return 1 if result is int and result != OK else 0

    printerr("Error: ", "Missing action. Available actions: %s." % ", ".join(actions.keys()))
    return 1


## Returns the minimum argument count, or -1 when reflection cannot find the handler.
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
