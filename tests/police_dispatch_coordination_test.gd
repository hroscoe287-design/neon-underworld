extends SceneTree

func _initialize() -> void:
    call_deferred("_run_dispatch_checks")

func _run_dispatch_checks() -> void:
    var root := Node3D.new()
    get_root().add_child(root)
    var player := CharacterBody3D.new()
    player.position = Vector3(5.0, 0.0, 7.0)
    root.add_child(player)
    var service_script: GDScript = load("res://scripts/city_services.gd")
    var services: Node = service_script.new()
    root.add_child(services)
    services.set("world_root", root)
    services.set("player", player)
    services.set("wanted_level", 3)
    services.set("has_witness_report", true)
    services.set("last_witness_report_position", Vector3(40.0, 0.0, -25.0))
    services.set("dispatch_last_known_position", Vector3(40.0, 0.0, -25.0))

    services.call("_spawn_police_unit")
    services.call("_spawn_police_unit")
    services.call("_spawn_police_unit")
    var units: Array = services.get("police_units")
    assert(units.size() == 3, "Dispatch should create the requested patrol response.")
    var staging_positions: Array[Vector3] = []
    var roles: Array[String] = []
    for unit in units:
        staging_positions.append(unit.global_position)
        roles.append(str(unit.get_meta("dispatch_role", "")))
        assert(unit.get_meta("dispatch_origin") == Vector3(40.0, 0.0, -25.0), "Every patrol should retain the witness-reported scene.")
        assert(unit.get_meta("radio_status") == "EN ROUTE", "New units should expose their dispatch state.")
        var dispatch_label := unit.get_node_or_null("DispatchStatus") as Label3D
        assert(is_instance_valid(dispatch_label), "Each dispatched unit should display a visible radio status.")
        assert(dispatch_label.text.contains(str(unit.get_meta("dispatch_role"))), "The patrol label should identify its assigned role.")
    assert(staging_positions[0].distance_to(staging_positions[1]) > 5.0, "Units should stage at separate positions instead of stacking.")
    assert(roles.has("INTERCEPTOR") and roles.has("TRACKER") and roles.has("RIGHT FLANK"), "Dispatch should assign complementary patrol and K9 roles.")

    player.global_position = Vector3(500.0, 0.0, 500.0)
    services.call("_update_police", 0.1)
    for unit in units:
        assert(unit.get_meta("radio_status") == "SEARCHING LAST SIGHTING", "Out-of-sight units should switch into a coordinated search state.")
        var status_label := unit.get_node_or_null("DispatchStatus") as Label3D
        assert(status_label.text.contains("SEARCHING LAST SIGHTING"), "Visible radio labels should update when patrols lose sight.")

    print("POLICE DISPATCH COORDINATION CHECKS PASSED")
    root.free()
    quit(0)
