## CLI entry point to system.
extends "./src/common/cli_handler.gd"

const Clear = preload("./src/actions/clear.gd")
const Inspect = preload("./src/actions/inspect.gd")
const List = preload("./src/actions/list.gd")
const Resolve = preload("./src/actions/resolve.gd")
const Retrieve = preload("./src/actions/retrieve.gd")


func get_actions() -> Dictionary:
    return {
        "clear": Clear.clear,
        "inspect": _inspect,
        "list_dependencies": _list_dependencies,
        "list_manifests": func(): print("\n".join(List.list_manifests())),
        "list_found": func(): print("\n".join(List.list_found())),
        "resolve": Resolve.resolve,
        "retrieve": Retrieve.retrieve,
    }


static func _list_dependencies() -> Error:
    var dependencies: Variant = List.list_dependencies()
    if dependencies == null:
        return ERR_INVALID_DATA
    print("\n".join(dependencies))
    return OK


static func _inspect(path: StringName) -> Error:
    var result := Inspect.inspect(path)

    if result == null:
        return ERR_INVALID_DATA
    if result.is_empty():
        print("No dependencies found.")
        return OK

    for dependency in result:
        print(dependency)
    return OK


func get_usage(action: String) -> String:
    match action:
        "inspect":
            return " Usage: inspect <manifest-path>"
        "retrieve":
            return " Usage: retrieve <id> <git-url>"
    return ""
