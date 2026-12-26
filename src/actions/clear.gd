const Configuration := preload("../../configuration.gd")


## Remove resolved dependencies without following links into other directories.
static func clear() -> Error:
    var root := ProjectSettings.globalize_path("res://")
    var path := root.path_join(Configuration.RESOLVED_DESTINATION)
    var project := DirAccess.open(root)
    if project == null:
        return _failure(root, DirAccess.get_open_error())
    if project.is_link("addons") or project.is_link(Configuration.RESOLVED_DESTINATION):
        printerr("Error: Refusing to clear a linked directory at ", path)
        return ERR_INVALID_PARAMETER
    if FileAccess.file_exists(path):
        printerr("Error: Expected a directory at ", path)
        return ERR_INVALID_PARAMETER
    if not DirAccess.dir_exists_absolute(path):
        print("Nothing to clear at ", path)
        return OK

    var err := _remove_directory(path)
    if err == OK:
        print("Cleared ", path)
    return err


static func _remove_directory(path: String) -> Error:
    var dir := DirAccess.open(path)
    if dir == null:
        return _failure(path, DirAccess.get_open_error())
    dir.include_hidden = true
    var err := dir.list_dir_begin()
    if err != OK:
        return _failure(path, err)
    var name := dir.get_next()
    while not name.is_empty():
        var child := path.path_join(name)
        if dir.current_is_dir() and not dir.is_link(name):
            err = _remove_directory(child)
            if err != OK:
                return err
        else:
            err = dir.remove(name)
            if err != OK:
                return _failure(child, err)
        name = dir.get_next()
    dir.list_dir_end()
    err = DirAccess.remove_absolute(path)
    return OK if err == OK else _failure(path, err)


static func _failure(path: String, err: Error) -> Error:
    printerr('Error: Cannot clear "%s" (%s).' % [path, error_string(err)])
    return err
