## A Git repository identified by its local addon folder name.

## Folder name used to match requirements against installed addons.
var id: StringName
## Git clone source from the manifest or command line.
var url: String


func _to_string() -> String:
    return "Dependency<id=%s>" % id


## Returns whether [param folder] is a valid filename without a leading dot.
static func is_valid_id(folder: String) -> bool:
    return folder.is_valid_filename() and not folder.begins_with(".")
