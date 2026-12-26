const Dependency := preload("../model/dependency.gd")
const Inspect := preload("./inspect.gd")
const Configuration := preload("../../configuration.gd")


static func list_dependencies() -> Array[Dependency]:
    var result :Array[Dependency] = []
    for path in list_manifests():
        var dependencies := Inspect.inspect(path)
        if not dependencies is Array:
            continue
        result.append_array(dependencies)
    return result


static func list_manifests() -> Array[String]:
    var paths: Array[String] = []

    if FileAccess.file_exists(Configuration.MANIFEST_FILE_NAME):
        paths.append(Configuration.MANIFEST_FILE_NAME)

    for dir in Configuration.ADDON_FOLDERS:

        if not DirAccess.dir_exists_absolute(Configuration.RESOLVED_DESTINATION):
            continue

        for addon in DirAccess.get_directories_at(dir):
            var addon_manifest := dir.path_join(addon).path_join(Configuration.MANIFEST_FILE_NAME)

            if FileAccess.file_exists(addon_manifest):
                paths.append(addon_manifest)

    return paths


static func list_found() -> Array[String]:
    var paths: Array[String] = []
    for dir in Configuration.ADDON_FOLDERS:
        if not DirAccess.dir_exists_absolute(dir):
            continue
        paths.append_array(DirAccess.get_directories_at(dir))
    return paths
