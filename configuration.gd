const MANIFEST_FILE_NAME: StringName = &"manifest.json"

const RESOLVED_DESTINATION: StringName = &"addons/resolved"

const ADDON_FOLDERS: Array[StringName] = [
    RESOLVED_DESTINATION,
    &"addons",
]

const MAX_RESOLVE_ITERATIONS: int = 32
