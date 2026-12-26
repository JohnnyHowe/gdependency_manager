## CLI entry point to system.
extends "./src/common/cli_handler.gd"

const Inspect = preload("./src/actions/inspect.gd")
const List = preload("./src/actions/list.gd")
const Resolve = preload("./src/actions/resolve.gd")
const Retrieve = preload("./src/actions/retrieve.gd")


func get_actions() -> Dictionary:
    return {
        "inspect": _inspect,
        "list_dependencies": func(): print("\n".join(List.list_dependencies())),
        "list_manifests": func(): print("\n".join(List.list_manifests())),
        "list_found": func(): print("\n".join(List.list_found())),
        "resolve": Resolve.resolve,
        "retrieve": Retrieve.retrieve,
    }


static func _inspect(path: StringName) -> void:
    var result := Inspect.inspect(path)

    if not result is Array or result.is_empty():
        print("No dependencies found.")
        return

    for dependency in result:
        print(dependency)
