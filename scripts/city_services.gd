extends Node
class_name CityServices

## Connected gameplay layer: inventory, economy, progression, factions, missions,
## wanted heat and a lightweight law-enforcement response director.

signal state_changed(message: String)
signal player_damaged(amount: float, reason: String)
signal wanted_changed(level: int, heat: float)

const STYLE_NAMES := ["Boxing", "Kung Fu", "Tibetan Flow", "Saber", "Capoeira", "Muay Thai"]
const SHOP_ITEMS := {
    "Neon Runner Outfit": {"price": 120, "type": "clothing", "description": "A reactive streetwear set."},
    "Harbor Deck Jacket": {"price": 180, "type": "clothing", "description": "Weatherproof harbor workwear with reflective trim."},
    "Solar Nomad Wrap": {"price": 210, "type": "clothing", "description": "Lightweight layered desert-city travelwear."},
    "Chrome Minimal Suit": {"price": 300, "type": "clothing", "description": "A clean metallic executive street silhouette."},
    "Nightlife Circuit Set": {"price": 260, "type": "clothing", "description": "High-contrast clubwear with luminous accents."},
    "Foundry Utility Rig": {"price": 240, "type": "clothing", "description": "Heavy-duty industrial layers and reinforced panels."},
    "Hoverboard Core": {"price": 350, "type": "mobility", "description": "A personal anti-gravity board."},
    "Jetpack Rig": {"price": 900, "type": "mobility", "description": "A compact vertical-mobility rig."},
    "Flying Boots": {"price": 1300, "type": "mobility", "description": "Impulse-assisted aerial boots."},
    "Powered Exosuit": {"price": 2400, "type": "armor", "description": "A reinforced powered suit."},
    "Gundam-Class Frame": {"price": 6500, "type": "armor", "description": "A heavy humanoid powered frame."},
    "Pulse Saber": {"price": 650, "type": "weapon", "description": "A training-grade energy blade."},
    "Street Bike": {"price": 1100, "type": "vehicle", "description": "A fast personal street bike."},
    "Drone Companion": {"price": 800, "type": "companion", "description": "A scout drone."},
    "Robotic K9 Companion": {"price": 2200, "type": "companion", "description": "A patrol-grade robotic dog."},
    "Cyberdeck": {"price": 750, "type": "technology", "description": "A portable hacking and access terminal."},
    "Black Market Access": {"price": 1200, "type": "property", "description": "Unlocks the underground dealer network."},
    "Safehouse Key": {"price": 1500, "type": "property", "description": "Access to a personal safehouse."},
    "Night Market Stall": {"price": 2800, "type": "property", "description": "A player-owned street-food stall with recurring neighborhood revenue."},
    "Skyline Noodle Bar": {"price": 5200, "type": "property", "description": "A premium late-night restaurant with higher recurring revenue."},
    "Floodline Marina": {"price": 8000, "type": "property", "description": "A waterfront yacht-charter and docking business with recurring harbor revenue."}
}
const MISSION_CHAIN := [
    {"title": "First Contact", "brief": "Meet the fixer in Afterglow.", "reward": 150, "objective": "talk"},
    {"title": "Street Sweep", "brief": "Defeat three hostile crew members.", "reward": 350, "objective": "combat"},
    {"title": "A Better Exit", "brief": "Buy or earn a mobility upgrade.", "reward": 250, "objective": "purchase"},
    {"title": "Eyes in the Sky", "brief": "Survive a police scan and lose your heat.", "reward": 500, "objective": "wanted_clear"},
    {"title": "District Reputation", "brief": "Build a reputation with a local faction.", "reward": 700, "objective": "reputation"},
    {"title": "Choose Your Discipline", "brief": "Train one of the six combat disciplines.", "reward": 450, "objective": "train"},
    {"title": "Street-Level Upgrade", "brief": "Purchase another item from a city business.", "reward": 550, "objective": "purchase"},
    {"title": "Know the Neighborhood", "brief": "Meet another city contact.", "reward": 400, "objective": "talk"},
    {"title": "Crew Pressure", "brief": "Defeat another hostile crew wave.", "reward": 850, "objective": "combat"},
    {"title": "A Name in Afterglow", "brief": "Earn standing with a city faction.", "reward": 1200, "objective": "reputation"},
    {"title": "Six Corners of the City", "brief": "Discover three different city districts.", "reward": 900, "objective": "district_visit"},
    {"title": "Ride the Grid", "brief": "Use CITY LINK to cross the city.", "reward": 450, "objective": "transit"},
    {"title": "Take the Wheel", "brief": "Enter and drive a personal vehicle.", "reward": 650, "objective": "vehicle"},
    {"title": "Eyes Above", "brief": "Reach a five-star alert and escape the search.", "reward": 1100, "objective": "wanted_clear"},
    {"title": "A City of Your Own", "brief": "Build standing with a city faction.", "reward": 1500, "objective": "reputation"},
    {"title": "Neighborhood Anchor", "brief": "Help three civilians recover after a street incident.", "reward": 850, "objective": "help"},
    {"title": "Local Legend", "brief": "Attend two live neighborhood events.", "reward": 1000, "objective": "event"},
    {"title": "Harbor After Dark", "brief": "Earn the trust of the Harbor Circuit's local network.", "reward": 1250, "objective": "reputation"},
    {"title": "The Long Way Home", "brief": "Complete another journey behind the wheel.", "reward": 800, "objective": "vehicle"},
    {"title": "Neighborhood Watch", "brief": "Help three residents recover after street trouble.", "reward": 1100, "objective": "help"},
    {"title": "Signal in the Noise", "brief": "Attend two live city gatherings and meet the people shaping them.", "reward": 1400, "objective": "event"},
    {"title": "Six Districts, One City", "brief": "Map three more districts and learn how their communities differ.", "reward": 1600, "objective": "district_visit"},
    {"title": "Afterglow's Last Word", "brief": "Defeat three hostile crew members to settle the district dispute.", "reward": 2200, "objective": "combat"},
    {"title": "Harbor Master", "brief": "Complete a yacht charter or submerged tour for Floodline Marina.", "reward": 1800, "objective": "marina"}
]

var world_root: Node3D
var player: CharacterBody3D
var credits: int = 500
var health: float = 100.0
var max_health: float = 100.0
var experience: int = 0
var level: int = 1
var wanted_heat: float = 0.0
var player_sheltered: bool = false
var wanted_level: int = 0
var inventory: Dictionary = {"clothing": [], "mobility": [], "armor": [], "weapon": [], "vehicle": [], "companion": [], "technology": [], "property": []}
var equipped: Dictionary = {"outfit": "Streetwear", "mobility": "None", "armor": "None", "weapon": "Unarmed"}
var faction_reputation: Dictionary = {"City Services": 0, "Nightlife Circuit": 0, "Tech Collective": 0, "Afterglow Crew": 0, "Underworld Network": 0}
var combat_styles: Dictionary = {"Boxing": 1, "Kung Fu": 0, "Tibetan Flow": 0, "Saber": 0, "Capoeira": 0, "Muay Thai": 0}
var active_style: String = "Boxing"
var mission_index: int = 0
var mission_progress: int = 0
var discovered_districts: Array[String] = []
var district_influence: Dictionary = {
    "Neon Market": 0, "Glassline Financial": 0, "Foundry Row": 0,
    "Harbor Circuit": 0, "Old Quarter": 0, "Skygarden Heights": 0
}
var district_control_rewards: Dictionary = {}
var police_units: Array[CharacterBody3D] = []
var companion: Node3D
var _companion_target: Node3D
var _companion_target_scan_clock: float = 0.0
var police_spawn_clock: float = 0.0
var wanted_decay_clock: float = 0.0
var dispatch_clock: float = 0.0
var law_message_clock: float = 0.0
var dispatch_drones: Array[Node3D] = []
var dispatch_last_known_position: Vector3 = Vector3.ZERO
var last_witness_report_position: Vector3 = Vector3.ZERO
var has_witness_report: bool = false
var transit_rides: int = 0
var vehicle_entries: int = 0
var citizens_helped: int = 0
var events_attended: int = 0
var marina_charters_completed: int = 0
var business_contacts_met: Array[String] = []
var business_contact_visits: Dictionary = {}
var business_income_clock: float = 0.0
var business_income_cycle: int = 0
var business_lifetime_earnings: int = 0
var business_customers_served: Dictionary = {}
var business_live_visitors: Dictionary = {}
var business_gross_sales: Dictionary = {}
var business_counter_revenue: Dictionary = {}
var business_counter_orders: Dictionary = {}
var business_operating_costs: Dictionary = {}
var business_upgrades: Dictionary = {}
var business_employees: Dictionary = {}
var business_training_levels: Dictionary = {}
var business_last_attendance: Dictionary = {}
var business_last_productivity: Dictionary = {}
var business_employee_morale: Dictionary = {}
var business_staff_bonus_levels: Dictionary = {}
var district_market_clock: float = 0.0
var district_market_cycle: int = 0
var district_market_demand: Dictionary = {
    "Neon Market": 1.0, "Glassline Financial": 1.0, "Foundry Row": 1.0,
    "Harbor Circuit": 1.0, "Old Quarter": 1.0, "Skygarden Heights": 1.0
}
var active_contract: Dictionary = {}
var contract_progress: int = 0
var contract_rotation: int = 0
var completed_story_arcs: Array[String] = []
var _rng := RandomNumberGenerator.new()

func initialize(root: Node3D, player_node: CharacterBody3D) -> void:
    world_root = root
    player = player_node
    _rng.randomize()
    _emit("CITY SERVICES ONLINE • 2,000,000 resident identities • districts monitored.")

func _process(delta: float) -> void:
    if not is_instance_valid(player):
        return
    _update_wanted(delta)
    _update_police(delta)
    _update_dispatch_drones(delta)
    _update_mission_auto_progress()
    _update_companion(delta)
    _update_district_market(delta)
    _update_business_income(delta)

func _emit(message: String) -> void:
    state_changed.emit(message)

func _spawn_companion(item_name: String) -> void:
    _companion_target = null
    _companion_target_scan_clock = 0.0
    if is_instance_valid(companion):
        companion.queue_free()
    companion = Node3D.new()
    companion.name = "Player_" + item_name.replace(" ", "_")
    companion.position = player.global_position + Vector3(2.0, 1.0, 2.0)
    var body := MeshInstance3D.new()
    var material := StandardMaterial3D.new()
    material.albedo_color = Color(0.12, 0.72, 0.9) if item_name == "Drone Companion" else Color(0.18, 0.24, 0.32)
    material.metallic = 0.82
    material.emission_enabled = true
    material.emission = Color(0.0, 0.55, 0.95)
    material.emission_energy_multiplier = 1.5
    if item_name == "Drone Companion":
        var orb := SphereMesh.new()
        orb.radius = 0.42
        orb.height = 0.84
        body.mesh = orb
        body.position.y = 0.0
    else:
        var dog := BoxMesh.new()
        dog.size = Vector3(0.7, 0.55, 1.0)
        body.mesh = dog
        body.position.y = 0.45
    body.material_override = material
    companion.add_child(body)
    world_root.add_child(companion)
    _emit(item_name.to_upper() + " DEPLOYED • COMPANION LINK ESTABLISHED.")

func _update_companion(delta: float) -> void:
    if not is_instance_valid(companion) or not is_instance_valid(player):
        return
    var is_drone := companion.name == "Player_Drone_Companion"
    var hover_height := 1.8 if is_drone else 0.0
    var follow_position := player.global_position + player.global_transform.basis.x * 1.8 + Vector3.UP * hover_height
    var target_rotation := player.rotation.y
    if not is_drone:
        _companion_target_scan_clock -= delta
        if _companion_target_scan_clock <= 0.0 or not is_instance_valid(_companion_target) or int(_companion_target.get_meta("health", 0)) <= 0:
            _companion_target_scan_clock = 0.35
            _companion_target = null
            var nearest_distance := 16.0
            for candidate in get_tree().get_nodes_in_group("hostile_enemies"):
                var hostile := candidate as Node3D
                if not is_instance_valid(hostile) or int(hostile.get_meta("health", 0)) <= 0:
                    continue
                var distance := companion.global_position.distance_to(hostile.global_position)
                if distance < nearest_distance:
                    nearest_distance = distance
                    _companion_target = hostile
        if is_instance_valid(_companion_target):
            var retreat_vector := companion.global_position - _companion_target.global_position
            retreat_vector.y = 0.0
            if retreat_vector.length_squared() < 0.01:
                retreat_vector = Vector3.RIGHT
            follow_position = _companion_target.global_position + retreat_vector.normalized() * 2.4 + Vector3.UP * 0.12
            var facing := _companion_target.global_position - companion.global_position
            target_rotation = atan2(-facing.x, -facing.z)
    companion.global_position = companion.global_position.lerp(follow_position, clampf(delta * (3.4 if not is_drone else 2.4), 0.0, 1.0))
    companion.rotation.y = lerp_angle(companion.rotation.y, target_rotation, delta * 3.0)

func set_player_sheltered(is_sheltered: bool) -> void:
    player_sheltered = is_sheltered

func _update_wanted(delta: float) -> void:
    police_spawn_clock += delta
    wanted_decay_clock += delta
    if wanted_heat > 0.0 and wanted_decay_clock >= 3.0:
        wanted_decay_clock = 0.0
        if _nearest_police_distance() > 42.0:
            var decay_rate := 4.2 if player_sheltered else 1.4
            wanted_heat = maxf(0.0, wanted_heat - decay_rate)
            _set_wanted_level()
            if wanted_heat <= 0.0:
                _emit("WANTED STATUS CLEARED • CITY SERVICES LOST YOUR TRAIL.")
                _advance_objective("wanted_clear", 1)
    if mission_index < MISSION_CHAIN.size() and str(MISSION_CHAIN[mission_index].objective) == "wanted_clear" and wanted_level > 0:
        mission_progress = maxi(mission_progress, 1)
    if wanted_level > 0 and police_spawn_clock >= maxf(5.0, 18.0 - float(wanted_level) * 2.5):
        police_spawn_clock = 0.0
        if police_units.size() < wanted_level + 1:
            _spawn_police_unit()

func report_witnessed_crime(report_position: Vector3, severity: float, description: String) -> void:
    last_witness_report_position = report_position
    has_witness_report = true
    dispatch_last_known_position = report_position
    _emit("WITNESS STATEMENT LOGGED • LAST SEEN LOCATION MARKED FOR PATROL.")
    record_crime(severity, description)

func get_district_crime_visibility(district: String) -> float:
    var influence := int(district_influence.get(district, 0))
    if influence >= 40:
        return 1.25
    if influence <= -1:
        return 0.75
    return 1.0

func record_crime(severity: float, description: String) -> void:
    var crime_district := _get_player_district_name()
    var reported_severity := severity * get_district_crime_visibility(crime_district)
    record_district_activity(crime_district, "crime")
    wanted_heat = clampf(wanted_heat + reported_severity, 0.0, 100.0)
    _set_wanted_level()
    _emit("CITY ALERT: " + description + " • HEAT " + str(roundi(wanted_heat)) + "% • WANTED " + str(wanted_level) + " STAR(S).")

func _set_wanted_level() -> void:
    var previous_level := wanted_level
    var next_level := 0
    if wanted_heat >= 75.0:
        next_level = 5
    elif wanted_heat >= 55.0:
        next_level = 4
    elif wanted_heat >= 35.0:
        next_level = 3
    elif wanted_heat >= 18.0:
        next_level = 2
    elif wanted_heat > 0.0:
        next_level = 1
    wanted_level = next_level
    if previous_level != wanted_level:
        wanted_changed.emit(wanted_level, wanted_heat)
        if wanted_level > previous_level:
            var dispatch_lines := {
                1: "DISPATCH: PATROL UNITS NOTIFIED • LOW-PRIORITY RESPONSE.",
                2: "DISPATCH: MULTIPLE UNITS ASSIGNED • STREET CAMERAS TRACKING.",
                3: "DISPATCH: K9 SUPPORT AUTHORIZED • PERIMETER EXPANDING.",
                4: "DISPATCH: AIR SURVEILLANCE AUTHORIZED • DRONE SCAN ACTIVE.",
                5: "DISPATCH: CITYWIDE ALERT • MAXIMUM RESPONSE AUTHORIZED."
            }
            _emit(str(dispatch_lines.get(wanted_level, "DISPATCH: RESPONSE UPDATED.")))

func _update_dispatch_drones(delta: float) -> void:
    dispatch_clock += delta
    var desired_count := mini(maxi(0, wanted_level - 3), 2)
    while dispatch_drones.size() < desired_count:
        _spawn_dispatch_drone()
    while dispatch_drones.size() > desired_count:
        var removed: Node3D = dispatch_drones.pop_back()
        if is_instance_valid(removed):
            removed.queue_free()
    if not is_instance_valid(player):
        return
    for i in range(dispatch_drones.size()):
        var drone := dispatch_drones[i]
        if not is_instance_valid(drone):
            continue
        if drone.global_position.distance_to(player.global_position) < 90.0:
            dispatch_last_known_position = player.global_position
        var phase := dispatch_clock * (0.42 + float(i) * 0.08) + float(i) * PI
        var radius := 13.0 + float(i) * 5.0
        var orbit := Vector3(cos(phase) * radius, 15.0 + sin(phase * 0.7) * 1.5, sin(phase) * radius)
        drone.global_position = drone.global_position.lerp(dispatch_last_known_position + orbit, clampf(delta * 1.8, 0.0, 1.0))
        drone.rotation.y = phase + PI
        drone.rotation.z = sin(phase * 1.4) * 0.06
        var scan_progress := float(drone.get_meta("scan_progress", 0.0))
        var scan_distance := drone.global_position.distance_to(player.global_position)
        if scan_distance <= 26.0:
            scan_progress = minf(3.0, scan_progress + delta)
            if scan_progress >= 2.5 and not bool(drone.get_meta("scan_announced", false)):
                drone.set_meta("scan_announced", true)
                _emit("SURVEILLANCE LOCK • YOUR POSITION IS BEING RELAYED TO PATROL UNITS.")
        elif scan_distance >= 38.0:
            scan_progress = maxf(0.0, scan_progress - delta * 1.8)
            if scan_progress <= 0.0:
                drone.set_meta("scan_announced", false)
        drone.set_meta("scan_progress", scan_progress)
        var scanner := drone.get_node_or_null("Scanner") as MeshInstance3D
        if is_instance_valid(scanner):
            var scanner_material := scanner.material_override as StandardMaterial3D
            if scanner_material != null:
                scanner_material.emission_energy_multiplier = 1.0 + scan_progress * 1.1
    var surveillance_active := false
    for drone in dispatch_drones:
        if is_instance_valid(drone) and bool(drone.get_meta("scan_announced", false)):
            surveillance_active = true
            break
    player.set_meta("surveillance_marked", surveillance_active)

func _spawn_dispatch_drone() -> void:
    if not is_instance_valid(world_root) or not is_instance_valid(player):
        return
    var drone := Node3D.new()
    drone.name = "POLICE_SURVEILLANCE_DRONE_" + str(dispatch_drones.size() + 1)
    drone.position = player.global_position + Vector3(0.0, 15.0, -18.0)
    dispatch_last_known_position = player.global_position
    var body := MeshInstance3D.new()
    var body_mesh := BoxMesh.new()
    body_mesh.size = Vector3(1.2, 0.28, 1.6)
    body.mesh = body_mesh
    var body_material := StandardMaterial3D.new()
    body_material.albedo_color = Color(0.035, 0.07, 0.12)
    body_material.metallic = 0.86
    body_material.emission_enabled = true
    body_material.emission = Color(0.04, 0.48, 1.0)
    body_material.emission_energy_multiplier = 1.6
    body.material_override = body_material
    drone.add_child(body)
    for side_x in [-1.0, 1.0]:
        for side_z in [-1.0, 1.0]:
            var rotor := MeshInstance3D.new()
            var rotor_mesh := CylinderMesh.new()
            rotor_mesh.top_radius = 0.38
            rotor_mesh.bottom_radius = 0.38
            rotor_mesh.height = 0.045
            rotor.mesh = rotor_mesh
            rotor.position = Vector3(side_x * 0.78, 0.12, side_z * 0.72)
            rotor.material_override = body_material
            drone.add_child(rotor)
    var scanner := MeshInstance3D.new()
    var scanner_mesh := SphereMesh.new()
    scanner_mesh.radius = 0.18
    scanner_mesh.height = 0.36
    scanner.mesh = scanner_mesh
    scanner.name = "Scanner"
    scanner.position = Vector3(0.0, -0.2, 0.0)
    var scanner_material := StandardMaterial3D.new()
    scanner_material.albedo_color = Color(1.0, 0.12, 0.16)
    scanner_material.emission_enabled = true
    scanner_material.emission = Color(1.0, 0.02, 0.04)
    scanner_material.emission_energy_multiplier = 2.4
    scanner.material_override = scanner_material
    drone.add_child(scanner)
    world_root.add_child(drone)
    dispatch_drones.append(drone)
    _emit("AIR SUPPORT: SURVEILLANCE DRONE DEPLOYED • ACTIVE SCAN.")

func _spawn_police_unit() -> void:
    if not is_instance_valid(world_root) or not is_instance_valid(player):
        return
    var is_k9 := wanted_level >= 3 and police_units.size() % 2 == 1
    var officer := CharacterBody3D.new()
    officer.name = ("Robotic_K9_" if is_k9 else "Android_Patrol_") + str(police_units.size() + 1)
    var dispatch_origin := last_witness_report_position if has_witness_report else player.global_position
    if not has_witness_report:
        dispatch_last_known_position = player.global_position
    var formation_slot := police_units.size()
    var dispatch_role := _get_dispatch_role(formation_slot, is_k9)
    var staging_radius := 17.0 + float(formation_slot % 3) * 4.0
    var staging_angle := float(formation_slot) * 2.399963 + float(wanted_level) * 0.31
    var staging_offset := Vector3(cos(staging_angle) * staging_radius, 0.0, sin(staging_angle) * staging_radius)
    officer.position = dispatch_origin + staging_offset + Vector3(0.0, 1.0, 0.0)
    var shell := MeshInstance3D.new()
    var mesh: Mesh
    if is_k9:
        var dog_mesh := BoxMesh.new()
        dog_mesh.size = Vector3(0.72, 0.62, 1.05)
        mesh = dog_mesh
        shell.position.y = 0.62
    else:
        var android_mesh := CapsuleMesh.new()
        android_mesh.radius = 0.42
        android_mesh.height = 1.9
        mesh = android_mesh
        shell.position.y = 0.95
    var material := StandardMaterial3D.new()
    material.albedo_color = Color(0.16, 0.48, 0.72)
    material.metallic = 0.75
    material.emission_enabled = true
    material.emission = Color(0.04, 0.42, 0.95)
    material.emission_energy_multiplier = 1.2
    shell.material_override = material
    officer.add_child(shell)
    if is_k9:
        for side in [-1.0, 1.0]:
            for front_back in [-1.0, 1.0]:
                var leg := MeshInstance3D.new()
                var leg_mesh := BoxMesh.new()
                leg_mesh.size = Vector3(0.13, 0.5, 0.14)
                leg.mesh = leg_mesh
                leg.position = Vector3(side * 0.22, 0.22, front_back * 0.32)
                leg.material_override = material
                officer.add_child(leg)
        var head := MeshInstance3D.new()
        var head_mesh := BoxMesh.new()
        head_mesh.size = Vector3(0.48, 0.42, 0.42)
        head.mesh = head_mesh
        head.position = Vector3(0.0, 0.7, -0.58)
        head.material_override = material
        officer.add_child(head)
    var collision := CollisionShape3D.new()
    var shape := CapsuleShape3D.new()
    shape.radius = 0.42 if not is_k9 else 0.38
    shape.height = 1.9 if not is_k9 else 1.0
    collision.shape = shape
    collision.position.y = 0.95 if not is_k9 else 0.55
    officer.add_child(collision)
    officer.set_meta("attack_clock", 0.0)
    officer.set_meta("unit_type", "ROBOTIC K9" if is_k9 else "ANDROID OFFICER")
    officer.set_meta("last_known_player_position", last_witness_report_position if has_witness_report else player.global_position)
    officer.set_meta("search_clock", 0.0)
    officer.set_meta("search_phase", float(formation_slot) * 1.7)
    officer.set_meta("formation_slot", formation_slot)
    officer.set_meta("dispatch_role", dispatch_role)
    officer.set_meta("dispatch_origin", dispatch_origin)
    officer.set_meta("radio_status", "EN ROUTE")
    var dispatch_label := Label3D.new()
    dispatch_label.name = "DispatchStatus"
    dispatch_label.text = dispatch_role + " • EN ROUTE"
    dispatch_label.position = Vector3(0.0, 2.25, 0.0)
    dispatch_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
    dispatch_label.font_size = 30
    dispatch_label.pixel_size = 0.004
    dispatch_label.modulate = Color(0.25, 0.82, 1.0)
    officer.add_child(dispatch_label)
    world_root.add_child(officer)
    police_units.append(officer)
    _emit("DISPATCH: ANDROID PATROL UNIT DEPLOYED.")

func _get_dispatch_role(slot: int, is_k9: bool) -> String:
    if is_k9:
        return "TRACKER"
    match slot % 4:
        0:
            return "INTERCEPTOR"
        1:
            return "LEFT FLANK"
        2:
            return "RIGHT FLANK"
        _:
            return "PERIMETER"

func _update_police(delta: float) -> void:
    var remove_list: Array[CharacterBody3D] = []
    for officer in police_units:
        if not is_instance_valid(officer):
            remove_list.append(officer)
            continue
        if wanted_level <= 0:
            officer.queue_free()
            remove_list.append(officer)
            continue
        var player_offset := player.global_position - officer.global_position
        player_offset.y = 0.0
        var distance := player_offset.length()
        var search_clock := float(officer.get_meta("search_clock", 0.0))
        var search_phase := float(officer.get_meta("search_phase", 0.0))
        var target_position: Vector3 = officer.get_meta("last_known_player_position", player.global_position)
        if distance < 90.0:
            target_position = player.global_position
            # Every unit that reacquires the suspect updates the shared radio
            # position so distant patrols investigate the newest sighting too.
            dispatch_last_known_position = target_position
            officer.set_meta("last_known_player_position", target_position)
            officer.set_meta("search_clock", 0.0)
        else:
            target_position = dispatch_last_known_position
            officer.set_meta("last_known_player_position", target_position)
            search_clock += delta
            officer.set_meta("search_clock", search_clock)
            # Lost-sight behavior: move to the shared last sighting, then sweep a widening search ring.
            var dispatch_role := str(officer.get_meta("dispatch_role", "INTERCEPTOR"))
            var search_rate := 0.48 if dispatch_role == "PERIMETER" else 0.8
            var search_radius := minf(22.0, maxf(3.0, search_clock * search_rate))
            var role_phase := 1.1 if dispatch_role == "LEFT FLANK" else (-1.1 if dispatch_role == "RIGHT FLANK" else 0.0)
            var search_angle := search_phase + search_clock * 0.72 + role_phase
            target_position += Vector3(cos(search_angle) * search_radius, 0.0, sin(search_angle) * search_radius)
        var is_dog := str(officer.get_meta("unit_type", "")) == "ROBOTIC K9"
        if distance < 90.0 and not is_dog and police_units.size() > 1:
            # Patrol officers take staggered positions around the suspect instead of
            # stacking on one point; K9 units remain direct trackers.
            var slot := int(officer.get_meta("formation_slot", 0))
            var formation_angle := float(slot) * TAU / float(maxi(1, police_units.size()))
            # Higher wanted levels widen the containment ring so patrols
            # cover more escape lanes instead of crowding the same approach.
            var containment_radius := minf(3.8, 1.55 + float(wanted_level - 1) * 0.45)
            var flank_offset := Vector3(cos(formation_angle), 0.0, sin(formation_angle)) * containment_radius
            target_position = player.global_position + flank_offset
        var pursuit_offset := target_position - officer.global_position
        pursuit_offset.y = 0.0
        var pursuit_distance := pursuit_offset.length()
        var dispatch_label := officer.get_node_or_null("DispatchStatus") as Label3D
        var radio_status := "SEARCHING LAST SIGHTING" if distance >= 90.0 else ("CONTAINMENT" if pursuit_distance < 8.0 else "PURSUIT")
        officer.set_meta("radio_status", radio_status)
        if is_instance_valid(dispatch_label):
            dispatch_label.text = str(officer.get_meta("dispatch_role", "PATROL")) + " • " + radio_status
            dispatch_label.modulate = Color(1.0, 0.72, 0.22) if distance >= 90.0 else (Color(1.0, 0.25, 0.2) if pursuit_distance < 8.0 else Color(0.25, 0.82, 1.0))
        if pursuit_distance > 1.15:
            var direction := pursuit_offset.normalized()
            var pursuit_speed := 4.0 + float(wanted_level) * 0.55 if is_dog else 2.8 + float(wanted_level) * 0.45
            if distance >= 90.0:
                pursuit_speed *= 0.72
            if not is_dog and bool(player.get_meta("surveillance_marked", false)):
                pursuit_speed *= 1.18
            officer.velocity.x = direction.x * pursuit_speed
            officer.velocity.z = direction.z * pursuit_speed
            officer.rotation.y = atan2(-direction.x, -direction.z)
        else:
            officer.velocity.x = move_toward(officer.velocity.x, 0.0, delta * 5.0)
            officer.velocity.z = move_toward(officer.velocity.z, 0.0, delta * 5.0)
        if not officer.is_on_floor():
            officer.velocity.y -= 18.0 * delta
        else:
            officer.velocity.y = -0.3
        officer.move_and_slide()
        var attack_clock := float(officer.get_meta("attack_clock", 0.0)) + delta
        var strike_range := 2.2 if not is_dog else 2.7
        if distance < strike_range and attack_clock >= (1.4 if not is_dog else 1.1):
            attack_clock = 0.0
            var damage := 4.0 + float(wanted_level) * 1.5
            var attack_source := "ANDROID PATROL"
            if is_dog:
                damage = 6.0 + float(wanted_level) * 2.0
                attack_source = "ROBOTIC K9"
            if bool(player.get("blocking")):
                damage *= 0.35
            apply_damage(damage, attack_source)
        officer.set_meta("attack_clock", attack_clock)
    for officer in remove_list:
        police_units.erase(officer)

func _nearest_police_distance() -> float:
    var nearest := 99999.0
    for officer in police_units:
        if is_instance_valid(officer) and is_instance_valid(player):
            nearest = minf(nearest, officer.global_position.distance_to(player.global_position))
    for drone in dispatch_drones:
        if is_instance_valid(drone) and is_instance_valid(player):
            nearest = minf(nearest, drone.global_position.distance_to(player.global_position))
    return nearest

func apply_damage(amount: float, reason: String) -> void:
    if is_instance_valid(player) and bool(player.call("is_dodging")):
        _emit("CLEAN DODGE • " + reason.to_upper() + " MISSED.")
        return
    var armor_item := str(equipped.get("armor", "None"))
    if armor_item == "Powered Exosuit":
        amount *= 0.65
    elif armor_item == "Gundam-Class Frame":
        amount *= 0.38
    if is_instance_valid(player) and bool(player.get("blocking")):
        amount *= 0.35
        _emit("GUARD UP • INCOMING DAMAGE REDUCED.")
    health = maxf(0.0, health - amount)
    player_damaged.emit(amount, reason)
    if health <= 0.0:
        health = max_health
        credits = maxi(0, credits - 100)
        wanted_heat = maxf(0.0, wanted_heat - 12.0)
        _set_wanted_level()
        if is_instance_valid(player):
            player.global_position = Vector3(0.0, 1.0, 12.0)
            player.velocity = Vector3.ZERO
        _emit("YOU WERE DOWNED • RECOVERED AT THE CLINIC • -100 CREDITS.")

func heal(amount: float) -> void:
    health = minf(max_health, health + amount)
    _emit("MEDICAL SERVICE • HEALTH " + str(roundi(health)) + "%.")

func purchase_medical_treatment() -> bool:
    if health >= max_health:
        _emit("CLINIC CHECK • NO TREATMENT NEEDED.")
        return false
    if not spend_credits(40, "CLINIC TREATMENT"):
        return false
    heal(65.0)
    _advance_contract("business")
    return true

func settle_bail() -> bool:
    if wanted_level <= 0:
        _emit("CORRECTIONAL BOOKING • NO ACTIVE WARRANTS • BAIL NOT REQUIRED.")
        return false
    var bail_cost := 250 + wanted_level * 150
    if not spend_credits(bail_cost, "CORRECTIONAL BAIL PAYMENT"):
        return false
    wanted_heat = 0.0
    _set_wanted_level()
    _emit("BAIL ACCEPTED • WARRANT STATUS CLEARED • YOU ARE FREE TO LEAVE.")
    return true

func spend_credits(amount: int, reason: String = "") -> bool:
    if amount <= 0 or credits < amount:
        _emit("INSUFFICIENT CREDITS • NEED " + str(amount) + ".")
        return false
    credits -= amount
    _emit(reason + " • -" + str(amount) + " CREDITS • BALANCE " + str(credits))
    return true

func add_credits(amount: int, reason: String = "") -> void:
    credits = maxi(0, credits + amount)
    if amount > 0:
        _advance_objective("earn", 1)
    _emit((reason + " • " if not reason.is_empty() else "") + "CREDITS " + str(credits) + ".")

func get_faction_discount(category: String) -> float:
    if category == "clothing" and int(faction_reputation.get("Nightlife Circuit", 0)) >= 25:
        return 0.10
    if category in ["technology", "mobility"] and int(faction_reputation.get("Tech Collective", 0)) >= 25:
        return 0.12
    if category in ["weapon", "vehicle"] and int(faction_reputation.get("Afterglow Crew", 0)) >= 25:
        return 0.10
    if category == "armor" and int(faction_reputation.get("City Services", 0)) >= 25:
        return 0.08
    if category == "property" and int(faction_reputation.get("Underworld Network", 0)) >= 25:
        return 0.15
    return 0.0

func get_item_price(item_name: String) -> int:
    if not SHOP_ITEMS.has(item_name):
        return 0
    var item: Dictionary = SHOP_ITEMS[item_name]
    var base_price := int(item.price)
    var discount := get_faction_discount(str(item.type))
    return maxi(1, floori(float(base_price) * (1.0 - discount)))

func get_faction_tier(faction: String) -> String:
    var score := int(faction_reputation.get(faction, 0))
    if score <= -25:
        return "HOSTILE"
    if score < 10:
        return "UNKNOWN"
    if score < 25:
        return "KNOWN"
    if score < 60:
        return "RESPECTED"
    return "ALLIED"

func get_shop_item(item_name: String) -> Dictionary:
    var item: Dictionary = SHOP_ITEMS.get(item_name, {}).duplicate(true)
    if not item.is_empty():
        var category := str(item.type)
        var base_price := int(SHOP_ITEMS[item_name].price)
        var price := get_item_price(item_name)
        var owned: Array = inventory.get(category, [])
        item["price"] = price
        item["base_price"] = base_price
        item["discount_percent"] = roundi((1.0 - float(price) / maxf(float(base_price), 1.0)) * 100.0)
        item["owned"] = owned.has(item_name)
        item["affordable"] = credits >= price
        item["can_purchase"] = credits >= price and not owned.has(item_name)
        item["purchase_status"] = "OWNED" if owned.has(item_name) else ("AVAILABLE" if credits >= price else "NEED " + str(price - credits) + " MORE CREDITS")
    return item

func purchase(item_name: String) -> bool:
    if not SHOP_ITEMS.has(item_name):
        _emit("ITEM NOT FOUND IN CATALOG.")
        return false
    var item: Dictionary = SHOP_ITEMS[item_name]
    var price := get_item_price(item_name)
    if credits < price:
        _emit("NOT ENOUGH CREDITS • " + item_name + " COSTS " + str(price) + ".")
        return false
    var category := str(item.type)
    var owned: Array = inventory.get(category, [])
    if owned.has(item_name):
        _emit("ALREADY OWNED • " + item_name + ".")
        return false
    credits -= price
    owned.append(item_name)
    inventory[category] = owned
    if category == "clothing":
        equipped["outfit"] = item_name
        if is_instance_valid(player):
            player.set_meta("outfit_item", item_name)
    elif category in ["mobility", "armor", "weapon"]:
        equipped[category] = item_name
    if is_instance_valid(player):
        if category == "mobility":
            player.set_meta("mobility_item", item_name)
        elif category == "armor":
            player.set_meta("armor_item", item_name)
        elif category == "weapon":
            player.set_meta("weapon_item", item_name)
        if category == "companion":
            _spawn_companion(item_name)
        if item_name == "Black Market Access":
            _emit("UNDERWORLD NETWORK UNLOCKED • A NEW CONTACT HAS BEEN ADDED TO YOUR MAP.")
    _advance_objective("purchase", 1)
    _advance_contract("business")
    add_experience(20)
    _emit("PURCHASE COMPLETE • " + item_name + " ADDED TO INVENTORY • BALANCE " + str(credits) + ".")
    return true

func _update_business_income(delta: float) -> void:
    if delta <= 0.0:
        return
    if get_business_income_rate() <= 0:
        business_income_clock = 0.0
        return
    business_income_clock += delta
    while business_income_clock >= 180.0:
        business_income_clock -= 180.0
        business_income_cycle += 1
        var payout_total := 0
        var settlement_lines: Array[String] = []
        for business_name in ["Night Market Stall", "Skyline Noodle Bar", "Floodline Marina"]:
            var net_profit := get_business_projected_income(business_name)
            if net_profit <= 0:
                continue
            var customers := get_business_foot_traffic(business_name)
            var staff := clampi(int(business_employees.get(business_name, 0)), 0, 3)
            var attendance := get_business_attendance_rate(business_name)
            var productivity := get_business_productivity_multiplier(business_name)
            business_last_attendance[business_name] = attendance
            business_last_productivity[business_name] = productivity
            var payroll := staff * 20
            var vip_customers := get_business_vip_customers(business_name)
            var vip_sales := get_business_vip_revenue(business_name)
            var counter_revenue := int(business_counter_revenue.get(business_name, 0))
            var gross_sales := net_profit + payroll + counter_revenue
            var robbery_loss := 0
            if _business_robbery_occurs(business_name, business_income_cycle):
                robbery_loss = mini(net_profit, maxi(10, int(round(float(net_profit) * 0.35))))
                business_robbery_incidents[business_name] = int(business_robbery_incidents.get(business_name, 0)) + 1
                business_robbery_losses[business_name] = int(business_robbery_losses.get(business_name, 0)) + robbery_loss
                _emit("BUSINESS ROBBERY • " + business_name.to_upper() + " LOST " + str(robbery_loss) + " CREDITS • SECURITY LEVEL " + str(get_business_security_level(business_name)) + ".")
            var collected_profit := maxi(0, net_profit + counter_revenue - robbery_loss)
            business_counter_revenue[business_name] = 0
            payout_total += collected_profit
            business_vip_visits[business_name] = int(business_vip_visits.get(business_name, 0)) + vip_customers
            business_vip_revenue[business_name] = int(business_vip_revenue.get(business_name, 0)) + vip_sales
            business_customers_served[business_name] = int(business_customers_served.get(business_name, 0)) + customers
            business_gross_sales[business_name] = int(business_gross_sales.get(business_name, 0)) + gross_sales
            business_operating_costs[business_name] = int(business_operating_costs.get(business_name, 0)) + payroll
            settlement_lines.append(business_name + ": " + str(customers) + " customers • VIP " + str(vip_customers) + " / +" + str(vip_sales) + " • SALES " + str(gross_sales) + " • PAYROLL " + str(payroll) + " • SECURITY " + str(get_business_security_level(business_name)) + "/3 • THEFT " + str(robbery_loss) + " • NET " + str(collected_profit))
        business_lifetime_earnings += payout_total
        if payout_total > 0:
            add_credits(payout_total, "OWNED BUSINESS REVENUE")
        _emit("BUSINESS CUSTOMER SETTLEMENT • CYCLE " + str(business_income_cycle) + " • " + " | ".join(settlement_lines))
        _emit("BUSINESS PAYOUT • +" + str(payout_total) + " CREDITS • CYCLE " + str(business_income_cycle) + ".")


func get_business_counter_catalog(business_name: String) -> Array:
    match business_name:
        "Night Market Stall":
            return [
                {"id": "street_bowl", "name": "NEON STREET BOWL", "price": 30},
                {"id": "market_feast", "name": "NIGHT MARKET FEAST", "price": 55},
                {"id": "energy_drink", "name": "CYBER ENERGY DRINK", "price": 20}
            ]
        "Skyline Noodle Bar":
            return [
                {"id": "signature_ramen", "name": "SIGNATURE RAMEN", "price": 65},
                {"id": "skyline_omakase", "name": "SKYLINE OMAKASE", "price": 110},
                {"id": "recovery_tea", "name": "RECOVERY TEA", "price": 25}
            ]
        "Floodline Marina":
            return [
                {"id": "dock_service", "name": "DOCK SERVICE", "price": 120},
                {"id": "yacht_charter", "name": "YACHT CHARTER", "price": 260},
                {"id": "submersible_tour", "name": "SUBMERSIBLE TOUR", "price": 340}
            ]
    return []


func get_business_counter_price(business_name: String, service_id: String = "") -> int:
    var catalog := get_business_counter_catalog(business_name)
    if catalog.is_empty():
        return 0
    var chosen_id := service_id if not service_id.is_empty() else str(catalog[0]["id"])
    for service in catalog:
        if str(service["id"]) == chosen_id:
            return int(service["price"])
    return 0


func purchase_business_counter_service(business_name: String, service_id: String = "") -> bool:
    var owned: Array = inventory.get("property", [])
    if business_name not in ["Night Market Stall", "Skyline Noodle Bar", "Floodline Marina"] or not owned.has(business_name):
        _emit("BUSINESS COUNTER • THIS SERVICE IS NOT AVAILABLE.")
        return false
    var catalog := get_business_counter_catalog(business_name)
    var chosen: Dictionary = {}
    var chosen_id := service_id if not service_id.is_empty() else str(catalog[0]["id"])
    for service in catalog:
        if str(service["id"]) == chosen_id:
            chosen = service
            break
    if chosen.is_empty():
        _emit("BUSINESS COUNTER • UNKNOWN SERVICE.")
        return false
    var price := int(chosen["price"])
    if not spend_credits(price, business_name.to_upper() + " • " + str(chosen["name"])):
        return false
    business_counter_revenue[business_name] = int(business_counter_revenue.get(business_name, 0)) + price
    business_counter_orders[business_name] = int(business_counter_orders.get(business_name, 0)) + 1
    business_customers_served[business_name] = int(business_customers_served.get(business_name, 0)) + 1
    _advance_contract("business")
    _emit("SERVICE COMPLETE • " + business_name.to_upper() + " • " + str(chosen["name"]) + " • " + str(price) + " CREDITS • SALES RECORDED • SERVICE RATING " + str(get_business_service_rating(business_name)) + "/100.")
    return true


func get_business_district(business_name: String) -> String:
    match business_name:
        "Night Market Stall":
            return "Neon Market"
        "Skyline Noodle Bar":
            return "Skygarden Heights"
        "Floodline Marina":
            return "Harbor Circuit"
    return ""

func _update_district_market(delta: float) -> void:
    if delta <= 0.0:
        return
    district_market_clock += delta
    if district_market_clock < 60.0:
        return
    district_market_clock = fposmod(district_market_clock, 60.0)
    district_market_cycle += 1
    var districts: Array[String] = [
        "Neon Market", "Glassline Financial", "Foundry Row",
        "Harbor Circuit", "Old Quarter", "Skygarden Heights"
    ]
    for index in range(districts.size()):
        var district := districts[index]
        var influence := clampf(float(district_influence.get(district, 0)), -100.0, 100.0)
        var cycle_wave := sin(float(district_market_cycle) * 0.71 + float(index) * 1.17)
        var local_demand := 1.0 + cycle_wave * 0.12 + influence / 1000.0
        district_market_demand[district] = clampf(local_demand, 0.75, 1.30)
    var owned: Array = inventory.get("property", [])
    if owned.has("Night Market Stall") or owned.has("Skyline Noodle Bar"):
        _emit("NEIGHBORHOOD MARKET SHIFT • " + str(district_market_cycle) + " • " + get_district_economy_text())

func get_district_economy_text() -> String:
    var lines: Array[String] = []
    for district in ["Neon Market", "Glassline Financial", "Foundry Row", "Harbor Circuit", "Old Quarter", "Skygarden Heights"]:
        var demand := float(district_market_demand.get(district, 1.0))
        var label := "SURGING" if demand >= 1.16 else ("BUSY" if demand >= 1.05 else ("QUIET" if demand <= 0.88 else "STEADY"))
        lines.append(district + ": " + label + " (" + str(snappedf(demand * 100.0, 1.0)) + "%)")
    return "\n".join(lines)

func get_business_demand_multiplier(business_name: String) -> float:
    var district := get_business_district(business_name)
    if district.is_empty():
        return 1.0
    var influence := clampi(int(district_influence.get(district, 0)), -100, 100)
    var territory_modifier := 1.0 + float(influence) / 250.0
    var market_modifier := float(district_market_demand.get(district, 1.0))
    return clampf(territory_modifier * market_modifier, 0.55, 1.55)

func get_business_vip_customers(business_name: String) -> int:
    var rating := get_business_service_rating(business_name)
    if rating < 75:
        return 0
    if rating >= 90:
        return 3
    return 1


func get_business_vip_spend(business_name: String) -> int:
    if business_name == "Night Market Stall":
        return 65
    if business_name == "Skyline Noodle Bar":
        return 120
    if business_name == "Floodline Marina":
        return 240
    return 0


func get_business_vip_revenue(business_name: String) -> int:
    return get_business_vip_customers(business_name) * get_business_vip_spend(business_name)


func get_business_security_level(business_name: String) -> int:
    if business_name not in ["Night Market Stall", "Skyline Noodle Bar", "Floodline Marina"]:
        return 0
    return clampi(int(business_security_levels.get(business_name, 0)), 0, 3)


func upgrade_business_security(business_name: String) -> bool:
    var owned: Array = inventory.get("property", [])
    if not owned.has(business_name) or business_name not in ["Night Market Stall", "Skyline Noodle Bar", "Floodline Marina"]:
        _emit("SECURITY UPGRADE FAILED • BUSINESS NOT OWNED.")
        return false
    var current := get_business_security_level(business_name)
    if current >= 3:
        _emit("SECURITY MAXIMUM REACHED • " + business_name.to_upper() + ".")
        return false
    var price := 650 + current * 850
    if business_name == "Skyline Noodle Bar":
        price += 250
    elif business_name == "Floodline Marina":
        price += 500
    if not spend_credits(price, "BUSINESS SECURITY UPGRADE"):
        return false
    business_security_levels[business_name] = current + 1
    _emit("SECURITY UPGRADED • " + business_name.to_upper() + " • LEVEL " + str(current + 1) + "/3.")
    return true


func get_business_robbery_risk(business_name: String) -> int:
    var owned: Array = inventory.get("property", [])
    if not owned.has(business_name) or business_name not in ["Night Market Stall", "Skyline Noodle Bar", "Floodline Marina"]:
        return 0
    var demand := get_business_demand_multiplier(business_name)
    var risk := 24 + roundi(maxf(0.0, demand - 1.0) * 18.0) - get_business_security_level(business_name) * 7
    return clampi(risk, 2, 35)


func _business_robbery_occurs(business_name: String, cycle: int) -> bool:
    var risk := get_business_robbery_risk(business_name)
    var roll := posmod(absi(hash(business_name) + cycle * 37), 100)
    return roll < risk


func get_business_projected_income(business_name: String) -> int:
    var owned_properties: Array = inventory.get("property", [])
    if not owned_properties.has(business_name) or business_name not in ["Night Market Stall", "Skyline Noodle Bar", "Floodline Marina"]:
        return 0
    var base_income := 90 if business_name == "Night Market Stall" else (190 if business_name == "Skyline Noodle Bar" else 260)
    var upgrades := clampi(int(business_upgrades.get(business_name, 0)), 0, 3)
    var employees := clampi(int(business_employees.get(business_name, 0)), 0, 3)
    var improved_income := float(base_income) * (1.0 + float(upgrades) * 0.35 + float(employees) * 0.40)
    var net_income := (improved_income - float(employees * 20)) * get_business_demand_multiplier(business_name)
    var operating_revenue := net_income + float(get_business_vip_revenue(business_name))
    return maxi(0, roundi(operating_revenue * get_business_attendance_rate(business_name) / 100.0 * get_business_productivity_multiplier(business_name)))

func get_business_attendance_rate(business_name: String) -> int:
    var owned: Array = inventory.get("property", [])
    if not owned.has(business_name) or business_name not in ["Night Market Stall", "Skyline Noodle Bar", "Floodline Marina"]:
        return 0
    var staff := clampi(int(business_employees.get(business_name, 0)), 0, 3)
    if staff == 0:
        return 100
    var training := clampi(int(business_training_levels.get(business_name, 0)), 0, 3)
    var morale := get_business_employee_morale(business_name)
    return clampi(72 + staff * 4 + training * 3 + int(round(float(morale - 70) * 0.2)), 0, 99)


func get_business_productivity_multiplier(business_name: String) -> float:
    var owned: Array = inventory.get("property", [])
    if not owned.has(business_name) or business_name not in ["Night Market Stall", "Skyline Noodle Bar", "Floodline Marina"]:
        return 0.0
    var staff := clampi(int(business_employees.get(business_name, 0)), 0, 3)
    if staff == 0:
        return 1.0
    var training := clampi(int(business_training_levels.get(business_name, 0)), 0, 3)
    var morale := get_business_employee_morale(business_name)
    var bonus_level := clampi(int(business_staff_bonus_levels.get(business_name, 0)), 0, 3)
    var morale_factor := 1.0 + float(morale - 70) / 500.0
    return snappedf(clampf((0.85 + float(staff) * 0.04 + float(training) * 0.03 + float(bonus_level) * 0.02) * morale_factor, 0.5, 1.12), 0.01)


func get_business_employee_roster(business_name: String) -> Array[String]:
    var roster: Array[String] = []
    var owned: Array = inventory.get("property", [])
    if not owned.has(business_name) or business_name not in ["Night Market Stall", "Skyline Noodle Bar", "Floodline Marina"]:
        return roster
    var roles: Array[String] = ["MANAGER", "CUSTOMER SERVICE", "OPERATIONS"]
    var shifts: Array[String] = ["DAY", "EVENING", "NIGHT"]
    var staff_count := clampi(int(business_employees.get(business_name, 0)), 0, 3)
    for index in range(staff_count):
        roster.append("EMPLOYEE " + str(index + 1) + " • " + roles[index] + " • " + shifts[index] + " SHIFT")
    return roster


func get_business_active_shift() -> String:
    var shift_position := fposmod(business_income_clock, 180.0) / 60.0
    if shift_position < 1.0:
        return "DAY"
    if shift_position < 2.0:
        return "EVENING"
    return "NIGHT"


func update_business_live_visitors(visitor_counts: Dictionary) -> void:
    for business_name in ["Night Market Stall", "Skyline Noodle Bar", "Floodline Marina"]:
        var owned: Array = inventory.get("property", [])
        business_live_visitors[business_name] = clampi(int(visitor_counts.get(business_name, 0)), 0, 200) if owned.has(business_name) else 0


func get_business_foot_traffic(business_name: String) -> int:
    var owned: Array = inventory.get("property", [])
    if not owned.has(business_name) or business_name not in ["Night Market Stall", "Skyline Noodle Bar", "Floodline Marina"]:
        return 0
    var base_visitors := 36 if business_name == "Night Market Stall" else (52 if business_name == "Skyline Noodle Bar" else 28)
    var demand := get_business_demand_multiplier(business_name)
    var service_factor := 0.65 + float(get_business_service_rating(business_name)) / 200.0
    return maxi(0, roundi(float(base_visitors) * demand * service_factor))


func get_business_service_rating(business_name: String) -> int:
    var owned: Array = inventory.get("property", [])
    if not owned.has(business_name) or business_name not in ["Night Market Stall", "Skyline Noodle Bar", "Floodline Marina"]:
        return 0
    var upgrades := clampi(int(business_upgrades.get(business_name, 0)), 0, 3)
    var employees := clampi(int(business_employees.get(business_name, 0)), 0, 3)
    var demand := get_business_demand_multiplier(business_name)
    var training := clampi(int(business_training_levels.get(business_name, 0)), 0, 3)
    var rating := 55 + upgrades * 7 + employees * 6 + training * 5 + roundi((demand - 1.0) * 30.0)
    return clampi(rating, 25, 100)


func get_business_service_tier(rating: int) -> String:
    if rating >= 90:
        return "PREMIUM"
    if rating >= 75:
        return "POPULAR"
    if rating >= 55:
        return "STEADY"
    return "NEEDS ATTENTION"


func get_business_income_rate() -> int:
    var income := 0
    for business_name in ["Night Market Stall", "Skyline Noodle Bar", "Floodline Marina"]:
        income += get_business_projected_income(business_name)
    return income

func get_business_payout_seconds_remaining() -> int:
    if get_business_income_rate() <= 0:
        return -1
    return ceili(maxf(0.0, 180.0 - business_income_clock))

func _get_business_total_metric(values: Dictionary) -> int:
    var total := 0
    for value in values.values():
        total += int(value)
    return total


func get_business_portfolio_text() -> String:
    var owned: Array = inventory.get("property", [])
    var lines: Array[String] = ["CITY BUSINESS PORTFOLIO • PAYOUT EVERY 3 MINUTES"]
    var found := false
    for business_name in ["Night Market Stall", "Skyline Noodle Bar", "Floodline Marina"]:
        if not owned.has(business_name):
            continue
        found = true
        var district := get_business_district(business_name)
        var level_now := clampi(int(business_upgrades.get(business_name, 0)), 0, 3)
        var staff_now := clampi(int(business_employees.get(business_name, 0)), 0, 3)
        var demand := snappedf(get_business_demand_multiplier(business_name) * 100.0, 1.0)
        var service_rating := get_business_service_rating(business_name)
        var service_tier := get_business_service_tier(service_rating)
        var foot_traffic := get_business_foot_traffic(business_name)
        var roster := get_business_employee_roster(business_name)
        var roster_text := "NO STAFF" if roster.is_empty() else " | ".join(roster)
        lines.append(business_name.to_upper() + " • " + district.to_upper() + " • UPGRADE " + str(level_now) + "/3 • STAFF " + str(staff_now) + "/3 • SERVICE " + service_tier + " " + str(service_rating) + "/100 • DEMAND " + str(demand) + "% • EST. " + str(foot_traffic) + " CUSTOMERS / CYCLE • " + str(get_business_projected_income(business_name)) + " CREDITS / CYCLE")
        lines.append("LIVE WALK-IN VISITORS: " + str(int(business_live_visitors.get(business_name, 0))) + " • ESTIMATED CYCLE TRAFFIC: " + str(foot_traffic))
        var counter_menu: Array[String] = []
        for counter_service in get_business_counter_catalog(business_name):
            counter_menu.append(str(counter_service["name"]) + " " + str(counter_service["price"]) + " CR")
        lines.append("COUNTER MENU: " + " • ".join(counter_menu))
        lines.append("PLAYER COUNTER ORDERS: " + str(int(business_counter_orders.get(business_name, 0))) + " • PENDING COUNTER SALES: " + str(int(business_counter_revenue.get(business_name, 0))) + " CREDITS • SIGNATURE ORDER: " + str(get_business_counter_price(business_name)) + " CREDITS")
        lines.append("ACTIVE SHIFT: " + get_business_active_shift() + " • TEAM: " + roster_text + " • ATTENDANCE " + str(get_business_attendance_rate(business_name)) + "% • PRODUCTIVITY " + str(snappedf(get_business_productivity_multiplier(business_name) * 100.0, 1.0)) + "%")
        lines.append("STAFF MORALE: " + str(get_business_employee_morale(business_name)) + "/100 • BONUS PROGRAM " + str(int(business_staff_bonus_levels.get(business_name, 0))) + "/3")
        lines.append("LAST SETTLEMENT: ATTENDANCE " + str(int(business_last_attendance.get(business_name, get_business_attendance_rate(business_name)))) + "% • PRODUCTIVITY " + str(snappedf(float(business_last_productivity.get(business_name, get_business_productivity_multiplier(business_name))) * 100.0, 1.0)) + "%")
        lines.append("SECURITY: " + str(get_business_security_level(business_name)) + "/3 • ROBBERY RISK: " + str(get_business_robbery_risk(business_name)) + "% • INCIDENTS: " + str(int(business_robbery_incidents.get(business_name, 0))) + " • LOSSES: " + str(int(business_robbery_losses.get(business_name, 0))) + " CREDITS")
    if not found:
        lines.append("NO BUSINESSES OWNED • VISIT THE TECH STORE AND BROWSE PROPERTY STOCK.")
    lines.append("TOTAL PROJECTED PAYOUT: " + str(get_business_income_rate()) + " CREDITS / CYCLE")
    lines.append("LIFETIME BUSINESS EARNINGS: " + str(business_lifetime_earnings) + " CREDITS")
    lines.append("CUSTOMERS SERVED: " + str(_get_business_total_metric(business_customers_served)) + " • GROSS SALES: " + str(_get_business_total_metric(business_gross_sales)) + " • PAYROLL: " + str(_get_business_total_metric(business_operating_costs)))
    lines.append("VIP VISITS: " + str(_get_business_total_metric(business_vip_visits)) + " • VIP SALES: " + str(_get_business_total_metric(business_vip_revenue)) + " CREDITS")
    var seconds_remaining := get_business_payout_seconds_remaining()
    if seconds_remaining >= 0:
        lines.append("NEXT PAYOUT IN: " + str(seconds_remaining / 60) + "M " + str(seconds_remaining % 60) + "S")
    return "\n".join(lines)

func upgrade_business(business_name: String) -> bool:
    var owned: Array = inventory.get("property", [])
    if not owned.has(business_name) or business_name not in ["Night Market Stall", "Skyline Noodle Bar", "Floodline Marina"]:
        _emit("BUSINESS UPGRADE FAILED • YOU DO NOT OWN THAT BUSINESS.")
        return false
    var current_level := clampi(int(business_upgrades.get(business_name, 0)), 0, 3)
    if current_level >= 3:
        _emit("BUSINESS FULLY UPGRADED • " + business_name.to_upper() + ".")
        return false
    var price := 800 + current_level * 700 if business_name == "Night Market Stall" else (1500 + current_level * 1200 if business_name == "Skyline Noodle Bar" else 2200 + current_level * 1600)
    if not spend_credits(price, "BUSINESS UPGRADE"):
        return false
    business_upgrades[business_name] = current_level + 1
    _emit("BUSINESS UPGRADED • " + business_name.to_upper() + " • LEVEL " + str(current_level + 1) + " • PAYOUT RATE " + str(get_business_income_rate()) + ".")
    _advance_contract("business")
    return true

func hire_business_employee(business_name: String) -> bool:
    var owned: Array = inventory.get("property", [])
    if not owned.has(business_name) or business_name not in ["Night Market Stall", "Skyline Noodle Bar", "Floodline Marina"]:
        _emit("HIRING FAILED • YOU DO NOT OWN THAT BUSINESS.")
        return false
    var current_staff := clampi(int(business_employees.get(business_name, 0)), 0, 3)
    if current_staff >= 3:
        _emit("STAFF LIMIT REACHED • " + business_name.to_upper() + ".")
        return false
    var price := 450 + current_staff * 250
    if not spend_credits(price, "BUSINESS STAFF HIRING"):
        return false
    business_employees[business_name] = current_staff + 1
    _emit("EMPLOYEE HIRED • " + business_name.to_upper() + " • STAFF " + str(current_staff + 1) + "/3 • PAYROLL 20 CREDITS PER CYCLE.")
    _advance_contract("business")
    return true

func fire_business_employee(business_name: String) -> bool:
    var owned: Array = inventory.get("property", [])
    if not owned.has(business_name) or business_name not in ["Night Market Stall", "Skyline Noodle Bar", "Floodline Marina"]:
        _emit("STAFF CHANGE FAILED • BUSINESS NOT OWNED.")
        return false
    var current_staff := clampi(int(business_employees.get(business_name, 0)), 0, 3)
    if current_staff <= 0:
        _emit("NO EMPLOYEES TO RELEASE • " + business_name.to_upper() + ".")
        return false
    business_employees[business_name] = current_staff - 1
    if current_staff == 1:
        business_employee_morale[business_name] = 100
    _emit("EMPLOYEE RELEASED • " + business_name.to_upper() + " • STAFF " + str(current_staff - 1) + "/3 • PAYROLL REDUCED.")
    return true


func get_business_employee_morale(business_name: String) -> int:
    var owned: Array = inventory.get("property", [])
    if not owned.has(business_name) or business_name not in ["Night Market Stall", "Skyline Noodle Bar", "Floodline Marina"]:
        return 0
    if int(business_employees.get(business_name, 0)) <= 0:
        return 100
    return clampi(int(business_employee_morale.get(business_name, 70)), 0, 100)


func award_business_staff_bonus(business_name: String) -> bool:
    var owned: Array = inventory.get("property", [])
    if not owned.has(business_name) or business_name not in ["Night Market Stall", "Skyline Noodle Bar", "Floodline Marina"]:
        _emit("STAFF BONUS FAILED • BUSINESS NOT OWNED.")
        return false
    if int(business_employees.get(business_name, 0)) <= 0:
        _emit("STAFF BONUS FAILED • HIRE EMPLOYEES FIRST.")
        return false
    var level_now := clampi(int(business_staff_bonus_levels.get(business_name, 0)), 0, 3)
    if level_now >= 3:
        _emit("STAFF BONUS PROGRAM MAXIMUM REACHED • " + business_name.to_upper() + ".")
        return false
    var cost := 250 + level_now * 300
    if not spend_credits(cost, "BUSINESS STAFF BONUS"):
        return false
    business_staff_bonus_levels[business_name] = level_now + 1
    business_employee_morale[business_name] = mini(100, get_business_employee_morale(business_name) + 10)
    _emit("STAFF BONUS PAID • " + business_name.to_upper() + " • MORALE " + str(get_business_employee_morale(business_name)) + "/100 • BONUS PROGRAM " + str(level_now + 1) + "/3.")
    return true


func train_business_employees(business_name: String) -> bool:
    var owned: Array = inventory.get("property", [])
    if not owned.has(business_name) or business_name not in ["Night Market Stall", "Skyline Noodle Bar", "Floodline Marina"]:
        _emit("STAFF TRAINING FAILED • BUSINESS NOT OWNED.")
        return false
    if int(business_employees.get(business_name, 0)) <= 0:
        _emit("STAFF TRAINING FAILED • HIRE EMPLOYEES FIRST.")
        return false
    var current_level := clampi(int(business_training_levels.get(business_name, 0)), 0, 3)
    if current_level >= 3:
        _emit("STAFF TRAINING MAXIMUM REACHED • " + business_name.to_upper() + ".")
        return false
    var price := 500 + current_level * 650
    if not spend_credits(price, "BUSINESS STAFF TRAINING"):
        return false
    business_training_levels[business_name] = current_level + 1
    _emit("STAFF TRAINING COMPLETE • " + business_name.to_upper() + " • CERTIFICATION " + str(current_level + 1) + "/3 • SERVICE RATING +" + str(5 * (current_level + 1)) + ".")
    return true

func add_experience(amount: int) -> void:
    experience += maxi(0, amount)
    var required := level * 100
    while experience >= required:
        experience -= required
        level += 1
        required = level * 100
        _emit("LEVEL UP • LEVEL " + str(level) + " • MAX HEALTH INCREASED.")
        max_health += 5.0
        health = max_health

func meet_business_contact(location: String) -> bool:
    var contacts := {
        "clothing": {"name": "Mira", "role": "STYLE CONSULTANT", "line": "I can tune your look to the district. The right fit opens doors."},
        "tech": {"name": "Kade", "role": "SYSTEMS TECH", "line": "Keep your firmware clean. The city's public terminals are never really private."},
        "clinic": {"name": "Dr. Sato", "role": "MEDIC", "line": "Street injuries tell a story. Get patched up before the next chapter."},
        "black_market": {"name": "Vex", "role": "MARKET BROKER", "line": "Everything has a price. Information is usually the most expensive."},
        "dojo": {"name": "Rin", "role": "DOJO INSTRUCTOR", "line": "Technique beats panic. Train until your instincts do the thinking."}
    }
    if not contacts.has(location):
        return false
    var visit_count := int(business_contact_visits.get(location, 0)) + 1
    business_contact_visits[location] = visit_count
    if business_contacts_met.has(location):
        var return_lines := [
            "GOOD TO SEE YOU AGAIN. KEEP YOUR HEAD UP OUT THERE.",
            "You're becoming a regular. I've got my eye out for opportunities.",
            "We've crossed paths enough to know we can talk straight. Stay sharp."
        ]
        var return_line := str(return_lines[mini(visit_count - 2, return_lines.size() - 1)])
        _emit(str(contacts[location].name) + " • " + return_line + " • VISIT " + str(visit_count) + ".")
        return false
    business_contacts_met.append(location)
    _advance_objective("talk", 1)
    _advance_contract("business")
    add_credits(30, "CONTACT INTRODUCTION")
    add_experience(20)
    _emit(str(contacts[location].name) + " • " + str(contacts[location].line) + " • CONTACT SAVED.")
    return true

func train_style(style_name: String) -> bool:
    if not combat_styles.has(style_name):
        return false
    combat_styles[style_name] = int(combat_styles[style_name]) + 1
    active_style = style_name
    _advance_objective("train", 1)
    _advance_contract("business")
    add_experience(35)
    _emit("STYLE TRAINED • " + style_name.to_upper() + " RANK " + str(combat_styles[style_name]) + ".")
    return true

func get_attack_multiplier() -> float:
    var rank := int(combat_styles.get(active_style, 0))
    var bonus := 1.0 + float(rank) * 0.12
    if str(equipped.get("weapon", "Unarmed")) == "Pulse Saber":
        bonus *= 1.35
    return bonus

func use_style_move() -> void:
    var bonus := get_attack_multiplier()
    add_experience(5)
    _emit(active_style.to_upper() + " TECHNIQUE • DAMAGE BONUS " + str(snappedf(bonus, 0.1)) + "X.")

func _get_player_district_name() -> String:
    if not is_instance_valid(player):
        return "Neon Market"
    var districts: Array[Dictionary] = [
        {"name": "Neon Market", "center": Vector3(-58.0, 0.0, -58.0)},
        {"name": "Glassline Financial", "center": Vector3(58.0, 0.0, -58.0)},
        {"name": "Foundry Row", "center": Vector3(-58.0, 0.0, 58.0)},
        {"name": "Harbor Circuit", "center": Vector3(58.0, 0.0, 58.0)},
        {"name": "Old Quarter", "center": Vector3(0.0, 0.0, -82.0)},
        {"name": "Skygarden Heights", "center": Vector3(0.0, 0.0, 82.0)}
    ]
    var nearest_name := "Neon Market"
    var nearest_distance := INF
    for district in districts:
        var distance: float = player.global_position.distance_to(district.center)
        if distance < nearest_distance:
            nearest_distance = distance
            nearest_name = str(district.name)
    return nearest_name

func get_district_control_tier(district: String) -> String:
    var influence := int(district_influence.get(district, 0))
    if influence < 0:
        return "GANG-DOMINATED"
    if influence < 20:
        return "CONTESTED"
    if influence < 40:
        return "LOCAL INFLUENCE"
    if influence < 70:
        return "COMMUNITY-BACKED"
    if influence < 100:
        return "PLAYER CONTROL"
    return "SECURED"

func record_district_activity(district: String, activity: String) -> void:
    if not district_influence.has(district):
        return
    var old_tier := get_district_control_tier(district)
    var activity_values := {"combat": 8, "help": 6, "event": 5, "mission": 12, "crime": -4, "explore": 2}
    var change := int(activity_values.get(activity, 0))
    if change == 0:
        return
    district_influence[district] = clampi(int(district_influence[district]) + change, -100, 100)
    if change > 0:
        _advance_contract("territory")
    _award_district_control_milestones(district)
    var district_factions := {
        "Neon Market": "Nightlife Circuit", "Glassline Financial": "City Services",
        "Foundry Row": "Afterglow Crew", "Harbor Circuit": "Underworld Network",
        "Old Quarter": "City Services", "Skygarden Heights": "Tech Collective"
    }
    var local_faction := str(district_factions.get(district, "City Services"))
    match activity:
        "combat":
            change_faction_reputation("Afterglow Crew", 1)
        "help":
            change_faction_reputation("City Services", 2)
        "event":
            change_faction_reputation("Nightlife Circuit", 2)
        "mission":
            change_faction_reputation(local_faction, 2)
        "crime":
            change_faction_reputation("Underworld Network", 2)
            change_faction_reputation("City Services", -2)
    var new_tier := get_district_control_tier(district)
    if old_tier != new_tier:
        _emit("TERRITORY SHIFT • " + district.to_upper() + " • " + new_tier + " • INFLUENCE " + str(district_influence[district]) + "%.")
        if new_tier in ["COMMUNITY-BACKED", "PLAYER CONTROL", "SECURED"]:
            var district_factions := {
                "Neon Market": "Nightlife Circuit", "Glassline Financial": "City Services",
                "Foundry Row": "Afterglow Crew", "Harbor Circuit": "Underworld Network",
                "Old Quarter": "City Services", "Skygarden Heights": "Tech Collective"
            }
            change_faction_reputation(str(district_factions.get(district, "City Services")), 2)
    elif change > 0 and int(district_influence[district]) % 20 < change:
        _emit("TERRITORY PROGRESS • " + district.to_upper() + " • " + str(district_influence[district]) + "% • " + new_tier + ".")
    
func _award_district_control_milestones(district: String) -> void:
    var milestones := [
        {"tier": "COMMUNITY-BACKED", "threshold": 40, "credits": 250, "xp": 75},
        {"tier": "PLAYER CONTROL", "threshold": 70, "credits": 500, "xp": 150},
        {"tier": "SECURED", "threshold": 100, "credits": 1000, "xp": 250}
    ]
    var claimed: Array = district_control_rewards.get(district, [])
    var influence := int(district_influence.get(district, 0))
    for milestone in milestones:
        var tier := str(milestone.tier)
        if influence < int(milestone.threshold) or claimed.has(tier):
            continue
        claimed.append(tier)
        add_credits(int(milestone.credits), district.to_upper() + " • " + tier + " MILESTONE")
        add_experience(int(milestone.xp))
        _emit("DISTRICT CONTROL REWARD • " + district.to_upper() + " • " + tier + " • +" + str(milestone.credits) + " CREDITS • +" + str(milestone.xp) + " XP.")
    district_control_rewards[district] = claimed

func get_district_control_text() -> String:
    var lines: Array[String] = ["DISTRICT CONTROL • INFLUENCE / LOCAL MARKET / NEXT REWARD"]
    var milestones := [
        {"tier": "COMMUNITY-BACKED", "threshold": 40, "credits": 250, "xp": 75},
        {"tier": "PLAYER CONTROL", "threshold": 70, "credits": 500, "xp": 150},
        {"tier": "SECURED", "threshold": 100, "credits": 1000, "xp": 250}
    ]
    for district_key in district_influence.keys():
        var district := str(district_key)
        var influence := int(district_influence[district_key])
        var demand := snappedf(float(district_market_demand.get(district, 1.0)) * 100.0, 1.0)
        var claimed: Array = district_control_rewards.get(district, [])
        var next_reward := "ALL MILESTONES CLAIMED"
        for milestone in milestones:
            var tier := str(milestone.tier)
            var threshold := int(milestone.threshold)
            if influence < threshold and not claimed.has(tier):
                next_reward = "NEXT " + str(threshold) + "% • +" + str(int(milestone.credits)) + " CR / +" + str(int(milestone.xp)) + " XP"
                break
        lines.append(district + ": " + get_district_control_tier(district) + " (" + str(influence) + "%) • MARKET " + str(demand) + "% • " + next_reward)
    return "\n".join(lines)

func record_district_visit(district_name: String) -> void:
    if district_name.strip_edges().is_empty() or discovered_districts.has(district_name):
        return
    discovered_districts.append(district_name)
    record_district_activity(district_name, "explore")
    _emit("DISTRICT DISCOVERED • " + district_name.to_upper() + " • " + str(discovered_districts.size()) + "/6 CITY DISTRICTS MAPPED.")
    add_experience(25)
    _advance_objective("district_visit", 1)
    _advance_contract("district_visit")

func change_faction_reputation(faction: String, amount: int) -> void:
    var old_tier := get_faction_tier(faction)
    faction_reputation[faction] = clampi(int(faction_reputation.get(faction, 0)) + amount, -100, 100)
    var new_tier := get_faction_tier(faction)
    _emit(faction.to_upper() + " REPUTATION " + str(faction_reputation[faction]) + " • " + new_tier + ".")
    if old_tier != new_tier and new_tier == "RESPECTED":
        _emit("FACTION PERK UNLOCKED • " + faction.to_upper() + " DISCOUNTS NOW AVAILABLE.")
    elif old_tier != new_tier and new_tier == "ALLIED":
        _emit("FACTION ALLIANCE FORMED • " + faction.to_upper() + " SUPPORT NETWORK OPEN.")
    _advance_objective("reputation", 1)

func _update_mission_auto_progress() -> void:
    if mission_index >= MISSION_CHAIN.size():
        return
    var objective := str(MISSION_CHAIN[mission_index].objective)
    if objective == "wanted_clear" and wanted_level == 0 and mission_progress > 0:
        _complete_mission()

func _advance_objective(objective: String, amount: int) -> void:
    if mission_index >= MISSION_CHAIN.size():
        return
    if str(MISSION_CHAIN[mission_index].objective) != objective:
        return
    mission_progress += amount
    var needed := 2 if objective == "marina" else (3 if objective in ["combat", "district_visit", "help"] else (2 if objective == "event" else 1))
    if mission_progress >= needed:
        _complete_mission()
    else:
        _emit("MISSION PROGRESS • " + str(mission_progress) + "/" + str(needed) + ".")

func accept_side_contract() -> String:
    if active_contract.is_empty():
        var contracts: Array[Dictionary] = [
            {"title": "STREET CLEAN-UP", "brief": "Defeat three hostile crew members.", "objective": "combat", "target": 3, "reward": 320},
            {"title": "CITY LINK COURIER", "brief": "Complete a public transit journey.", "objective": "transit", "target": 1, "reward": 180},
            {"title": "WHEELMAN DELIVERY", "brief": "Drive a vehicle at least twenty meters.", "objective": "vehicle", "target": 1, "reward": 300},
            {"title": "COMMUNITY SUPPORT", "brief": "Help two frightened residents.", "objective": "help", "target": 2, "reward": 260},
            {"title": "LIVE SCENE REPORTER", "brief": "Attend a live neighborhood event.", "objective": "event", "target": 1, "reward": 240},
            {"title": "NEIGHBORHOOD SURVEY", "brief": "Discover two new districts.", "objective": "district_visit", "target": 2, "reward": 280},
            {"title": "LOCAL BUSINESS RUN", "brief": "Complete two purchases, treatments or training sessions at city businesses.", "objective": "business", "target": 2, "reward": 360},
            {"title": "FIVE-STAR REGULAR", "brief": "Complete three services across the city's businesses.", "objective": "business", "target": 3, "reward": 520},
            {"title": "CREW BREAKER", "brief": "Defeat five hostile crew members in the city.", "objective": "combat", "target": 5, "reward": 600},
            {"title": "DISTRICT PEACEKEEPER", "brief": "Defeat eight hostile crew members and help reclaim the streets.", "objective": "combat", "target": 8, "reward": 950},
            {"title": "THE HARBOR SIGNAL", "brief": "Attend two Harbor Circuit gatherings and trace a repeating distress broadcast.", "objective": "event", "target": 2, "reward": 750, "story_id": "harbor_signal"},
            {"title": "GHOSTS IN GLASSLINE", "brief": "Survey two districts and uncover who is deleting resident records.", "objective": "district_visit", "target": 2, "reward": 850, "story_id": "glassline_ghosts"},
            {"title": "THE FOUNDRY DEBT", "brief": "Defeat five hostile crew members and follow the stolen transit core trail through Foundry Row.", "objective": "combat", "target": 5, "reward": 1000, "story_id": "foundry_debt"},
            {"title": "CROWNLINE ESTATE", "brief": "Attend two private waterfront gatherings and learn why the three estates are being targeted.", "objective": "event", "target": 2, "reward": 900, "story_id": "crownline_estate"},
            {"title": "GHOST YACHT", "brief": "Take a watercraft trip and trace an unregistered signal beneath the lagoon.", "objective": "vehicle", "target": 1, "reward": 1100, "story_id": "ghost_yacht"},
            {"title": "THE LAST CAPO", "brief": "Defeat six hostile crew members guarding the stolen estate security ledger.", "objective": "combat", "target": 6, "reward": 1400, "story_id": "last_capo"},
            {"title": "CAPO HUNT", "brief": "Defeat two named faction bosses and bring their districts under control.", "objective": "boss", "target": 2, "reward": 2200, "story_id": "capo_hunt"},
            {"title": "DISTRICT RECLAMATION", "brief": "Complete five positive actions that strengthen neighborhood control.", "objective": "territory", "target": 5, "reward": 1100, "story_id": "district_reclamation"}
            ,{"title": "SKYGARDEN BLACKOUT", "brief": "Survey two districts and trace the stolen solar relay powering a hidden rooftop network.", "objective": "district_visit", "target": 2, "reward": 1250, "story_id": "skygarden_blackout"}
            ,{"title": "THE VELVET CIPHER", "brief": "Attend three nightlife gatherings and decode a message hidden in the city event network.", "objective": "event", "target": 3, "reward": 1350, "story_id": "velvet_cipher"}
            ,{"title": "IRON VEIL UPRISING", "brief": "Defeat seven Iron Veil enforcers and expose their plan to seize the district power grid.", "objective": "combat", "target": 7, "reward": 1650, "story_id": "iron_veil_uprising"}
            ,{"title": "DEEP CURRENT", "brief": "Complete a yacht charter and a submerged tour to map an unregistered route beneath the lagoon.", "objective": "marina", "target": 2, "reward": 1750, "story_id": "deep_current"}
        ]
        var attempts := 0
        while attempts < contracts.size():
            var candidate: Dictionary = contracts[contract_rotation % contracts.size()].duplicate(true)
            contract_rotation += 1
            attempts += 1
            var story_id := str(candidate.get("story_id", ""))
            if story_id.is_empty() or not completed_story_arcs.has(story_id):
                active_contract = candidate
                break
        contract_progress = 0
        _emit("SIDE CONTRACT ACCEPTED • " + str(active_contract.title) + " • " + str(active_contract.brief))
    return get_side_contract_text()

func get_side_contract_text() -> String:
    if active_contract.is_empty():
        return "NO ACTIVE CONTRACT • VISIT A CITY CONTACT."
    return "CONTRACT: " + str(active_contract.title) + " • " + str(active_contract.brief) + " • " + str(contract_progress) + "/" + str(active_contract.target)

func get_story_archive_text() -> String:
    if completed_story_arcs.is_empty():
        return "NO STORY INTEL RECOVERED • ACCEPT A STORY CONTRACT FROM A CITY CONTACT."
    var entries := {
        "harbor_signal": "HARBOR SIGNAL • The repeating beacon is a distress call from a maintenance crew trapped beneath the old ferry exchange.",
        "glassline_ghosts": "GLASSLINE GHOSTS • The missing resident records were being diverted into a private predictive-policing database.",
        "foundry_debt": "FOUNDRY DEBT • The stolen transit core was meant to power emergency shelters; the Redline crew was paid to hide it.",
        "crownline_estate": "CROWNLINE ESTATE • The waterfront estates were being marked for coordinated robberies. Their staff have quietly formed a mutual security pact.",
        "ghost_yacht": "GHOST YACHT • An unmapped beacon beneath the lagoon belongs to a retired survey craft carrying evidence of a hidden smuggling tunnel.",
        "last_capo": "THE LAST CAPO • The recovered security ledger exposes a paid alliance between three street crews. Their district lieutenants are now operating independently.",
        "capo_hunt": "CAPO HUNT • Two district capos have fallen. Their ledgers expose the Jade Emperor's supply chain and identify the next lieutenants competing to control the city.",
        "district_reclamation": "DISTRICT RECLAMATION • The neighborhood coalition has restored public confidence. Local vendors reopen, residents share safe routes, and civic patrols agree to protect community spaces rather than intimidate them.",
        "skygarden_blackout": "SKYGARDEN BLACKOUT • A stolen solar relay was rerouted into a private rooftop network. The recovered control map reveals a hidden power exchange above the skyline.",
        "velvet_cipher": "THE VELVET CIPHER • Three nightlife events carried fragments of an encrypted dispatch. Together they identify the brokers coordinating the citywide signal theft.",
        "iron_veil_uprising": "IRON VEIL UPRISING • The enforcers planned to seize the district grid and sell emergency power back to the neighborhoods. Their recovered orders expose the command chain.",
        "deep_current": "DEEP CURRENT • The charter logs reveal a submerged service corridor beneath the lagoon. Its route map points to a sealed maintenance platform and a network of unregistered harbor beacons.",
        "deep_current_platform": "DEEP CURRENT PLATFORM • The sealed hatch is a decoy. Beacon telemetry exposes a maintenance channel leading to an abandoned harbor control room; its access code is still held by the original survey crew.",
        "harbor_control_recovered": "HARBOR CONTROL RECOVERED • The archived survey logs prove the harbor patrol network was deliberately erased. A private security contractor rerouted the beacon grid to conceal an unregistered shipping corridor and a hidden command relay."
    }
    var lines: Array[String] = ["RECOVERED CITY INTELLIGENCE"]
    for story_id in completed_story_arcs:
        if entries.has(story_id):
            lines.append(str(entries[story_id]))
    return "\n".join(lines)

func _advance_contract(objective: String) -> void:
    if active_contract.is_empty() or str(active_contract.objective) != objective:
        return
    contract_progress += 1
    var target := int(active_contract.target)
    _emit("CONTRACT PROGRESS • " + str(active_contract.title) + " • " + str(contract_progress) + "/" + str(target))
    if contract_progress < target:
        return
    var title := str(active_contract.title)
    var reward := int(active_contract.reward)
    var story_id := str(active_contract.get("story_id", ""))
    if not story_id.is_empty() and not completed_story_arcs.has(story_id):
        completed_story_arcs.append(story_id)
    active_contract.clear()
    contract_progress = 0
    credits += reward
    add_experience(40)
    _emit("CONTRACT COMPLETE • " + title + " • +" + str(reward) + " CREDITS.")
    if not story_id.is_empty():
        _emit("STORY INTEL UNLOCKED • " + story_id.to_upper().replace("_", " ") + " • CHECK YOUR CITY INTELLIGENCE ARCHIVE.")

func record_boss_defeat(boss_name: String) -> void:
    if boss_name.is_empty():
        return
    var is_jade_emperor := boss_name.to_upper().contains("JADE EMPEROR")
    var district := _get_player_district_name()
    var district_factions := {
        "Neon Market": "Nightlife Circuit",
        "Glassline Financial": "City Services",
        "Foundry Row": "Afterglow Crew",
        "Harbor Circuit": "Underworld Network",
        "Old Quarter": "City Services",
        "Skygarden Heights": "Tech Collective"
    }
    var local_faction := str(district_factions.get(district, "City Services"))
    add_experience(200 if is_jade_emperor else 120)
    change_faction_reputation("City Services", 5)
    if local_faction != "City Services":
        change_faction_reputation(local_faction, 3)
    record_district_activity(district, "mission")
    var local_rep_reward := " • " + local_faction.to_upper() + " REP +3" if local_faction != "City Services" else ""
    _emit("CAPO ELIMINATED • " + boss_name + " • +" + ("200" if is_jade_emperor else "120") + " BONUS XP • CITY SERVICES REP +5" + local_rep_reward + " • LOCAL TERRITORY +12.")
    _advance_contract("boss")


func record_enemy_defeat(enemy_name: String) -> void:
    record_combat_victory()
    var defeated_faction := ""
    var normalized_name := enemy_name.to_upper()
    if normalized_name.contains("IRON VEIL"):
        defeated_faction = "Iron Veil"
    elif normalized_name.contains("REDLINE"):
        defeated_faction = "Redline"
    elif normalized_name.contains("NULL SYNDICATE"):
        defeated_faction = "Null Syndicate"
    elif normalized_name.contains("CHROME SERPENT"):
        defeated_faction = "Chrome Serpents"
    if not defeated_faction.is_empty():
        change_faction_reputation(defeated_faction, -2)
        _emit("FACTION CONSEQUENCE • " + defeated_faction.to_upper() + " REP -2.")


func record_combat_victory() -> void:
    record_district_activity(_get_player_district_name(), "combat")
    add_experience(30)
    change_faction_reputation("Afterglow Crew", 2)
    _advance_objective("combat", 1)
    _advance_contract("combat")

func record_fixer_contact() -> void:
    _advance_objective("talk", 1)

func record_transit_use() -> void:
    transit_rides += 1
    _emit("CITY LINK JOURNEY LOGGED • " + str(transit_rides) + " TOTAL RIDE(S).")
    _advance_objective("transit", 1)
    _advance_contract("transit")

func record_harbor_control_recovery() -> bool:
    const story_id := "harbor_control_recovered"
    if completed_story_arcs.has(story_id):
        return false
    completed_story_arcs.append(story_id)
    _emit("HARBOR CONTROL ARCHIVE RECOVERED • SECURITY GRID EVIDENCE ADDED TO STORY INTEL.")
    return true

func record_deep_current_discovery() -> bool:
    const story_id := "deep_current_platform"
    if completed_story_arcs.has(story_id):
        return false
    completed_story_arcs.append(story_id)
    _emit("DEEP CURRENT • MAINTENANCE PLATFORM MAPPED • HARBOR BEACON NETWORK ADDED TO CITY INTELLIGENCE.")
    return true


func record_marina_charter(charter_type: String) -> void:
    if charter_type not in ["yacht_charter", "submersible_tour"]:
        return
    marina_charters_completed += 1
    _emit("FLOODLINE MARINA • " + ("YACHT CHARTER" if charter_type == "yacht_charter" else "SUBMERSIBLE TOUR") + " LOGGED • " + str(marina_charters_completed) + " COMPLETED.")
    _advance_objective("marina", 1)
    _advance_contract("marina")


func record_vehicle_use() -> void:
    vehicle_entries += 1
    _emit("VEHICLE SESSION LOGGED • " + str(vehicle_entries) + " TOTAL SESSION(S).")
    _advance_objective("vehicle", 1)
    _advance_contract("vehicle")

func record_citizen_help() -> void:
    record_district_activity(_get_player_district_name(), "help")
    citizens_helped += 1
    change_faction_reputation("City Services", 2)
    _emit("CIVILIAN ASSISTED • " + str(citizens_helped) + " TOTAL RESCUE(S).")
    _advance_objective("help", 1)
    _advance_contract("help")

func record_city_event_visit() -> void:
    record_district_activity(_get_player_district_name(), "event")
    events_attended += 1
    change_faction_reputation("Nightlife Circuit", 2)
    _emit("NEIGHBORHOOD EVENT ATTENDED • " + str(events_attended) + " TOTAL.")
    if events_attended % 3 == 0:
        add_credits(150, "COMMUNITY REGULAR MILESTONE")
        add_experience(35)
        _emit("COMMUNITY REGULAR • THREE EVENTS ATTENDED • BONUS +150 CREDITS • +35 XP.")
    _advance_objective("event", 1)
    _advance_contract("event")

func _complete_mission() -> void:
    var mission: Dictionary = MISSION_CHAIN[mission_index]
    var reward := int(mission.reward)
    credits += reward
    add_experience(60)
    _emit("MISSION COMPLETE • " + str(mission.title).to_upper() + " • +" + str(reward) + " CREDITS.")
    mission_index += 1
    mission_progress = 0
    if mission_index < MISSION_CHAIN.size():
        var next: Dictionary = MISSION_CHAIN[mission_index]
        _emit("NEW MISSION • " + str(next.title).to_upper() + " • " + str(next.brief))
        # Exploration can happen before this chapter unlocks. Credit districts
        # already mapped so the player never has to revisit old locations.
        if str(next.objective) == "district_visit":
            mission_progress = mini(discovered_districts.size(), 3)
            if mission_progress >= 3:
                _emit("CITY MAP COMPLETE • PREVIOUSLY DISCOVERED DISTRICTS COUNT.")
                _complete_mission()
                return
        elif str(next.objective) == "transit" and transit_rides > 0:
            _emit("CITY LINK MILESTONE ALREADY RECORDED.")
            _complete_mission()
            return
        elif str(next.objective) == "vehicle" and vehicle_entries > 0:
            _emit("VEHICLE MILESTONE ALREADY RECORDED.")
            _complete_mission()
            return
        elif str(next.objective) == "help" and citizens_helped >= 3:
            _emit("COMMUNITY ASSISTANCE MILESTONE ALREADY RECORDED.")
            _complete_mission()
            return
        elif str(next.objective) == "marina" and marina_charters_completed >= 2:
            _emit("MARINA CHARTER MILESTONE ALREADY RECORDED.")
            _complete_mission()
            return
        elif str(next.objective) == "event" and events_attended >= 2:
            _emit("NEIGHBORHOOD EVENT MILESTONE ALREADY RECORDED.")
            _complete_mission()
            return
    else:
        _emit("AFTERGLOW STORY ARC COMPLETE • FREE ROAM UNLOCKED.")

func get_mission_text() -> String:
    if mission_index >= MISSION_CHAIN.size():
        return "STORY ARC COMPLETE • FREE ROAM"
    var mission: Dictionary = MISSION_CHAIN[mission_index]
    var objective := str(mission.objective)
    var needed := 3 if objective in ["combat", "district_visit", "help"] else (2 if objective in ["event", "marina"] else 1)
    var progress_text := " • " + str(mini(mission_progress, needed)) + "/" + str(needed)
    return "MISSION " + str(mission_index + 1) + "/" + str(MISSION_CHAIN.size()) + ": " + str(mission.title) + " • " + str(mission.brief) + progress_text

func get_status_text() -> String:
    var style_rank := int(combat_styles.get(active_style, 0))
    var companion_status := "NONE" if not is_instance_valid(companion) else ("DRONE" if companion.name == "Player_Drone_Companion" else "ROBOTIC K9")
    var pursuit_context := " • HIDEOUT" if player_sheltered else ""
    return "HP " + str(roundi(health)) + "/" + str(roundi(max_health)) + " • LV " + str(level) + " • XP " + str(experience) + " • $" + str(credits) + " • HEAT " + str(roundi(wanted_heat)) + "% • " + str(wanted_level) + "★ • " + active_style.to_upper() + " R" + str(style_rank) + " • STA " + str(roundi(float(player.get("stamina")))) + "/" + str(roundi(float(player.get("max_stamina")))) + " • COMPANION " + companion_status + pursuit_context

func get_catalog_text(category: String) -> String:
    var lines: Array[String] = []
    for item_name in SHOP_ITEMS.keys():
        var item: Dictionary = SHOP_ITEMS[item_name]
        if category == "all" or str(item.type) == category:
            lines.append(str(item_name) + " — " + str(get_item_price(str(item_name))) + " credits")
    return "\n".join(lines)

func get_save_data() -> Dictionary:
    return {
        "credits": credits, "health": health, "max_health": max_health,
        "experience": experience, "level": level, "wanted_heat": wanted_heat,
        "inventory": inventory.duplicate(true), "equipped": equipped.duplicate(true),
        "faction_reputation": faction_reputation.duplicate(true),
        "combat_styles": combat_styles.duplicate(true), "active_style": active_style,
        "mission_index": mission_index, "mission_progress": mission_progress,
        "discovered_districts": discovered_districts.duplicate(),
        "district_influence": district_influence.duplicate(true),
        "district_control_rewards": district_control_rewards.duplicate(true),
        "transit_rides": transit_rides, "vehicle_entries": vehicle_entries,
        "citizens_helped": citizens_helped, "events_attended": events_attended,
        "marina_charters_completed": marina_charters_completed,
        "active_contract": active_contract.duplicate(true),
        "contract_progress": contract_progress, "contract_rotation": contract_rotation,
        "completed_story_arcs": completed_story_arcs.duplicate(),
        "business_contacts_met": business_contacts_met.duplicate(),
        "business_contact_visits": business_contact_visits.duplicate(true),
        "business_income_clock": business_income_clock,
        "business_income_cycle": business_income_cycle,
        "business_lifetime_earnings": business_lifetime_earnings,
        "business_customers_served": business_customers_served.duplicate(true),
        "business_gross_sales": business_gross_sales.duplicate(true),
        "business_counter_revenue": business_counter_revenue.duplicate(true),
        "business_counter_orders": business_counter_orders.duplicate(true),
        "business_operating_costs": business_operating_costs.duplicate(true),
        "business_vip_visits": business_vip_visits.duplicate(true),
        "business_vip_revenue": business_vip_revenue.duplicate(true),
        "business_security_levels": business_security_levels.duplicate(true),
        "business_robbery_incidents": business_robbery_incidents.duplicate(true),
        "business_robbery_losses": business_robbery_losses.duplicate(true),
        "district_market_clock": district_market_clock,
        "district_market_cycle": district_market_cycle,
        "district_market_demand": district_market_demand.duplicate(true),
        "business_upgrades": business_upgrades.duplicate(true),
        "business_employees": business_employees.duplicate(true),
        "business_training_levels": business_training_levels.duplicate(true),
        "business_last_attendance": business_last_attendance.duplicate(true),
        "business_last_productivity": business_last_productivity.duplicate(true),
        "business_employee_morale": business_employee_morale.duplicate(true),
        "business_staff_bonus_levels": business_staff_bonus_levels.duplicate(true)
    }

func load_save_data(data: Dictionary) -> void:
    credits = maxi(0, int(data.get("credits", credits)))
    health = clampf(float(data.get("health", health)), 1.0, 1000.0)
    max_health = maxf(100.0, float(data.get("max_health", max_health)))
    experience = maxi(0, int(data.get("experience", experience)))
    level = maxi(1, int(data.get("level", level)))
    wanted_heat = clampf(float(data.get("wanted_heat", 0.0)), 0.0, 100.0)
    inventory = data.get("inventory", inventory).duplicate(true)
    equipped = data.get("equipped", equipped).duplicate(true)
    faction_reputation = data.get("faction_reputation", faction_reputation).duplicate(true)
    combat_styles = data.get("combat_styles", combat_styles).duplicate(true)
    active_style = str(data.get("active_style", active_style))
    mission_index = clampi(int(data.get("mission_index", mission_index)), 0, MISSION_CHAIN.size())
    mission_progress = maxi(0, int(data.get("mission_progress", 0)))
    transit_rides = maxi(0, int(data.get("transit_rides", 0)))
    vehicle_entries = maxi(0, int(data.get("vehicle_entries", 0)))
    citizens_helped = maxi(0, int(data.get("citizens_helped", 0)))
    events_attended = maxi(0, int(data.get("events_attended", 0)))
    marina_charters_completed = maxi(0, int(data.get("marina_charters_completed", 0)))
    active_contract = data.get("active_contract", {}).duplicate(true)
    contract_progress = maxi(0, int(data.get("contract_progress", 0)))
    business_contacts_met.clear()
    for location in data.get("business_contacts_met", []):
        business_contacts_met.append(str(location))
    business_contact_visits = data.get("business_contact_visits", {}).duplicate(true)
    business_income_clock = clampf(float(data.get("business_income_clock", 0.0)), 0.0, 179.999)
    business_income_cycle = maxi(0, int(data.get("business_income_cycle", 0)))
    business_lifetime_earnings = maxi(0, int(data.get("business_lifetime_earnings", 0)))
    business_customers_served = data.get("business_customers_served", {}).duplicate(true)
    business_gross_sales = data.get("business_gross_sales", {}).duplicate(true)
    business_counter_revenue = data.get("business_counter_revenue", {}).duplicate(true)
    business_counter_orders = data.get("business_counter_orders", {}).duplicate(true)
    business_operating_costs = data.get("business_operating_costs", {}).duplicate(true)
    business_vip_visits = data.get("business_vip_visits", {}).duplicate(true)
    business_vip_revenue = data.get("business_vip_revenue", {}).duplicate(true)
    business_security_levels = data.get("business_security_levels", {}).duplicate(true)
    business_robbery_incidents = data.get("business_robbery_incidents", {}).duplicate(true)
    business_robbery_losses = data.get("business_robbery_losses", {}).duplicate(true)
    district_market_clock = clampf(float(data.get("district_market_clock", 0.0)), 0.0, 59.999)
    district_market_cycle = maxi(0, int(data.get("district_market_cycle", 0)))
    var saved_market_demand: Dictionary = data.get("district_market_demand", {})
    for district in district_market_demand.keys():
        district_market_demand[district] = clampf(float(saved_market_demand.get(district, 1.0)), 0.75, 1.30)
    business_upgrades = data.get("business_upgrades", {}).duplicate(true)
    business_employees = data.get("business_employees", {}).duplicate(true)
    business_training_levels = data.get("business_training_levels", {}).duplicate(true)
    business_last_attendance = data.get("business_last_attendance", {}).duplicate(true)
    business_last_productivity = data.get("business_last_productivity", {}).duplicate(true)
    business_employee_morale = data.get("business_employee_morale", {}).duplicate(true)
    business_staff_bonus_levels = data.get("business_staff_bonus_levels", {}).duplicate(true)
    for location in business_contacts_met:
        business_contact_visits[location] = maxi(1, int(business_contact_visits.get(location, 1)))
    contract_rotation = maxi(0, int(data.get("contract_rotation", 0)))
    completed_story_arcs.clear()
    for story_id in data.get("completed_story_arcs", []):
        if str(story_id) not in completed_story_arcs:
            completed_story_arcs.append(str(story_id))
    district_influence = data.get("district_influence", district_influence).duplicate(true)
    district_control_rewards = data.get("district_control_rewards", {}).duplicate(true)
    discovered_districts.clear()
    for district in data.get("discovered_districts", []):
        discovered_districts.append(str(district))
    _set_wanted_level()
    if is_instance_valid(player):
        player.set_meta("outfit_item", str(equipped.get("outfit", "")))
        player.set_meta("mobility_item", str(equipped.get("mobility", "")))
        player.set_meta("armor_item", str(equipped.get("armor", "")))
        player.set_meta("weapon_item", str(equipped.get("weapon", "")))
    for category in ["companion"]:
        var owned_companions: Array = inventory.get(category, [])
        if not owned_companions.is_empty():
            _spawn_companion(str(owned_companions[owned_companions.size() - 1]))
    _emit("CAREER DATA RESTORED • " + get_status_text())
