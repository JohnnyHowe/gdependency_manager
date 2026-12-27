## Runs Git synchronously using the executable on PATH.

const Result := preload("../result.gd")


## Shallow-clones [param url] into [param target] at depth one.
## On a nonzero Git exit, the result includes the exit status and captured output.
static func clone(url: String, target: String) -> Result:
    var output := []
    var args := PackedStringArray(["clone", "--depth", "1", "--", url, target])
    var status := OS.execute("git", args, output, true)
    if status == -1:
        return Result.new(null, FAILED, "Cannot start Git. Check that Git is installed and on PATH.")
    if status != 0:
        var details := "\n".join(output).strip_edges()
        return Result.new(status, FAILED,
            'Git failed to clone into "%s" (exit %d). %s' % [target, status, details])
    return Result.new()
