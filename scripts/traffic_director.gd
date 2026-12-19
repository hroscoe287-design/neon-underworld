extends Node
class_name TrafficDirector

## Lightweight ambient traffic simulation: simple meshes move along the
## Afterglow arterial roads without expensive physics bodies.

var world_root: Node3D
var traffic: Array[Dictionary] = []
var initialized: bool = false
var signal_clock: float = 0.0
var horizontal_green: bool = true
var signal_lamps: Array[MeshInstance3D] = []
var pedestrian_scan_clock: float = 0.0
var pedestrian_positions: Array[Vector3] = []
var pedestrian_scan_nodes: Array[Node] = []
var pedestrian_scan_cursor: int = 0
var pedestrian_scan_refresh_clock: float = 0.0
var last_pedestrian_scan_count: int = 0
const PEDESTRIAN_SCAN_BUDGET := 48
const PEDESTRIAN_LIST_REFRESH_SECONDS := 2.0
const ROAD_LIMIT := 104.0
const SIGNAL_PHASE_SECONDS := 9.0

func initialize(root: Node3D) -> void:
    world_root = root
    _spawn_road_traffic()
    _spawn_air_traffic()
    _build_traffic_signals()
    initialized = true

func _material(color: Color, glow: bool = false) -> StandardMaterial3D:
    var material := StandardMaterial3D.new()
    material.albedo_color = color
    material.metallic = 0.72
    material.roughness = 0.28
    if glow:
        material.emission_enabled = true
        material.emission = color
        material.emission_energy_multiplier = 1.4
    return material

func _make_vehicle(position: Vector3, direction: Vector3, color: Color, speed: float, aircraft: bool) -> void:
    var root := Node3D.new()
    root.name = "Ambient_Air_Traffic" if aircraft else "Ambient_City_Traffic"
    root.position = position
    root.rotation.y = atan2(-direction.x, -direction.z)
    var body := MeshInstance3D.new()
    var body_mesh := BoxMesh.new()
    body_mesh.size = Vector3(2.0, 0.62, 4.0) if not aircraft else Vector3(2.8, 0.5, 4.8)
    body.mesh = body_mesh
    body.position.y = 0.65
    body.material_override = _material(color, true)
    root.add_child(body)
    var canopy := MeshInstance3D.new()
    var canopy_mesh := BoxMesh.new()
    canopy_mesh.size = Vector3(1.25, 0.48, 1.5)
    canopy.mesh = canopy_mesh
    canopy.position = Vector3(0.0, 1.12, -0.35)
    canopy.material_override = _material(Color(0.025, 0.3, 0.42), true)
    root.add_child(canopy)
    var brake_lamps: Array[MeshInstance3D] = []
    for side in [-1.0, 1.0]:
        var headlamp := MeshInstance3D.new()
        var headlamp_mesh := BoxMesh.new()
        headlamp_mesh.size = Vector3(0.2, 0.12, 0.08)
        headlamp.mesh = headlamp_mesh
        headlamp.position = Vector3(side * 0.68, 0.58, -2.02)
        headlamp.material_override = _material(Color(0.18, 0.82, 1.0), true)
        root.add_child(headlamp)
        var tail_lamp := MeshInstance3D.new()
        var tail_mesh := BoxMesh.new()
        tail_mesh.size = Vector3(0.2, 0.14, 0.08)
        tail_lamp.mesh = tail_mesh
        tail_lamp.position = Vector3(side * 0.68, 0.58, 2.02)
        tail_lamp.material_override = _material(Color(0.85, 0.025, 0.045), true)
        root.add_child(tail_lamp)
        brake_lamps.append(tail_lamp)
    var wheels: Array[MeshInstance3D] = []
    if not aircraft:
        for side in [-1.0, 1.0]:
            for axle in [-1.0, 1.0]:
                var wheel := MeshInstance3D.new()
                var wheel_mesh := CylinderMesh.new()
                wheel_mesh.top_radius = 0.34
                wheel_mesh.bottom_radius = 0.34
                wheel_mesh.height = 0.2
                wheel.mesh = wheel_mesh
                wheel.position = Vector3(side * 0.98, 0.38, axle * 1.25)
                wheel.rotation.z = PI * 0.5
                wheel.material_override = _material(Color(0.018, 0.025, 0.04))
                root.add_child(wheel)
                wheels.append(wheel)
    world_root.add_child(root)
    traffic.append({"node": root, "direction": direction, "speed": speed, "current_speed": speed, "aircraft": aircraft, "wheels": wheels, "brake_lamps": brake_lamps})

func _spawn_road_traffic() -> void:
    var colors := [Color(0.06, 0.22, 0.34), Color(0.45, 0.08, 0.18), Color(0.12, 0.28, 0.2), Color(0.3, 0.27, 0.38), Color(0.62, 0.42, 0.12)]
    for i in range(10):
        var lane := -3.0 if i % 2 == 0 else 3.0
        var direction := Vector3.RIGHT if i % 2 == 0 else Vector3.LEFT
        var x := -90.0 + float(i) * 19.0
        var z := lane
        _make_vehicle(Vector3(x, 0.0, z), direction, colors[i % colors.size()], 7.0 + float(i % 4) * 1.5, false)
    for i in range(6):
        var lane := -3.0 if i % 2 == 0 else 3.0
        var direction := Vector3.FORWARD if i % 2 == 0 else Vector3.BACK
        var z := -85.0 + float(i) * 30.0
        _make_vehicle(Vector3(lane, 0.0, z), direction, colors[(i + 2) % colors.size()], 6.0 + float(i % 3) * 1.7, false)
    # Extra cross-avenue traffic adds visible movement deeper into the city grid.
    for i in range(8):
        var lane := -6.0 if i % 2 == 0 else 6.0
        var direction := Vector3.RIGHT if i % 2 == 0 else Vector3.LEFT
        var x := -96.0 + float(i) * 27.0
        _make_vehicle(Vector3(x, 0.0, lane), direction, colors[(i + 1) % colors.size()], 5.5 + float(i % 4) * 1.8, false)

func _spawn_air_traffic() -> void:
    for i in range(8):
        var direction := Vector3.RIGHT if i % 2 == 0 else Vector3.LEFT
        var x := -95.0 + float(i) * 45.0
        var z := -48.0 if i % 2 == 0 else 52.0
        var altitude := 22.0 + float(i % 4) * 5.0
        _make_vehicle(Vector3(x, altitude, z), direction, Color(0.08, 0.55, 0.82) if i % 2 == 0 else Color(0.55, 0.25, 0.9), 10.0 + float(i % 4) * 2.0, true)

func _build_traffic_signals() -> void:
    # Two signal heads make the main avenue crossing legible to drivers.
    for position in [Vector3(-5.2, 0.0, -5.2), Vector3(5.2, 0.0, 5.2)]:
        var pole := MeshInstance3D.new()
        var pole_mesh := BoxMesh.new()
        pole_mesh.size = Vector3(0.16, 4.2, 0.16)
        pole.mesh = pole_mesh
        pole.position = position + Vector3(0.0, 2.1, 0.0)
        pole.material_override = _material(Color(0.12, 0.15, 0.2))
        world_root.add_child(pole)
        var head := MeshInstance3D.new()
        var head_mesh := BoxMesh.new()
        head_mesh.size = Vector3(0.48, 1.25, 0.38)
        head.mesh = head_mesh
        head.position = position + Vector3(0.0, 4.25, 0.0)
        head.material_override = _material(Color(0.025, 0.035, 0.05))
        world_root.add_child(head)
        for lamp_index in range(2):
            var lamp := MeshInstance3D.new()
            var lamp_mesh := SphereMesh.new()
            lamp_mesh.radius = 0.13
            lamp_mesh.height = 0.26
            lamp.mesh = lamp_mesh
            lamp.position = position + Vector3(0.0, 4.62 - float(lamp_index) * 0.48, 0.205)
            lamp.material_override = _material(Color(0.12, 0.95, 0.28) if lamp_index == 0 else Color(0.95, 0.08, 0.06), true)
            world_root.add_child(lamp)
            signal_lamps.append(lamp)

func _is_vehicle_stopped_by_signal(vehicle: Node3D, direction: Vector3) -> bool:
    if absf(direction.x) > 0.5:
        if horizontal_green:
            return false
        if direction.x > 0.0:
            return vehicle.position.x < -7.0 and vehicle.position.x > -18.0
        return vehicle.position.x > 7.0 and vehicle.position.x < 18.0
    if not horizontal_green:
        return false
    if direction.z > 0.0:
        return vehicle.position.z < -7.0 and vehicle.position.z > -18.0
    return vehicle.position.z > 7.0 and vehicle.position.z < 18.0

func _process(delta: float) -> void:
    if not initialized:
        return
    pedestrian_scan_clock += delta
    pedestrian_scan_refresh_clock += delta
    if pedestrian_scan_refresh_clock >= PEDESTRIAN_LIST_REFRESH_SECONDS or pedestrian_scan_nodes.is_empty():
        pedestrian_scan_refresh_clock = 0.0
        pedestrian_scan_nodes = get_tree().get_nodes_in_group("city_citizens")
        pedestrian_scan_cursor = 0 if pedestrian_scan_nodes.is_empty() else pedestrian_scan_cursor % pedestrian_scan_nodes.size()
    if pedestrian_scan_clock >= 0.28:
        pedestrian_scan_clock = fposmod(pedestrian_scan_clock, 0.28)
        _collect_pedestrian_positions()
    signal_clock += delta
    if signal_clock >= SIGNAL_PHASE_SECONDS:
        signal_clock = fposmod(signal_clock, SIGNAL_PHASE_SECONDS)
        horizontal_green = not horizontal_green
    for i in range(signal_lamps.size()):
        var lamp := signal_lamps[i]
        if not is_instance_valid(lamp):
            continue
        var is_green_lamp := i % 2 == 0
        var active := is_green_lamp == horizontal_green
        var lamp_material := lamp.material_override as StandardMaterial3D
        if lamp_material != null:
            lamp_material.albedo_color = Color(0.08, 0.95, 0.22) if active and is_green_lamp else Color(0.95, 0.08, 0.05) if active else Color(0.12, 0.12, 0.14)
            lamp_material.emission = lamp_material.albedo_color
    for vehicle_index in range(traffic.size()):
        var entry: Dictionary = traffic[vehicle_index]
        var vehicle: Node3D = entry.node
        if not is_instance_valid(vehicle):
            continue
        var direction: Vector3 = entry.direction
        var target_speed := float(entry.speed)
        if not bool(entry.aircraft):
            if _is_vehicle_stopped_by_signal(vehicle, direction):
                target_speed = 0.0
            elif _pedestrian_blocks_lane(vehicle, direction):
                target_speed = 0.0
            else:
                target_speed = minf(target_speed, _vehicle_following_speed(vehicle_index, vehicle, direction, target_speed))
        entry.current_speed = move_toward(float(entry.current_speed), target_speed, 16.0 * delta)
        var is_braking := float(entry.current_speed) < float(entry.speed) * 0.72
        for brake_lamp in entry.brake_lamps:
            if not is_instance_valid(brake_lamp):
                continue
            var brake_material := brake_lamp.material_override as StandardMaterial3D
            if brake_material != null:
                brake_material.albedo_color = Color(1.0, 0.025, 0.035) if is_braking else Color(0.42, 0.012, 0.02)
                brake_material.emission = brake_material.albedo_color
                brake_material.emission_energy_multiplier = 2.4 if is_braking else 0.8
        for wheel in entry.wheels:
            if is_instance_valid(wheel):
                wheel.rotation.x += float(entry.current_speed) * delta / 0.34
        vehicle.position += direction * float(entry.current_speed) * delta
        if direction.x > 0.0 and vehicle.position.x > ROAD_LIMIT:
            vehicle.position.x = -ROAD_LIMIT
        elif direction.x < 0.0 and vehicle.position.x < -ROAD_LIMIT:
            vehicle.position.x = ROAD_LIMIT
        elif direction.z > 0.0 and vehicle.position.z > ROAD_LIMIT:
            vehicle.position.z = -ROAD_LIMIT
        elif direction.z < 0.0 and vehicle.position.z < -ROAD_LIMIT:
            vehicle.position.z = ROAD_LIMIT

func _pedestrian_blocks_lane(vehicle: Node3D, direction: Vector3) -> bool:
    for pedestrian_position in pedestrian_positions:
        var offset := pedestrian_position - vehicle.position
        offset.y = 0.0
        var forward_distance := offset.dot(direction)
        if forward_distance < 0.0 or forward_distance > 7.5:
            continue
        var lateral_offset := offset - direction * forward_distance
        if lateral_offset.length() < 2.0:
            return true
    return false

func _vehicle_following_speed(vehicle_index: int, vehicle: Node3D, direction: Vector3, cruise_speed: float) -> float:
    var safe_speed := cruise_speed
    for other_index in range(traffic.size()):
        if other_index == vehicle_index:
            continue
        var other_entry: Dictionary = traffic[other_index]
        if bool(other_entry.aircraft):
            continue
        var other_direction: Vector3 = other_entry.direction
        if direction.dot(other_direction) < 0.98:
            continue
        var other_vehicle: Node3D = other_entry.node
        if not is_instance_valid(other_vehicle):
            continue
        var offset := other_vehicle.position - vehicle.position
        offset.y = 0.0
        var forward_distance := offset.dot(direction)
        if forward_distance <= 0.0 or forward_distance >= 10.0:
            continue
        var lateral_offset := offset - direction * forward_distance
        if lateral_offset.length() < 1.8:
            safe_speed = minf(safe_speed, cruise_speed * clampf((forward_distance - 2.2) / 7.8, 0.0, 1.0))
    return safe_speed


func _collect_pedestrian_positions() -> void:
    pedestrian_positions.clear()
    last_pedestrian_scan_count = 0
    var total := pedestrian_scan_nodes.size()
    if total == 0:
        return
    var scan_count := mini(total, PEDESTRIAN_SCAN_BUDGET)
    for offset in range(scan_count):
        var index := (pedestrian_scan_cursor + offset) % total
        var pedestrian := pedestrian_scan_nodes[index]
        if not is_instance_valid(pedestrian):
            continue
        if pedestrian is Node3D:
            pedestrian_positions.append((pedestrian as Node3D).global_position)
            last_pedestrian_scan_count += 1
    pedestrian_scan_cursor = (pedestrian_scan_cursor + scan_count) % total
