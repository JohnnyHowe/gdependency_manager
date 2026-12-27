## Installs missing dependencies and follows manifests in newly cloned repositories.

const Configuration := preload("../../configuration.gd")
const AddonScanner := preload("../infrastructure/addon_scanner.gd")
const ManifestReader := preload("../infrastructure/manifest_reader.gd")
const ResolutionState := preload("../domain/resolution_state.gd")
const Result := preload("../result.gd")
const List := preload("./list.gd")
const Install := preload("./install.gd")


## Skips installed IDs and downloads pending dependencies one at a time.
## Returns [constant ERR_BUSY] if the download limit leaves work pending.
## Completed downloads remain on disk so a later invocation can continue.
static func resolve() -> Result:
    var state := ResolutionState.new()
    for id in AddonScanner.find_installed():
        state.mark_installed(id)

    var required := List.list_dependencies()
    if not required.is_ok():
        return required
    state.require_all(required.value)

    for i in range(Configuration.MAX_RESOLVE_ITERATIONS):
        var dependency := state.next_pending()
        if dependency == null:
            return Result.new()

        var result := Install.install(dependency)
        if not result.is_ok():
            return result

        state.mark_installed(dependency.id)
        var folder := Configuration.RESOLVED_DESTINATION.path_join(dependency.id)
        var manifest := ManifestReader.read_optional(folder.path_join(Configuration.MANIFEST_FILE_NAME))
        if not manifest.is_ok():
            return manifest
        state.require_all(manifest.value.dependencies)

    if state.is_complete():
        return Result.new()
    return Result.new(null, ERR_BUSY,
        'Reached the limit of %d downloads. Next unresolved dependency is "%s". Run resolve again to continue.'
        % [Configuration.MAX_RESOLVE_ITERATIONS, state.next_pending().id])
