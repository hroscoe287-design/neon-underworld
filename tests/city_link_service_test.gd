extends SceneTree

func _initialize() -> void:
    call_deferred("_run_transit_checks")

func _run_transit_checks() -> void:
    var root := Node3D.new()
    get_root().add_child(root)
    var player := CharacterBody3D.new()
    root.add_child(player)
    var service_script: GDScript = load("res://scripts/city_services.gd")
    var transit_script: GDScript = load("res://scripts/transit_director.gd")
    var services: Node = service_script.new()
    root.add_child(services)
    var director: Node3D = transit_script.new()
    root.add_child(director)
    var route: Array[Dictionary] = [
        {"name": "CENTRAL EXCHANGE", "position": Vector3.ZERO},
        {"name": "SOUTH ARCADE", "position": Vector3(10.0, 0.0, 0.0)}
    ]
    director.call("initialize", root, player, services, route)
    # Keep the harness deterministic: advance both systems only through explicit test ticks.
    services.set_process(false)
    director.set_process(false)

    assert(bool(director.call("board_at_stop", 1)), "A remote stop should return a handled wait message.")
    assert(not bool(director.get("travelling")), "Passengers must not board a tram that has not arrived.")
    assert(int(services.get("credits")) == 500, "Waiting for the tram must not charge a fare.")

    assert(bool(director.call("board_at_stop", 0)), "Passengers should board when the tram is at their station.")
    assert(bool(director.get("travelling")), "Boarding should begin the passenger journey.")
    assert(int(services.get("credits")) == 485, "A valid boarding should charge one 15-credit fare.")
    director.call("_process", 1.0)
    assert(not bool(director.get("travelling")), "The passenger ride should complete at the next station.")
    assert(player.visible, "The player should be restored after arrival.")
    assert(int(services.get("transit_rides")) == 1, "A completed passenger ride should count once.")

    var arrival_position: Vector3 = director.get("tram").global_position
    director.call("_process", 3.1)
    var moving_position: Vector3 = director.get("tram").global_position
    assert(moving_position.distance_to(arrival_position) > 0.1, "The empty tram should resume its autonomous route after the station dwell.")

    print("CITY LINK SERVICE CHECKS PASSED")
    root.free()
    quit(0)
