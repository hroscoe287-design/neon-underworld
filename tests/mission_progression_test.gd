extends SceneTree

func _initialize() -> void:
    _test_district_mission_counts_only_unique_visits()
    _test_early_exploration_is_credited()
    _test_district_plazas_match_population_regions()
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

func _test_district_plazas_match_population_regions() -> void:
    var world_source := FileAccess.get_file_as_string("res://scripts/world.gd")
    var population_source := FileAccess.get_file_as_string("res://scripts/population_manager.gd")
    var plaza_centers: Array[String] = [
        "Vector3(-58.0, 0.0, -58.0)",
        "Vector3(58.0, 0.0, -58.0)",
        "Vector3(-58.0, 0.0, 58.0)",
        "Vector3(58.0, 0.0, 58.0)",
        "Vector3(0.0, 0.0, -82.0)",
        "Vector3(0.0, 0.0, 82.0)"
    ]
    for center in plaza_centers:
        assert(world_source.contains(center), "World district gateway/discovery is missing plaza " + center)
        assert(population_source.contains(center), "Resident district assignment is missing plaza " + center)
    assert(not world_source.contains("Vector3(-46.0, 0.0, -46.0)"), "District gateways must not remain inside building footprints.")
