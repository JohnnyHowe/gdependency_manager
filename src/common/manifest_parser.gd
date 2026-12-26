const Dependency := preload("../model/dependency.gd")


## Checks the file at path.
## If valid, returns the dependencies, otherwise null.
static func parse_file(path: StringName) -> Variant:
    if not FileAccess.file_exists(path):
        return null

    var file_as_string := FileAccess.get_file_as_string(path)
    var manifest_contents := JSON.parse_string(file_as_string)

    ## TODO error checking
    ## Errors should push_error and then return null
    assert(manifest_contents is Dictionary)

    return _parse_dictionary(manifest_contents)


static func _parse_dictionary(manifest_contents: Dictionary) -> Variant:
    var dependencies = manifest_contents.get("dependencies", null)
    assert(dependencies is Dictionary)

    var result :Array[Dependency] = []

    for id in dependencies.keys():
        var dep := _parse_dependency_entry(id, dependencies[id])
        if dep:
            result.append(dep)

    return result


static func _parse_dependency_entry(id: Variant, value: Variant) -> Dependency:
    assert(id is String or id is StringName)
    assert(value is Dictionary)
    return _parse_dependency(id, value)


static func _parse_dependency(id: StringName, dependency_dictionary: Dictionary) -> Dependency:
    var dependency := Dependency.new()
    dependency.id = id
    dependency.url = dependency_dictionary.get("url")
    return dependency
