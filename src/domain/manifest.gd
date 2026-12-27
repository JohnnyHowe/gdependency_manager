## Validated dependency declarations from one manifest.

const Result := preload("../result.gd")
const Dependency := preload("./dependency.gd")

## Dependencies in declaration order. An empty manifest declares none.
var dependencies: Array[Dependency] = []


## Validates decoded JSON and returns a manifest or [constant ERR_INVALID_DATA].
## Uses [param path] only to identify the source in diagnostics.
static func from_dictionary(data: Variant, path: String = "manifest") -> Result:
    if not data is Dictionary:
        return Result.new(null, ERR_INVALID_DATA, '%s: Expected a JSON object at the root, got %s.' % [path, type_string(typeof(data))])
    if not data.has("dependencies"):
        return Result.new(null, ERR_INVALID_DATA, '%s: Missing required "dependencies" object. Use {} for no dependencies.' % path)

    var entries: Variant = data.dependencies
    if not entries is Dictionary:
        return Result.new(null, ERR_INVALID_DATA, '%s: Expected "dependencies" to be an object keyed by dependency ID, got %s.' % [path, type_string(typeof(entries))])

    var manifest := new()
    for id in entries:
        var entry: Variant = entries[id]
        var context := '%s: Dependency "%s"' % [path, id]
        if not Dependency.is_valid_id(id):
            return Result.new(null, ERR_INVALID_DATA, '%s has an invalid ID. Use a valid folder name that does not start with a dot.' % context)
        if not entry is Dictionary:
            return Result.new(null, ERR_INVALID_DATA, '%s must be an object with a "url" field, got %s.' % [context, type_string(typeof(entry))])
        var url: Variant = entry.get("url")
        if not url is String or url.strip_edges().is_empty():
            return Result.new(null, ERR_INVALID_DATA, '%s requires a non-empty string in "url" for the Git repository.' % context)
        var dependency := Dependency.new()
        dependency.id = id
        dependency.url = url
        manifest.dependencies.append(dependency)
    return Result.new(manifest)
