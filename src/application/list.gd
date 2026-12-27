## Collects dependency declarations across the project.

const AddonScanner := preload("../infrastructure/addon_scanner.gd")
const Dependency := preload("../domain/dependency.gd")
const ManifestReader := preload("../infrastructure/manifest_reader.gd")
const Result := preload("../result.gd")


## Returns all declarations in discovery order, including duplicate IDs.
## Stops at the first unreadable or invalid manifest.
static func list_dependencies() -> Result:
    var dependencies: Array[Dependency] = []
    for path in AddonScanner.find_manifests():
        var result := ManifestReader.read(path)
        if not result.is_ok():
            return result
        dependencies.append_array(result.value.dependencies)
    return Result.new(dependencies)
