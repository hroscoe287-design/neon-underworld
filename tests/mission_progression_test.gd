extends SceneTree

func _initialize() -> void:
    _test_district_mission_counts_only_unique_visits()
    _test_early_exploration_is_credited()
    print("MISSION PROGRESSION TESTS PASSED")
    quit()

func _test_district_mission_counts_only_unique_visits() -> void:
    var service_script: GDScript = load("res://scripts/city_services.gd")
    var services: Node = service_script.new()
    services.set("mission_index", 10)
    services.call("record_district_visit", "Neon Market")
    services.call("record_district_visit", "Neon Market")
    assert(int(services.get("mission_progress")) == 1, "A repeated district must not count twice.")
    services.call("record_district_visit", "Glassline Financial")
    assert(int(services.get("mission_progress")) == 2, "Two unique districts should produce 2/3 progress.")
    services.call("record_district_visit", "Foundry Row")
    assert(int(services.get("mission_index")) == 11, "Three unique districts should complete the campaign.")
    services.free()

func _test_early_exploration_is_credited() -> void:
    var service_script: GDScript = load("res://scripts/city_services.gd")
    var services: Node = service_script.new()
    services.set("mission_index", 9)
    var discovered: Array[String] = ["Neon Market", "Glassline Financial", "Foundry Row"]
    services.set("discovered_districts", discovered)
    services.call("_complete_mission")
    assert(int(services.get("mission_index")) == 11, "Previously mapped districts should auto-complete the final exploration mission.")
    services.free()
