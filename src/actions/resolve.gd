const Dependency := preload("../model/dependency.gd")
const List := preload("./list.gd")
const Retrieve := preload("./retrieve.gd")


static func resolve() -> void:
    var all := List.list_dependencies()
    var resolved := List.list_found()

    var unresolved := _get_unresolved(all, resolved)

    for dep in unresolved:
        if not dep.url is String or dep.url.strip_edges().is_empty():
            push_error("Missing or invalid URL for %s" % dep.id)
            continue

        var err := Retrieve.retrieve(dep.id, dep.url)
        if err != OK:
            push_error("Failed to retrieve %s. %s" % [dep.id, error_string(err)])


static func _dependency_array_to_dictionary(array: Array[Dependency]) -> Dictionary[StringName, Dependency]:
    var map: Dictionary[StringName, Dependency] = {}
    for dep in array:

        if map.has(dep.id):
            assert(map[dep.id].url == dep.url)

        map[dep.id] = dep
    return map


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
