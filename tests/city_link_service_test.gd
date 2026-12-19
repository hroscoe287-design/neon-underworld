extends SceneTree

func _initialize() -> void:
    call_deferred("_run_transit_checks")

func _expect(condition: bool, message: String) -> bool:
    if condition:
        return true
    push_error("CITY LINK CHECK FAILED: " + message)
    quit(1)
    return false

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
    services.set_process(false)
    director.set_process(false)

    if not _expect(bool(director.call("board_at_stop", 1)), "Remote stop should return a handled wait message."): return
    if not _expect(not bool(director.get("travelling")), "Passenger must not board a tram that has not arrived."): return
    if not _expect(int(services.get("credits")) == 500, "Waiting must not charge a fare."): return

    if not _expect(bool(director.call("board_at_stop", 0)), "Passenger should board at the current station."): return
    if not _expect(bool(director.get("travelling")), "Boarding should begin the journey."): return
    if not _expect(int(services.get("credits")) == 485, "Valid boarding should charge one 15-credit fare."): return
    director.call("_process", 1.0)
    if not _expect(not bool(director.get("travelling")), "Passenger ride should complete at the next station."): return
    if not _expect(player.visible, "Player should be restored after arrival."): return
    if not _expect(int(services.get("transit_rides")) == 1, "Completed ride should count exactly once."): return

    var arrival_position: Vector3 = director.get("tram").global_position
    director.call("_process", 3.1)
    var moving_position: Vector3 = director.get("tram").global_position
    if not _expect(moving_position.distance_to(arrival_position) > 0.1, "Empty tram should resume its autonomous route after station dwell."): return

    # A removed tram must not strand a hidden passenger or disable movement.
    if not _expect(bool(director.call("board_at_stop", 1)), "Passenger should be able to board at the second station."): return
    if not _expect(bool(director.get("travelling")), "Second journey should start before interruption."): return
    var broken_tram: Node3D = director.get("tram")
    broken_tram.free()
    director.call("_process", 0.1)
    if not _expect(not bool(director.get("travelling")), "Interrupted journey should be cleared."): return
    if not _expect(player.visible, "Interrupted passenger should be made visible again."): return
    if not _expect(player.is_physics_processing(), "Player physics should be restored after interruption."): return
    if not _expect(is_instance_valid(director.get("tram")), "Transit director should rebuild its tram after interruption."): return

    print("CITY LINK SERVICE CHECKS PASSED")
    root.free()
    quit(0)
