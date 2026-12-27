## Reads manifest files and passes decoded JSON to the domain validator.

const Result := preload("../result.gd")
const Manifest := preload("../domain/manifest.gd")


## Returns a validated manifest or a diagnostic identifying the failing file.
static func read(path: StringName) -> Result:
    var file := FileAccess.open(path, FileAccess.READ)
    if file == null:
        return Result.new(null, ERR_INVALID_DATA, 'Cannot open manifest "%s" (%s).' % [path, error_string(FileAccess.get_open_error())])

    var json := JSON.new()
    if json.parse(file.get_as_text()) != OK:
        return Result.new(null, ERR_INVALID_DATA, '%s, line %d: Invalid JSON. %s' % [path, json.get_error_line() + 1, json.get_error_message()])
    return Manifest.from_dictionary(json.data, path)


## Treats a missing file as an empty manifest. Existing files must pass [method read].
static func read_optional(path: String) -> Result:
    if not FileAccess.file_exists(path):
        return Result.new(Manifest.new())
    return read(path)
