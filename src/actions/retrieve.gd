const Configuration := preload("../../configuration.gd")
const Dependency := preload("../model/dependency.gd")


## Shallow-clones [param url] into the configured destination under [param id].
## Blocks until Git exits. Returns [constant OK] on success or an error code
## on failure, including [constant ERR_ALREADY_EXISTS] if the target exists.
static func retrieve(id: StringName, url: StringName) -> Error:
    var folder := String(id)
    if not Dependency.is_valid_id(folder):
        printerr("Error: ", 'Invalid dependency ID "%s". Use a valid folder name that does not start with a dot.' % id)
        return ERR_INVALID_PARAMETER
    if String(url).strip_edges().is_empty():
        printerr("Error: ", 'Provide a Git repository URL for "%s".' % id)
        return ERR_INVALID_PARAMETER

    var root := ProjectSettings.globalize_path("res://".path_join(Configuration.RESOLVED_DESTINATION))
    var err := DirAccess.make_dir_recursive_absolute(root)
    if err != OK:
        printerr("Error: ", 'Cannot create "%s" for "%s" (%s).' % [root, id, error_string(err)])
        return err

    var target := root.path_join(folder)
    if DirAccess.dir_exists_absolute(target) or FileAccess.file_exists(target):
        printerr("Error: ", 'Cannot retrieve "%s" because "%s" already exists. Choose another ID or move the existing path.' % [id, target])
        return ERR_ALREADY_EXISTS

    var output := []
    var args := PackedStringArray(["clone", "--depth", "1", "--", String(url), target])
    var status := OS.execute("git", args, output, true)
    if status == -1:
        printerr("Error: ", 'Cannot start Git to retrieve "%s". Check that Git is installed and on PATH.' % id)
        return FAILED
    if status != 0:
        var details := "\n".join(output).strip_edges()
        printerr("Error: ", 'Git failed to clone "%s" into "%s" (exit %d). %s' % [id, target, status, details])
        return FAILED
    return OK
