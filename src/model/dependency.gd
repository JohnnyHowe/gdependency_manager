var id: StringName
var url: Variant


func _to_string() -> String:
    return "Dependency<id=%s>" % id


static func is_valid_id(folder: String) -> bool:
    return folder.is_valid_filename() and not folder.begins_with(".")
