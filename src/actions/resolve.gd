const Configuration := preload("../../configuration.gd")
const Dependency := preload("../model/dependency.gd")
const Inspect := preload("./inspect.gd")
const List := preload("./list.gd")
const Retrieve := preload("./retrieve.gd")


class DependencyFillStatus:
    var _filled: Dictionary[StringName, bool] = {}
    var _dependencies: Dictionary[StringName, Dependency] = {}

    func add_required(dependency: Dependency) -> void:
        _dependencies[dependency.id] = dependency
        if not _filled.has(dependency.id):
            _filled[dependency.id] = false

    func add_required_array(dependencies: Array[Dependency]) -> void:
        for dependency in dependencies:
            add_required(dependency)

    func add_filled(id: StringName) -> void:
        _filled[id] = true

    func add_filled_array(ids: Array[String]) -> void:
        for id in ids:
            add_filled(id)

    ## Returns the first pending dependency without removing it.
    func get_next_unfilled() -> Dependency:
        for id in _dependencies:
            if not _filled[id]:
                return _dependencies[id]
        return null

    func is_empty() -> bool:
        return get_next_unfilled() == null


static func resolve() -> Error:
    var fill_status := DependencyFillStatus.new()

    fill_status.add_filled_array(List.list_found())
    var required: Variant = List.list_dependencies()
    if required == null:
        return ERR_INVALID_DATA
    fill_status.add_required_array(required)

    for i in range(Configuration.MAX_RESOLVE_ITERATIONS):
        var dependency := fill_status.get_next_unfilled()
        if dependency == null:
            return OK

        var err := Retrieve.retrieve(dependency.id, dependency.url)
        if err != OK:
            return err

        fill_status.add_filled(dependency.id)
        var folder := Configuration.RESOLVED_DESTINATION.path_join(dependency.id)
        var manifest_path := folder.path_join(Configuration.MANIFEST_FILE_NAME)
        if FileAccess.file_exists(manifest_path):
            var dependencies: Variant = Inspect.inspect(manifest_path)
            if dependencies == null:
                return ERR_INVALID_DATA
            fill_status.add_required_array(dependencies)

    if not fill_status.is_empty():
        printerr("Error: ", 'Reached the limit of %d downloads. Next unresolved dependency is "%s". Run resolve again to continue.' % [Configuration.MAX_RESOLVE_ITERATIONS, fill_status.get_next_unfilled().id])
        return ERR_BUSY
    return OK


static func _dependency_array_to_dictionary(array: Array[Dependency]) -> Dictionary[StringName, Dependency]:
    var map: Dictionary[StringName, Dependency] = {}
    for dep in array:

        if map.has(dep.id):
            assert(map[dep.id].url == dep.url)

        map[dep.id] = dep
    return map


static func _get_not_yet_resolved(resolution_status: Dictionary[StringName, bool]) -> Array[StringName]:
    var generic := _get_not_yet_resolved_generic(resolution_status)
    var result : Array[StringName] = []
    result.assign(generic)
    return result


static func _get_not_yet_resolved_generic(resolution_status: Dictionary) -> Array[Variant]:
    var result := []
    for key in resolution_status:
        if not resolution_status[key]:
            result.append(key)
    return result


static func _get_unresolved(dependencies: Array[Dependency], found: Array[String]) -> Array[Dependency]:
    var dependencies_map := _dependency_array_to_dictionary(dependencies)
    var filled_map :Dictionary[StringName, bool] = {}

    for id in dependencies_map.keys():
        filled_map[id] = false

    for id in found:
        if filled_map.has(id):
            filled_map[id] = true

    var unresolved :Array[Dependency] = []
    for id in filled_map.keys():
        if filled_map[id]:
            continue

        var dep := dependencies_map[id]
        unresolved.append(dep)

    return unresolved
