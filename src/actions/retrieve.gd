const Configuration := preload("../../configuration.gd")


## Shallow-clones [param url] into the configured destination under [param id].
## Blocks until Git exits. Returns [constant OK] on success or an error code
## on failure, including [constant ERR_ALREADY_EXISTS] if the target exists.
static func retrieve(id: StringName, url: StringName) -> Error:
    var folder := String(id)
    if not folder.is_valid_filename() or folder.begins_with(".") or url == &"":
        return ERR_INVALID_PARAMETER

    var root := ProjectSettings.globalize_path("res://".path_join(Configuration.RESOLVED_DESTINATION))
    var err := DirAccess.make_dir_recursive_absolute(root)
    if err != OK:
        return err

    var target := root.path_join(folder)
    if DirAccess.dir_exists_absolute(target) or FileAccess.file_exists(target):
        return ERR_ALREADY_EXISTS

    var output := []
    var args := PackedStringArray(["clone", "--depth", "1", "--", String(url), target])
    if OS.execute("git", args, output, true) != 0:
        push_error("Could not clone %s. %s" % [id, "\n".join(output)])
        return FAILED
    return OK
