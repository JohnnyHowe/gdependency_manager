## Carries an operation’s return value, error code and diagnostic message.

## [constant OK] on success, otherwise the operation’s error code.
var error: Error
## Optional diagnostic or confirmation for the caller to display.
var message: String
## Operation-specific payload. Check [method is_ok] before using it.
var value: Variant


## Creates a successful result by default. Supply [param code] and [param detail] for failures.
func _init(data: Variant = null, code: Error = OK, detail: String = "") -> void:
    value = data
    error = code
    message = detail


## Returns whether the operation succeeded.
func is_ok() -> bool:
    return error == OK
