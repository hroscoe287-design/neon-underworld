extends SceneTree

func _initialize() -> void:
    var root := Node3D.new()
    get_root().add_child(root)
    var director_script: GDScript = load("res://scripts/traffic_director.gd")
    var director: Node = director_script.new()
    root.add_child(director)
    for index in range(120):
        var resident := Node3D.new()
        resident.add_to_group("city_citizens")
        resident.position = Vector3(float(index), 0.0, 0.0)
        root.add_child(resident)
    director.set("pedestrian_scan_nodes", get_nodes_in_group("city_citizens"))
    director.call("_collect_pedestrian_positions")
    assert(int(director.get("last_pedestrian_scan_count")) == 48, "Traffic should inspect no more than 48 residents per scan.")
    var first_cursor := int(director.get("pedestrian_scan_cursor"))
    director.call("_collect_pedestrian_positions")
    assert(int(director.get("last_pedestrian_scan_count")) == 48, "Each rotating scan should stay within its fixed budget.")
    assert(int(director.get("pedestrian_scan_cursor")) != first_cursor, "The resident scan cursor should rotate to cover the full crowd over time.")
    assert(director.get("pedestrian_positions").size() == 48, "Only the current bounded sample should be tested for lane obstruction.")
    print("TRAFFIC CROWD BUDGET CHECKS PASSED")
    root.free()
    quit(0)
