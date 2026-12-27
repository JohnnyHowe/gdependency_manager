## Tracks required and installed IDs during one resolution pass.

const Dependency := preload("./dependency.gd")

var _required: Dictionary[StringName, Dependency] = {}
var _installed: Dictionary[StringName, bool] = {}


## Registers a requirement. A later declaration for the same ID replaces the earlier one.
func require(dependency: Dependency) -> void:
    _required[dependency.id] = dependency


## Registers each declaration in order using [method require].
func require_all(dependencies: Array[Dependency]) -> void:
    for dependency in dependencies:
        require(dependency)


## Marks an ID as available even if its requirement has yet to be discovered.
func mark_installed(id: StringName) -> void:
    _installed[id] = true


## Returns the first missing dependency without removing it, or [code]null[/code] if complete.
func next_pending() -> Dependency:
    for id in _required:
        if not _installed.has(id):
            return _required[id]
    return null


## Returns whether every required ID is installed.
func is_complete() -> bool:
    return next_pending() == null
