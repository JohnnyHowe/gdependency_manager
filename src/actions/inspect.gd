const Dependency := preload("../model/dependency.gd")
const ManifestParser := preload("../common/manifest_parser.gd")


## Checks the file at path.
## If valid, returns the dependencies, otherwise null.
static func inspect(path: StringName) -> Variant:
    return ManifestParser.parse_file(path)
