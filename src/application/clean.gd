## Handles removal of dependencies installed by the manager.

const Configuration := preload("../../configuration.gd")
const Filesystem := preload("../infrastructure/filesystem.gd")
const Result := preload("../result.gd")


## Deletes the configured destination, including local edits.
## On success the result holds [code]true[/code] if removed or [code]false[/code] if already absent.
static func clean() -> Result:
    var root := ProjectSettings.globalize_path("res://")
    var result := Filesystem.clear_directory(root, Configuration.RESOLVED_DESTINATION)
    if result.is_ok():
        var path := root.path_join(Configuration.RESOLVED_DESTINATION)
        result.message = ("Cleaned " if result.value else "Nothing to clean at ") + path
    return result
