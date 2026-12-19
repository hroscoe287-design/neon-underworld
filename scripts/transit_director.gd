extends Node3D

signal transit_message(message: String)

const CRUISE_SPEED := 18.0
const BOARDING_RADIUS := 6.0
const STATION_DWELL_SECONDS := 3.0

var world_root: Node3D
var player: CharacterBody3D
var services: Node
var stops: Array[Dictionary] = []
var tram: Node3D
var travelling: bool = false
var origin_index: int = -1
var destination_index: int = -1
var ride_progress: float = 0.0
var ride_distance: float = 0.0
var idle_stop_index: int = 0
var idle_dwell_timer: float = STATION_DWELL_SECONDS
var idle_route_progress: float = 0.0
var _from_position: Vector3
var _to_position: Vector3
var _idle_from_position: Vector3
var _idle_to_position: Vector3

func initialize(root: Node3D, player_node: CharacterBody3D, service_node: Node, route_stops: Array[Dictionary]) -> void:
    world_root = root
    player = player_node
    services = service_node
    stops = route_stops.duplicate(true)
    _build_tram()
    if not stops.is_empty():
        idle_stop_index = 0
        tram.global_position = stops[0].position + Vector3(0.0, 0.15, 0.0)
        _set_idle_route_target()

func _build_tram() -> void:
    tram = Node3D.new()
    tram.name = "CITY_LINK_AUTONOMOUS_TRAM"
    var body := MeshInstance3D.new()
    var body_mesh := BoxMesh.new()
    body_mesh.size = Vector3(2.8, 2.1, 7.0)
    body.mesh = body_mesh
    var body_material := StandardMaterial3D.new()
    body_material.albedo_color = Color(0.018, 0.12, 0.2)
    body_material.metallic = 0.78
    body_material.roughness = 0.24
    body_material.emission_enabled = true
    body_material.emission = Color(0.0, 0.68, 0.95)
    body_material.emission_energy_multiplier = 1.35
    body.material_override = body_material
    body.position.y = 1.35
    tram.add_child(body)
    var roof := MeshInstance3D.new()
    var roof_mesh := BoxMesh.new()
    roof_mesh.size = Vector3(2.45, 0.12, 5.9)
    roof.mesh = roof_mesh
    roof.position.y = 2.48
    roof.material_override = body_material
    tram.add_child(roof)
    var window_material := StandardMaterial3D.new()
    window_material.albedo_color = Color(0.015, 0.48, 0.62, 0.82)
    window_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
    window_material.metallic = 0.55
    for side in [-1.0, 1.0]:
        var windows := MeshInstance3D.new()
        var window_mesh := BoxMesh.new()
        window_mesh.size = Vector3(0.06, 0.82, 5.4)
        windows.mesh = window_mesh
        windows.position = Vector3(side * 1.42, 1.62, 0.0)
        windows.material_override = window_material
        tram.add_child(windows)
    for side in [-1.0, 1.0]:
        for z in [-2.35, 2.35]:
            var wheel := MeshInstance3D.new()
            var wheel_mesh := CylinderMesh.new()
            wheel_mesh.top_radius = 0.38
            wheel_mesh.bottom_radius = 0.38
            wheel_mesh.height = 0.18
            wheel.mesh = wheel_mesh
            wheel.rotation_degrees.z = 90.0
            wheel.position = Vector3(side * 1.45, 0.55, z)
            tram.add_child(wheel)
    world_root.add_child(tram)

func board_at_stop(stop_index: int) -> bool:
    if travelling:
        transit_message.emit("CITY LINK IS ALREADY MOVING • WAIT FOR THE NEXT ARRIVAL.")
        return true
    if not is_instance_valid(player) or stops.size() < 2 or stop_index < 0 or stop_index >= stops.size():
        return false
    if not is_instance_valid(tram):
        transit_message.emit("CITY LINK OFFLINE • TRANSIT VEHICLE UNAVAILABLE.")
        return true
    var stop_position: Vector3 = stops[stop_index].position
    if tram.global_position.distance_to(stop_position + Vector3(0.0, 0.15, 0.0)) > BOARDING_RADIUS:
        transit_message.emit("CITY LINK TRAM EN ROUTE • PLEASE WAIT AT " + str(stops[stop_index].name) + ".")
        return true
    if not is_instance_valid(services):
        transit_message.emit("CITY LINK OFFLINE • FARE SERVICE UNAVAILABLE.")
        return true
    if not bool(services.call("spend_credits", 15, "CITY LINK TRANSIT")):
        transit_message.emit("CITY LINK FARE: 15 CREDITS • INSUFFICIENT FUNDS.")
        return true
    origin_index = stop_index
    destination_index = (origin_index + 1) % stops.size()
    _from_position = stop_position
    _to_position = stops[destination_index].position
    ride_distance = _from_position.distance_to(_to_position)
    ride_progress = 0.0
    travelling = true
    idle_dwell_timer = 0.0
    player.visible = false
    player.set_physics_process(false)
    player.velocity = Vector3.ZERO
    tram.global_position = _from_position + Vector3(0.0, 0.15, 0.0)
    _face_toward(_to_position - _from_position)
    transit_message.emit("CITY LINK DEPARTING • " + str(stops[origin_index].name) + " → " + str(stops[destination_index].name) + " • 15 CREDITS.")
    return true

func _process(delta: float) -> void:
    if travelling:
        _process_passenger_ride(delta)
    else:
        _process_autonomous_service(delta)

func _process_passenger_ride(delta: float) -> void:
    if not is_instance_valid(tram):
        _recover_interrupted_ride()
        return
    ride_progress = minf(1.0, ride_progress + CRUISE_SPEED * delta / maxf(ride_distance, 1.0))
    tram.global_position = _from_position.lerp(_to_position, ride_progress) + Vector3(0.0, 0.15, 0.0)
    _face_toward(_to_position - _from_position)
    if ride_progress >= 1.0:
        _complete_ride()


func _recover_interrupted_ride() -> void:
    # Never leave the player hidden or physics-disabled if the transit vehicle
    # is removed during a ride (for example, by a scene reload or damage event).
    var recovery_index := origin_index if origin_index >= 0 and origin_index < stops.size() else 0
    travelling = false
    if is_instance_valid(player):
        player.global_position = stops[recovery_index].position + Vector3(0.0, 1.0, 0.0)
        player.velocity = Vector3.ZERO
        player.visible = true
        player.set_physics_process(true)
    origin_index = -1
    destination_index = -1
    ride_progress = 0.0
    if is_instance_valid(world_root):
        _build_tram()
        idle_stop_index = recovery_index
        tram.global_position = stops[idle_stop_index].position + Vector3(0.0, 0.15, 0.0)
        _set_idle_route_target()
        idle_dwell_timer = STATION_DWELL_SECONDS
    transit_message.emit("CITY LINK SERVICE INTERRUPTED • PASSENGER SAFELY RETURNED TO " + str(stops[recovery_index].name) + ".")

func _process_autonomous_service(delta: float) -> void:
    if not is_instance_valid(tram) or stops.size() < 2:
        return
    if idle_dwell_timer > 0.0:
        var remaining_delta := delta - idle_dwell_timer
        idle_dwell_timer = maxf(0.0, idle_dwell_timer - delta)
        if remaining_delta <= 0.0:
            return
        delta = remaining_delta
    var segment_distance := _idle_from_position.distance_to(_idle_to_position)
    idle_route_progress = minf(1.0, idle_route_progress + CRUISE_SPEED * delta / maxf(segment_distance, 1.0))
    tram.global_position = _idle_from_position.lerp(_idle_to_position, idle_route_progress) + Vector3(0.0, 0.15, 0.0)
    _face_toward(_idle_to_position - _idle_from_position)
    if idle_route_progress >= 1.0:
        idle_stop_index = (idle_stop_index + 1) % stops.size()
        tram.global_position = _idle_to_position + Vector3(0.0, 0.15, 0.0)
        idle_dwell_timer = STATION_DWELL_SECONDS
        _set_idle_route_target()
        transit_message.emit("CITY LINK ARRIVING • " + str(stops[idle_stop_index].name) + ".")

func _set_idle_route_target() -> void:
    if stops.size() < 2:
        return
    _idle_from_position = stops[idle_stop_index].position
    var next_index := (idle_stop_index + 1) % stops.size()
    _idle_to_position = stops[next_index].position
    idle_route_progress = 0.0

func _face_toward(direction: Vector3) -> void:
    direction.y = 0.0
    if direction.length_squared() > 0.01 and is_instance_valid(tram):
        tram.rotation.y = atan2(-direction.x, -direction.z)

func _complete_ride() -> void:
    travelling = false
    idle_stop_index = destination_index
    _set_idle_route_target()
    idle_dwell_timer = STATION_DWELL_SECONDS
    if is_instance_valid(player):
        player.global_position = _to_position + Vector3(0.0, 1.0, 0.0)
        player.velocity = Vector3.ZERO
        player.visible = true
        player.set_physics_process(true)
    if is_instance_valid(services):
        services.call("record_transit_use")
    transit_message.emit("CITY LINK ARRIVED • " + str(stops[destination_index].name) + " • PLEASE EXIT SAFELY.")
    origin_index = -1
    destination_index = -1
