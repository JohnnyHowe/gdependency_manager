## Installs a single dependency without processing its manifest.

const Configuration := preload("../../configuration.gd")
const Dependency := preload("../domain/dependency.gd")
const Filesystem := preload("../infrastructure/filesystem.gd")
const Git := preload("../infrastructure/git.gd")
const Result := preload("../result.gd")


## Validates the ID and URL, then clones into the configured destination.
## Returns [constant ERR_ALREADY_EXISTS] if the target is occupied.
static func install(dependency: Dependency) -> Result:
    var id := dependency.id
    if not Dependency.is_valid_id(id):
        return Result.new(null, ERR_INVALID_PARAMETER,
            'Invalid dependency ID "%s". Use a valid folder name that does not start with a dot.' % id)
    if dependency.url.strip_edges().is_empty():
        return Result.new(null, ERR_INVALID_PARAMETER, 'Provide a Git repository URL for "%s".' % id)

    var root := ProjectSettings.globalize_path("res://".path_join(Configuration.RESOLVED_DESTINATION))
    var target := Filesystem.prepare_target(root, id)
    if not target.is_ok():
        return target
    return Git.clone(dependency.url, target.value)
