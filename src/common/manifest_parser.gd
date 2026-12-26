const Dependency := preload("../model/dependency.gd")


## Returns all dependencies, or null if the manifest cannot be read or validated.
static func parse_file(path: StringName) -> Variant:
    var file := FileAccess.open(path, FileAccess.READ)
    if file == null:
        printerr("Error: ", 'Cannot open manifest "%s" (%s).' % [path, error_string(FileAccess.get_open_error())])
        return null

    var json := JSON.new()
    if json.parse(file.get_as_text()) != OK:
        printerr("Error: ", '%s, line %d: Invalid JSON. %s' % [path, json.get_error_line() + 1, json.get_error_message()])
        return null
    if not json.data is Dictionary:
        printerr("Error: ", '%s: Expected a JSON object at the root, got %s.' % [path, type_string(typeof(json.data))])
        return null
    if not json.data.has("dependencies"):
        printerr("Error: ", '%s: Missing required "dependencies" object. Use {} for no dependencies.' % path)
        return null

    var dependencies: Variant = json.data.dependencies
    if not dependencies is Dictionary:
        printerr("Error: ", '%s: Expected "dependencies" to be an object keyed by dependency ID, got %s.' % [path, type_string(typeof(dependencies))])
        return null

    var result: Array[Dependency] = []
    for id in dependencies:
        var entry: Variant = dependencies[id]
        var context := '%s: Dependency "%s"' % [path, id]
        if not Dependency.is_valid_id(id):
            printerr("Error: ", '%s has an invalid ID. Use a valid folder name that does not start with a dot.' % context)
            return null
        if not entry is Dictionary:
            printerr("Error: ", '%s must be an object with a "url" field, got %s.' % [context, type_string(typeof(entry))])
            return null
        var url: Variant = entry.get("url")
        if not url is String or url.strip_edges().is_empty():
            printerr("Error: ", '%s requires a non-empty string in "url" for the Git repository.' % context)
            return null
        var dependency := Dependency.new()
        dependency.id = id
        dependency.url = url
        result.append(dependency)
    return result
