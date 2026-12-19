extends Node

## Rotating neighborhood events that pull nearby residents into shared activities.
signal event_changed(message: String)

const EVENTS: Array[Dictionary] = [
    {"name": "AFTERGLOW BLOCK PARTY", "position": Vector3(0.0, 0.0, 0.0), "activity": "dance", "color": Color(1.0, 0.12, 0.48)},
    {"name": "NEON MARKET NIGHT BAZAAR", "position": Vector3(58.0, 0.0, -58.0), "activity": "eat", "color": Color(1.0, 0.62, 0.18)},
    {"name": "FOUNDRY STREETBALL RUN", "position": Vector3(-58.0, 0.0, 58.0), "activity": "practice_move", "color": Color(0.15, 0.82, 1.0)},
    {"name": "HARBOR SOUNDCLASH", "position": Vector3(58.0, 0.0, 58.0), "activity": "street_perform", "color": Color(0.58, 0.28, 1.0)},
    {"name": "SKYGARDEN CREATOR MEETUP", "position": Vector3(0.0, 0.0, 82.0), "activity": "record_clip", "color": Color(0.18, 0.92, 0.58)},
    {"name": "MEGADOME CHAMPIONSHIP NIGHT", "position": Vector3(-58.0, 0.0, -58.0), "activity": "practice_move", "color": Color(1.0, 0.82, 0.18)}
]
const EVENT_INTERVAL := 105.0
const EVENT_DURATION := 78.0
var world_root: Node3D
var event_index: int = -1
var event_clock: float = 0.0
var active_event_timer: float = 0.0
var invitation_clock: float = 0.0
var active_event: Dictionary = {}
var player_rewarded_this_event: bool = false
var player_presence_timer: float = 0.0
var beacon_animation_clock: float = 0.0
var event_beacons: Array[Node3D] = []

func initialize(root: Node3D) -> void:
    world_root = root
    _build_event_beacons()
    event_clock = EVENT_INTERVAL - 12.0

func _build_event_beacons() -> void:
    for event in EVENTS:
        var marker := Node3D.new()
        marker.name = "EventBeacon_" + str(event.name).replace(" ", "_")
        var position: Vector3 = event.position
        var color: Color = event.color
        var platform := MeshInstance3D.new()
        var platform_mesh := CylinderMesh.new()
        platform_mesh.top_radius = 2.0
        platform_mesh.bottom_radius = 2.0
        platform_mesh.height = 0.16
        platform.mesh = platform_mesh
        platform.position = Vector3(0.0, 0.08, 0.0)
        var platform_material := StandardMaterial3D.new()
        platform_material.albedo_color = color.darkened(0.65)
        platform_material.emission_enabled = true
        platform_material.emission = color
        platform_material.emission_energy_multiplier = 0.65
        platform.material_override = platform_material
        marker.add_child(platform)
        var mast := MeshInstance3D.new()
        var mast_mesh := BoxMesh.new()
        mast_mesh.size = Vector3(0.18, 3.0, 0.18)
        mast.mesh = mast_mesh
        mast.position = Vector3(0.0, 1.5, 0.0)
        mast.material_override = platform_material
        marker.add_child(mast)
        marker.position = position
        world_root.add_child(marker)
        event_beacons.append(marker)

func _process(delta: float) -> void:
    beacon_animation_clock += delta
    _animate_event_beacons()
    event_clock += delta
    invitation_clock += delta
    if not active_event.is_empty():
        active_event_timer = maxf(0.0, active_event_timer - delta)
        if active_event_timer <= 0.0:
            event_changed.emit("CITY EVENT WRAPPED • RESIDENTS RETURN TO THEIR ROUTINES.")
            active_event.clear()
    if event_clock >= EVENT_INTERVAL:
        event_clock = 0.0
        _activate_next_event()
    if not active_event.is_empty() and invitation_clock >= 7.0:
        invitation_clock = 0.0
        _invite_nearby_residents()
    _check_player_event_participation(delta)

func _activate_next_event() -> void:
    event_index = (event_index + 1) % EVENTS.size()
    active_event = EVENTS[event_index]
    player_rewarded_this_event = false
    player_presence_timer = 0.0
    event_clock = 0.0
    active_event_timer = EVENT_DURATION
    invitation_clock = 7.0
    event_changed.emit("CITY EVENT LIVE • " + str(active_event.name) + " • RESIDENTS ARE GATHERING.")
    _invite_nearby_residents()

func _invite_nearby_residents() -> void:
    if active_event.is_empty() or not is_instance_valid(world_root):
        return
    var event_position: Vector3 = active_event.position
    var attendees := 0
    for citizen in get_tree().get_nodes_in_group("city_citizens"):
        if not is_instance_valid(citizen):
            continue
        if citizen.global_position.distance_to(event_position) > 105.0:
            continue
        citizen.call("attend_city_event", str(active_event.name), event_position, str(active_event.activity), 55.0)
        attendees += 1
    if attendees > 0:
        event_changed.emit("CITY EVENT • " + str(active_event.name) + " • " + str(attendees) + " RESIDENTS INVITED.")

func _check_player_event_participation(delta: float) -> void:
    if active_event.is_empty() or player_rewarded_this_event or not is_instance_valid(world_root):
        return
    var player_node := world_root.get("player") as CharacterBody3D
    if not is_instance_valid(player_node):
        return
    var event_position: Vector3 = active_event.position
    if player_node.global_position.distance_to(event_position) > 13.0:
        player_presence_timer = 0.0
        return
    player_presence_timer += delta
    if player_presence_timer < 8.0:
        return
    player_rewarded_this_event = true
    var services := world_root.get("services") as Node
    if is_instance_valid(services):
        services.call("add_credits", 75, "CITY EVENT PARTICIPATION")
        services.call("add_experience", 20)
        services.call("record_city_event_visit")
    event_changed.emit("EVENT PARTICIPATION REWARDED • +75 CREDITS • " + str(active_event.name))


func _animate_event_beacons() -> void:
    for i in range(event_beacons.size()):
        var beacon := event_beacons[i]
        if not is_instance_valid(beacon):
            continue
        var phase := beacon_animation_clock * 1.7 + float(i) * 0.85
        var is_active := not active_event.is_empty() and str(active_event.get("name", "")) == str(EVENTS[i].name)
        beacon.position.y = 0.16 + sin(phase) * (0.2 if is_active else 0.12)
        beacon.rotation.y += (0.8 if is_active else 0.22) * get_process_delta_time()
        if beacon.get_child_count() > 0:
            var platform := beacon.get_child(0) as Node3D
            if is_instance_valid(platform):
                var pulse_strength := 0.105 if is_active else 0.055
                var pulse := 1.0 + (sin(phase * (2.4 if is_active else 1.6)) + 1.0) * pulse_strength
                platform.scale = Vector3(pulse, 1.0, pulse)
                var material := platform.material_override as StandardMaterial3D
                if is_instance_valid(material):
                    material.emission_energy_multiplier = 1.8 if is_active else 0.65
