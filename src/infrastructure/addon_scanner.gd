## Discovers manifests and addon directories in the configured search paths.

const Configuration := preload("../../configuration.gd")


## Returns existing manifest paths, starting with the project root and then immediate addons.
static func find_manifests() -> Array[String]:
    var paths: Array[String] = []

    if FileAccess.file_exists(Configuration.MANIFEST_FILE_NAME):
        paths.append(Configuration.MANIFEST_FILE_NAME)

    for dir in Configuration.ADDON_FOLDERS:

        if not DirAccess.dir_exists_absolute(dir):
            continue

        for addon in DirAccess.get_directories_at(dir):
            var addon_manifest := dir.path_join(addon).path_join(Configuration.MANIFEST_FILE_NAME)

            if FileAccess.file_exists(addon_manifest):
                paths.append(addon_manifest)

    return paths


## Returns immediate subdirectory names, including addons without manifests.
static func find_installed() -> Array[String]:
    var paths: Array[String] = []
    for dir in Configuration.ADDON_FOLDERS:
        if not DirAccess.dir_exists_absolute(dir):
            continue
        paths.append_array(DirAccess.get_directories_at(dir))
    return paths
