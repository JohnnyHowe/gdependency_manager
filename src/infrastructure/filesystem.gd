## Prepares clone targets and removes resolved addon directories.

const Result := preload("../result.gd")


## Removes [param relative] under the project [param root], including hidden files.
## Refuses links at the addons directory or destination and unlinks nested links in place.
static func clear_directory(root: String, relative: String) -> Result:
    var path := root.path_join(relative)
    var project := DirAccess.open(root)
    if project == null:
        return _failure(root, DirAccess.get_open_error())
    if project.is_link("addons") or project.is_link(relative):
        return Result.new(null, ERR_INVALID_PARAMETER, "Refusing to clear a linked directory at " + path)
    if FileAccess.file_exists(path):
        return Result.new(null, ERR_INVALID_PARAMETER, "Expected a directory at " + path)
    if not DirAccess.dir_exists_absolute(path):
        return Result.new(false)

    return _remove_directory(path)


## Deletes children before their parent and stops on the first filesystem error.
static func _remove_directory(path: String) -> Result:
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
            var result := _remove_directory(child)
            if not result.is_ok():
                return result
        else:
            err = dir.remove(name)
            if err != OK:
                return _failure(child, err)
        name = dir.get_next()
    dir.list_dir_end()
    err = DirAccess.remove_absolute(path)
    return Result.new(true) if err == OK else _failure(path, err)


static func _failure(path: String, err: Error) -> Result:
    return Result.new(null, err, 'Cannot clear "%s" (%s).' % [path, error_string(err)])


## Creates [param root] if needed and returns the unoccupied path for [param id].
## The clone operation creates the target directory.
static func prepare_target(root: String, id: String) -> Result:
    var err := DirAccess.make_dir_recursive_absolute(root)
    if err != OK:
        return Result.new(null, err, 'Cannot create "%s" for "%s" (%s).' % [root, id, error_string(err)])

    var target := root.path_join(id)
    if DirAccess.dir_exists_absolute(target) or FileAccess.file_exists(target):
        return Result.new(null, ERR_ALREADY_EXISTS,
            'Cannot install "%s" because "%s" already exists. Choose another ID or move the existing path.' % [id, target])
    return Result.new(target)
