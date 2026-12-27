## Binds dependency manager commands to handlers and formats terminal output.

extends "./cli_handler.gd"

const AddonScanner := preload("../infrastructure/addon_scanner.gd")
const ManifestReader := preload("../infrastructure/manifest_reader.gd")
const Dependency := preload("../domain/dependency.gd")
const Clean := preload("../application/clean.gd")
const List := preload("../application/list.gd")
const Resolve := preload("../application/resolve.gd")
const Install := preload("../application/install.gd")
const Result := preload("../result.gd")


## Returns the public command names and their handlers.
func get_actions() -> Dictionary:
    return {
        "clean": func(): return _report(Clean.clean()),
        "inspect": _inspect,
        "list": {
            "dependencies": _list_dependencies,
            "installed": func(): print("\n".join(AddonScanner.find_installed())),
            "manifests": func(): print("\n".join(AddonScanner.find_manifests())),
        },
        "resolve": func(): return _report(Resolve.resolve()),
        "install": _install,
    }


## Prints diagnostics to stderr and confirmations to stdout, then forwards the error code.
static func _report(result: Result) -> Error:
    if not result.is_ok():
        printerr("Error: ", result.message)
    elif not result.message.is_empty():
        print(result.message)
    return result.error


static func _install(id: StringName, url: String) -> Error:
    var dependency := Dependency.new()
    dependency.id = id
    dependency.url = url
    return _report(Install.install(dependency))


static func _list_dependencies() -> Error:
    var result := List.list_dependencies()
    if result.is_ok():
        print("\n".join(result.value))
    return _report(result)


static func _inspect(path: String) -> Error:
    var result := ManifestReader.read(path)
    if not result.is_ok():
        return _report(result)
    if result.value.dependencies.is_empty():
        print("No dependencies found.")
    for dependency in result.value.dependencies:
        print(dependency)
    return OK


## Returns the argument syntax for commands that take parameters.
func get_usage(action: String) -> String:
    match action:
        "inspect":
            return " Usage: inspect <manifest-path>"
        "install":
            return " Usage: install <id> <git-url>"
    return ""
