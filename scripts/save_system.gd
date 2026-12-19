extends RefCounted
class_name NeonUnderworldSave

const SAVE_PATH := "user://neon_underworld_save.json"
const SAVE_VERSION := 1

static func write_save(data: Dictionary, path: String = SAVE_PATH) -> Dictionary:
    var payload := data.duplicate(true)
    payload["version"] = SAVE_VERSION
    payload["saved_at_unix"] = int(Time.get_unix_time_from_system())
    var file := FileAccess.open(path, FileAccess.WRITE)
    if file == null:
        return {"ok": false, "error": error_string(FileAccess.get_open_error())}
    file.store_string(JSON.stringify(payload, "\t"))
    file.flush()
    var write_error := file.get_error()
    file.close()
    if write_error != OK:
        return {"ok": false, "error": error_string(write_error)}
    return {"ok": true, "path": path}

static func read_save(path: String = SAVE_PATH) -> Dictionary:
    if not FileAccess.file_exists(path):
        return {"ok": false, "error": "Save file does not exist yet."}
    var file := FileAccess.open(path, FileAccess.READ)
    if file == null:
        return {"ok": false, "error": error_string(FileAccess.get_open_error())}
    var raw := file.get_as_text()
    file.close()
    var parsed: Variant = JSON.parse_string(raw)
    if not parsed is Dictionary:
        return {"ok": false, "error": "Save file is damaged or is not valid JSON."}
    if int(parsed.get("version", 0)) != SAVE_VERSION:
        return {"ok": false, "error": "Save version is not supported by this build."}
    return {"ok": true, "data": parsed}
