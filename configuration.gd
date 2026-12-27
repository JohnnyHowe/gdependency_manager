## Project-relative paths and download limits shared by the dependency manager.

## Filename checked in the project root and each addon directory.
const MANIFEST_FILE_NAME: StringName = &"manifest.json"

## Directory used for downloads. The clean command removes this entire tree.
const RESOLVED_DESTINATION: StringName = &"addons/resolved"

## Directories scanned in order for installed addons and their manifests.
const ADDON_FOLDERS: Array[StringName] = [
    RESOLVED_DESTINATION,
    &"addons",
]

## Maximum number of repositories downloaded by one resolve invocation.
const MAX_RESOLVE_ITERATIONS: int = 32
