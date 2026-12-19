extends Node
class_name InteriorManager

## Small persistent modular interiors for storefronts, the clinic, dojo and
## underground exchange. Rooms are built once and reused.

const ROOM_SPACING := 34.0
var world_root: Node3D
var player: CharacterBody3D
var services: Node
var active_location: String = ""
var return_position: Vector3 = Vector3.ZERO
var room_positions: Dictionary = {}
var built_rooms: Dictionary = {}
var dojo_style_index: int = 0
var shop_selection_index: Dictionary = {"clothing": 0, "tech": 0, "black_market": 0}
var pending_shop_purchase: Dictionary = {}
var shop_display_labels: Dictionary = {}
var interior_people: Array[Node3D] = []
var interior_idle_clock: float = 0.0
var spa_treatment_cooldown: float = 0.0
const STORE_CATALOGS := {
    "clothing": ["Neon Runner Outfit", "Harbor Deck Jacket", "Solar Nomad Wrap", "Chrome Minimal Suit", "Nightlife Circuit Set", "Foundry Utility Rig"],
    "tech": ["Hoverboard Core", "Jetpack Rig", "Flying Boots", "Powered Exosuit", "Gundam-Class Frame", "Pulse Saber", "Street Bike", "Drone Companion", "Cyberdeck", "Safehouse Key"],
    "black_market": ["Black Market Access", "Robotic K9 Companion", "Cyberdeck", "Safehouse Key"]
}
const DOJO_STYLES := ["Boxing", "Kung Fu", "Tibetan Flow", "Saber", "Capoeira", "Muay Thai"]

func initialize(root: Node3D, player_node: CharacterBody3D, services_node: Node) -> void:
    world_root = root
    player = player_node
    services = services_node
    room_positions = {
        "clothing": Vector3(420.0, 0.0, 420.0),
        "tech": Vector3(454.0, 0.0, 420.0),
        "clinic": Vector3(488.0, 0.0, 420.0),
        "black_market": Vector3(522.0, 0.0, 420.0),
        "dojo": Vector3(556.0, 0.0, 420.0),
        "safehouse": Vector3(590.0, 0.0, 420.0),
        "arcade": Vector3(624.0, 0.0, 420.0),
        "nightclub": Vector3(658.0, 0.0, 420.0),
        "garage": Vector3(692.0, 0.0, 420.0),
        "food_hall": Vector3(726.0, 0.0, 420.0),
        "gallery": Vector3(760.0, 0.0, 420.0),
        "rooftop": Vector3(794.0, 0.0, 420.0),
        "volt_club": Vector3(828.0, 0.0, 420.0),
        "silk_club": Vector3(862.0, 0.0, 420.0),
        "megadome": Vector3(896.0, 0.0, 420.0),
        "festival_park": Vector3(930.0, 0.0, 420.0),
        "casino": Vector3(964.0, 0.0, 420.0),
        "velvet_circuit": Vector3(998.0, 0.0, 420.0),
        "grand_hotel": Vector3(1032.0, 0.0, 420.0),
        "massage_spa": Vector3(1066.0, 0.0, 420.0),
        "residence": Vector3(1100.0, 0.0, 420.0),
        "drug_house": Vector3(1134.0, 0.0, 420.0),
        "jail": Vector3(1168.0, 0.0, 420.0),
        "eclipse_house": Vector3(1202.0, 0.0, 420.0),
        "azure_estate": Vector3(1236.0, 0.0, 420.0),
        "palm_mansion": Vector3(1270.0, 0.0, 420.0),
        "pearl_palace": Vector3(1304.0, 0.0, 420.0),
        "harbor_control": Vector3(1338.0, 0.0, 420.0)
    }

func is_inside() -> bool:
    return not active_location.is_empty()

func _process(delta: float) -> void:
    interior_idle_clock += delta
    spa_treatment_cooldown = maxf(0.0, spa_treatment_cooldown - delta)
    for person in interior_people:
        if not is_instance_valid(person):
            continue
        var phase := float(person.get_meta("idle_phase", 0.0))
        var base_y := float(person.get_meta("base_y", person.position.y))
        var wander_origin: Vector3 = person.get_meta("wander_origin", person.position)
        var wander_radius := float(person.get_meta("wander_radius", 0.0))
        var stride := interior_idle_clock * 0.42 + phase
        var movement_blend := 0.0
        if wander_radius > 0.0:
            _update_customer_activity(person, delta)
            var customer_target: Vector3 = person.get_meta("customer_target", wander_origin)
            var previous_position := person.position
            person.position = person.position.move_toward(customer_target, delta * 1.15)
            var movement_delta := person.position - previous_position
            movement_blend = clampf(movement_delta.length() / maxf(delta * 1.15, 0.001), 0.0, 1.0)
            if movement_delta.length_squared() > 0.0004:
                var facing_yaw := atan2(-movement_delta.x, -movement_delta.z)
                person.rotation.y = lerp_angle(person.rotation.y, facing_yaw, clampf(delta * 5.0, 0.0, 1.0))
            if str(person.get_meta("customer_state", "BROWSING")) == "BROWSING":
                person.position.x += sin(stride) * 0.035
        else:
            person.position.x = wander_origin.x
            person.position.z = wander_origin.z
        person.position.y = base_y + absf(sin(interior_idle_clock * 2.4 + phase)) * 0.018
        var head := person.get_node_or_null("Head")
        if head is Node3D:
            head.rotation.y = sin(interior_idle_clock * 0.55 + phase) * 0.12
        var arm_left := person.get_node_or_null("ArmLeft")
        var arm_right := person.get_node_or_null("ArmRight")
        var leg_left := person.get_node_or_null("LegLeft")
        var leg_right := person.get_node_or_null("LegRight")
        var gait := sin(stride * 2.0) * (lerpf(0.025, 0.16, movement_blend) if wander_radius > 0.0 else 0.035)
        if arm_left is Node3D:
            arm_left.rotation.z = gait
        if arm_right is Node3D:
            arm_right.rotation.z = -gait
        if leg_left is Node3D:
            leg_left.rotation.x = gait
        if leg_right is Node3D:
            leg_right.rotation.x = -gait

func _mat(color: Color, glow: bool = false) -> StandardMaterial3D:
    var material := StandardMaterial3D.new()
    material.albedo_color = color
    material.metallic = 0.25
    if glow:
        material.emission_enabled = true
        material.emission = color
        material.emission_energy_multiplier = 1.5
    return material

func _box(parent: Node3D, name_value: String, position: Vector3, size: Vector3, color: Color, solid: bool = false, glow: bool = false) -> void:
    var root: Node3D = StaticBody3D.new() if solid else Node3D.new()
    root.name = name_value
    root.position = position
    var mesh_instance := MeshInstance3D.new()
    var mesh := BoxMesh.new()
    mesh.size = size
    mesh_instance.mesh = mesh
    mesh_instance.material_override = _mat(color, glow)
    root.add_child(mesh_instance)
    if solid:
        var collision := CollisionShape3D.new()
        var shape := BoxShape3D.new()
        shape.size = size
        collision.shape = shape
        root.add_child(collision)
    parent.add_child(root)

func _build_room(location: String) -> void:
    if built_rooms.has(location):
        return
    var center: Vector3 = room_positions[location]
    var room := Node3D.new()
    room.name = "Interior_" + location
    room.position = center
    world_root.add_child(room)
    var accent := Color(1.0, 0.12, 0.48)
    var title := "THREADS OF TOMORROW"
    match location:
        "tech":
            accent = Color(0.0, 0.78, 1.0)
            title = "NOVA FORGE TECHNOLOGY"
        "clinic":
            accent = Color(0.15, 1.0, 0.68)
            title = "AFTERGLOW MEDICAL"
        "black_market":
            accent = Color(0.95, 0.12, 0.3)
            title = "THE UNDERGROUND EXCHANGE"
        "dojo":
            accent = Color(0.95, 0.65, 0.18)
            title = "SIX DISCIPLINES DOJO"
        "safehouse":
            accent = Color(0.12, 0.92, 0.72)
            title = "AFTERGLOW SAFEHOUSE"
        "arcade":
            accent = Color(0.95, 0.2, 0.72)
            title = "PIXEL PALACE ARCADE"
        "nightclub":
            accent = Color(0.68, 0.25, 1.0)
            title = "AFTERHOURS CLUB"
        "garage":
            accent = Color(1.0, 0.48, 0.12)
            title = "TURBO WORKS GARAGE"
        "food_hall":
            accent = Color(1.0, 0.22, 0.38)
            title = "NIGHT MARKET FOOD HALL"
        "gallery":
            accent = Color(0.12, 0.82, 1.0)
            title = "FUTURE FORMS GALLERY"
        "rooftop":
            accent = Color(0.2, 0.95, 0.68)
            title = "SKYLINE ROOFTOP LOUNGE"
        "volt_club":
            accent = Color(0.12, 0.82, 1.0)
            title = "VOLT UNDERGROUND • LIVE DJ ROOM"
        "silk_club":
            accent = Color(1.0, 0.28, 0.58)
            title = "SILK DISTRICT SOCIAL • VIP CLUB"
        "megadome":
            accent = Color(0.12, 0.82, 1.0)
            title = "AFTERGLOW MEGADOME • EVENT ARENA"
        "festival_park":
            accent = Color(1.0, 0.48, 0.16)
            title = "CROWNLINE FESTIVAL PARK • LIVE GROUNDS"
        "casino":
            accent = Color(1.0, 0.62, 0.16)
            title = "THE HOUSE OF NEON • CASINO & LOUNGE"
        "velvet_circuit":
            accent = Color(1.0, 0.12, 0.48)
            title = "THE VELVET CIRCUIT • 21+ SHOW CLUB"
        "grand_hotel":
            accent = Color(1.0, 0.72, 0.28)
            title = "AFTERGLOW GRAND HOTEL • SKY POOL & SUITES"
        "massage_spa":
            accent = Color(0.12, 0.88, 0.78)
            title = "MIRAGE WELLNESS & MASSAGE • SPA & RECOVERY"
        "residence":
            accent = Color(1.0, 0.68, 0.34)
            title = "AFTERGLOW RESIDENCE • PRIVATE HOME"
        "drug_house":
            accent = Color(1.0, 0.16, 0.22)
            title = "REDLINE SAFE DEN • GANG HIDEOUT"
        "jail":
            accent = Color(0.12, 0.68, 1.0)
            title = "AFTERGLOW CORRECTIONAL • DETENTION"
        "eclipse_house":
            accent = Color(0.95, 0.12, 0.34)
            title = "ECLIPSE HOUSE • ADULT HOSPITALITY • 21+"
        "azure_estate":
            accent = Color(0.12, 0.82, 1.0)
            title = "AZURE CROWN ESTATE • SKYLINE WATERFRONT MANSION"
        "palm_mansion":
            accent = Color(1.0, 0.68, 0.28)
            title = "PALM REGALIA • PRIVATE ISLAND MANSION"
        "pearl_palace":
            accent = Color(0.34, 0.92, 0.82)
            title = "NEPTUNE PEARL PALACE • OCEANFRONT RESIDENCE"
        "harbor_control":
            accent = Color(0.04, 0.88, 1.0)
            title = "DEEP CURRENT • ABANDONED HARBOR CONTROL"
    var is_waterfront_mansion := location in ["azure_estate", "palm_mansion", "pearl_palace"]
    var is_large_event_room := location in ["megadome", "festival_park", "velvet_circuit", "grand_hotel", "jail"] or is_waterfront_mansion
    var room_width := 48.0 if location == "jail" else 82.0 if is_large_event_room else 22.0
    var room_depth := 32.0 if location == "jail" else 62.0 if is_large_event_room else 18.0
    var wall_height := 8.0 if location == "jail" else 12.0 if is_large_event_room else 4.0
    _box(room, "Floor", Vector3(0.0, -0.25, 0.0), Vector3(room_width, 0.5, room_depth), Color(0.025, 0.035, 0.065), true)
    if is_large_event_room:
        _box(room, "BackWall", Vector3(0.0, wall_height * 0.5, -room_depth * 0.5), Vector3(room_width, wall_height, 0.5), Color(0.045, 0.06, 0.1), true)
        _box(room, "LeftWall", Vector3(-room_width * 0.5, wall_height * 0.5, 0.0), Vector3(0.5, wall_height, room_depth), Color(0.045, 0.06, 0.1), true)
        _box(room, "RightWall", Vector3(room_width * 0.5, wall_height * 0.5, 0.0), Vector3(0.5, wall_height, room_depth), Color(0.045, 0.06, 0.1), true)
    else:
        _box(room, "BackWall", Vector3(0.0, 2.0, -9.0), Vector3(22.0, 4.0, 0.5), Color(0.045, 0.06, 0.1), true)
        _box(room, "LeftWall", Vector3(-11.0, 2.0, 0.0), Vector3(0.5, 4.0, 18.0), Color(0.045, 0.06, 0.1), true)
        _box(room, "RightWall", Vector3(11.0, 2.0, 0.0), Vector3(0.5, 4.0, 18.0), Color(0.045, 0.06, 0.1), true)
        _box(room, "FrontLeftWall", Vector3(-8.0, 2.0, 9.0), Vector3(6.0, 4.0, 0.5), Color(0.045, 0.06, 0.1), true)
        _box(room, "FrontRightWall", Vector3(8.0, 2.0, 9.0), Vector3(6.0, 4.0, 0.5), Color(0.045, 0.06, 0.1), true)
    _box(room, "Counter", Vector3(0.0, 0.65, -4.5), Vector3(8.0, 1.3, 1.2), accent, false, true)
    _box(room, "DisplayLeft", Vector3(-7.0, 0.8, -1.0), Vector3(2.0, 1.6, 3.0), Color(0.07, 0.1, 0.16), false, true)
    _box(room, "DisplayRight", Vector3(7.0, 0.8, -1.0), Vector3(2.0, 1.6, 3.0), Color(0.07, 0.1, 0.16), false, true)
    _box(room, "ExitPad", Vector3(0.0, 0.06, 7.0), Vector3(3.0, 0.12, 2.0), accent, false, true)
    var sign := Label3D.new()
    sign.text = title + "\nINTERACT AT THE COUNTER • EXIT AT THE ENTRANCE"
    sign.position = Vector3(0.0, 3.25, -8.55)
    sign.font_size = 26
    sign.modulate = accent
    sign.outline_size = 6
    room.add_child(sign)
    if STORE_CATALOGS.has(location):
        var stock_display := Label3D.new()
        stock_display.name = "StockDisplay"
        stock_display.position = Vector3(0.0, 2.25, -3.55)
        stock_display.font_size = 22
        stock_display.modulate = accent
        stock_display.outline_size = 5
        stock_display.text = "STOCK TERMINAL\n◀ / ▶ BROWSE • Q TO QUOTE / BUY"
        room.add_child(stock_display)
        shop_display_labels[location] = stock_display
    var lamp := OmniLight3D.new()
    lamp.position = Vector3(0.0, 3.4, 0.0)
    lamp.light_color = accent
    lamp.light_energy = 1.6
    lamp.omni_range = 20.0
    room.add_child(lamp)
    _build_location_dressing(room, location, accent)
    _build_interior_people(room, location, accent)
    built_rooms[location] = room


func _build_interior_people(room: Node3D, location: String, accent: Color) -> void:
    var roles: Array[String] = []
    var positions: Array[Vector3] = []
    match location:
        "clothing":
            roles = ["STYLE CONSULTANT", "SHOPPER", "SHOPPER"]
            positions = [Vector3(-7.2, 0.0, -5.8), Vector3(0.0, 0.0, 1.0), Vector3(7.2, 0.0, 1.0)]
        "tech":
            roles = ["SYSTEMS TECH", "CUSTOMER", "COURIER"]
            positions = [Vector3(-7.2, 0.0, -5.8), Vector3(-6.8, 0.0, 1.0), Vector3(6.8, 0.0, 1.0)]
        "clinic":
            roles = ["MEDIC", "PATIENT", "NURSE"]
            positions = [Vector3(-7.2, 0.0, -5.8), Vector3(-5.0, 0.0, 2.5), Vector3(5.0, 0.0, 2.5)]
        "black_market":
            roles = ["MARKET BROKER", "BUYER", "LOOKOUT"]
            positions = [Vector3(-7.2, 0.0, -5.8), Vector3(-7.0, 0.0, 2.5), Vector3(7.0, 0.0, 2.5)]
        "dojo":
            roles = ["DOJO INSTRUCTOR", "STUDENT", "STUDENT"]
            positions = [Vector3(-7.2, 0.0, -5.8), Vector3(-5.0, 0.0, 2.4), Vector3(5.0, 0.0, 2.4)]
        "arcade":
            roles = ["ARCADE HOST", "TOURNAMENT PLAYER", "HIGH-SCORE HUNTER"]
            positions = [Vector3(-7.2, 0.0, -5.8), Vector3(-5.0, 0.0, 2.4), Vector3(5.0, 0.0, 2.4)]
        "nightclub":
            roles = ["CLUB PROMOTER", "DANCER", "DJ"]
            positions = [Vector3(-7.2, 0.0, -5.8), Vector3(-5.0, 0.0, 2.4), Vector3(5.0, 0.0, 2.4)]
        "garage":
            roles = ["MASTER MECHANIC", "TUNER", "BIKE BUILDER"]
            positions = [Vector3(-7.2, 0.0, -5.8), Vector3(-5.0, 0.0, 2.4), Vector3(5.0, 0.0, 2.4)]
        "food_hall":
            roles = ["FOOD HALL MANAGER", "CHEF", "CUSTOMER"]
            positions = [Vector3(-7.2, 0.0, -5.8), Vector3(-5.0, 0.0, 2.4), Vector3(5.0, 0.0, 2.4)]
        "gallery":
            roles = ["GALLERY CURATOR", "ARTIST", "VISITOR"]
            positions = [Vector3(-7.2, 0.0, -5.8), Vector3(-5.0, 0.0, 2.4), Vector3(5.0, 0.0, 2.4)]
        "rooftop":
            roles = ["LOUNGE HOST", "RESIDENT DJ", "CITY PHOTOGRAPHER"]
            positions = [Vector3(-7.2, 0.0, -5.8), Vector3(-5.0, 0.0, 2.4), Vector3(5.0, 0.0, 2.4)]
        "volt_club":
            roles = ["NIGHTLIFE PROMOTER", "RESIDENT DJ", "DANCE FLOOR REGULAR"]
            positions = [Vector3(-7.2, 0.0, -5.8), Vector3(-5.0, 0.0, 2.4), Vector3(5.0, 0.0, 2.4)]
        "silk_club":
            roles = ["VIP HOST", "LIVE DJ", "EVENT PHOTOGRAPHER"]
            positions = [Vector3(-7.2, 0.0, -5.8), Vector3(-5.0, 0.0, 2.4), Vector3(5.0, 0.0, 2.4)]
        "megadome", "festival_park":
            roles = ["EVENT COORDINATOR", "SECURITY STEWARD", "MERCH VENDOR"]
            positions = [Vector3(-7.2, 0.0, -5.8), Vector3(-5.0, 0.0, 2.4), Vector3(5.0, 0.0, 2.4)]
        "casino":
            roles = ["CASINO HOST", "TABLE DEALER", "VIP FLOOR MANAGER", "VIP SOCIALITE", "FASHION GUEST", "COCKTAIL GUEST", "HIGH-ROLLER GUEST", "LOUNGE GUEST", "NIGHTLIFE GUEST"]
            positions = [Vector3(-7.2, 0.0, -5.8), Vector3(-5.0, 0.0, 2.4), Vector3(5.0, 0.0, 2.4), Vector3(-8.0, 0.0, 6.0), Vector3(8.0, 0.0, 6.0), Vector3(-2.0, 0.0, 7.0), Vector3(2.0, 0.0, -7.0), Vector3(-8.0, 0.0, -1.0), Vector3(8.0, 0.0, -1.0)]
        "velvet_circuit":
            roles = ["DOOR HOST", "STAGE PERFORMER", "STAGE PERFORMER", "VIP HOST", "SECURITY", "BARTENDER", "GUEST", "VIP SOCIALITE", "NIGHTLIFE GUEST", "DANCE FLOOR GUEST", "LOUNGE GUEST", "FASHION GUEST"]
            positions = [Vector3(0.0, 0.0, 25.0), Vector3(-9.0, 0.0, -13.0), Vector3(9.0, 0.0, -13.0), Vector3(-26.0, 0.0, 4.0), Vector3(26.0, 0.0, 4.0), Vector3(0.0, 0.0, 23.0), Vector3(0.0, 0.0, 7.0), Vector3(-30.0, 0.0, -12.0), Vector3(30.0, 0.0, -12.0), Vector3(-20.0, 0.0, 18.0), Vector3(20.0, 0.0, 18.0), Vector3(0.0, 0.0, 12.0)]
        "massage_spa":
            roles = ["SPA RECEPTIONIST", "MASSAGE THERAPIST", "MASSAGE THERAPIST", "WELLNESS GUEST", "WELLNESS GUEST"]
            positions = [Vector3(-7.2, 0.0, -5.8), Vector3(-6.0, 0.0, 2.0), Vector3(6.0, 0.0, 2.0), Vector3(-7.0, 0.0, -1.0), Vector3(7.0, 0.0, -1.0)]
        "residence":
            roles = ["HOMEOWNER", "NEIGHBOR", "HOUSE GUEST"]
            positions = [Vector3(-7.2, 0.0, -5.8), Vector3(-5.0, 0.0, 2.4), Vector3(5.0, 0.0, 2.4)]
        "drug_house":
            roles = ["LOOKOUT", "GANG MEMBER", "GANG MEMBER", "RUNNER", "OCCUPANT"]
            positions = [Vector3(-7.2, 0.0, -5.8), Vector3(-5.0, 0.0, 2.4), Vector3(5.0, 0.0, 2.4), Vector3(-7.0, 0.0, 6.0), Vector3(7.0, 0.0, 6.0)]
        "eclipse_house":
            roles = ["FRONT DESK HOST", "HOUSE MANAGER", "LOUNGE HOST", "ADULT GUEST", "ADULT GUEST", "ADULT GUEST", "SECURITY"]
            positions = [Vector3(0.0, 0.0, 7.0), Vector3(-7.0, 0.0, -6.0), Vector3(7.0, 0.0, -5.0), Vector3(-7.0, 0.0, 1.0), Vector3(7.0, 0.0, 1.0), Vector3(0.0, 0.0, -1.0), Vector3(9.0, 0.0, 7.0)]
        "jail":
            roles = ["CORRECTIONS OFFICER", "BOOKING CLERK", "INMATE", "INMATE", "INMATE"]
            positions = [Vector3(-18.0, 0.0, 10.0), Vector3(-12.0, 0.0, -10.0), Vector3(-12.0, 0.0, -3.0), Vector3(0.0, 0.0, -3.0), Vector3(12.0, 0.0, -3.0)]
        "azure_estate", "palm_mansion", "pearl_palace":
            roles = ["ESTATE CONCIERGE", "PRIVATE CHEF", "YACHT CAPTAIN", "HOUSE MANAGER", "POOL ATTENDANT", "RESIDENT GUEST", "VIP GUEST", "SECURITY DETAIL"]
            positions = [Vector3(-7.2, 0.0, -5.8), Vector3(18.0, 0.0, 3.0), Vector3(29.0, 0.0, -22.0), Vector3(7.0, 0.0, -5.0), Vector3(0.0, 0.0, -23.0), Vector3(-19.0, 0.0, 4.0), Vector3(19.0, 0.0, 4.0), Vector3(34.0, 0.0, 20.0)]
        "grand_hotel":
            roles = ["CONCIERGE", "LOUNGE GUEST", "POOL ATTENDANT", "HOTEL SECURITY", "TRAVELER", "BELL ATTENDANT", "VIP GUEST", "POOL LOUNGER", "FASHION GUEST", "TRAVEL GUEST", "LOUNGE SOCIALITE", "ROOFTOP GUEST"]
            positions = [Vector3(-7.2, 0.0, -5.8), Vector3(-22.0, 0.0, 10.0), Vector3(22.0, 0.0, 10.0), Vector3(30.0, 0.0, 20.0), Vector3(12.0, 0.0, 12.0), Vector3(-12.0, 0.0, 12.0), Vector3(-28.0, 0.0, -10.0), Vector3(28.0, 0.0, -10.0), Vector3(-12.0, 0.0, 24.0), Vector3(0.0, 0.0, 24.0), Vector3(12.0, 0.0, 24.0), Vector3(0.0, 0.0, 8.0)]
    for index in range(roles.size()):
        var person := Node3D.new()
        person.name = "InteriorPerson_" + str(index) + "_" + roles[index].replace(" ", "")
        person.position = positions[index]
        person.set_meta("base_y", positions[index].y)
        person.set_meta("wander_origin", positions[index])
        person.set_meta("wander_radius", 0.0 if index == 0 else 0.42)
        person.set_meta("idle_phase", float(index) * 2.1 + float(location.hash() % 17))
        person.set_meta("business_location", location)
        person.set_meta("is_business_contact", index == 0)
        if index > 0:
            person.set_meta("customer_state", "BROWSING")
            person.set_meta("customer_state_remaining", 3.5 + float(index) * 0.8)
            person.set_meta("customer_state_transitions", 0)
            person.set_meta("customer_slot", index - 1)
            person.set_meta("customer_target", positions[index])
        var guest_style := location in ["grand_hotel", "casino", "velvet_circuit"] and index >= 6
        var guest_palette := [Color(0.82, 0.22, 0.48), Color(0.12, 0.68, 0.76), Color(0.78, 0.55, 0.22), Color(0.42, 0.28, 0.78), Color(0.16, 0.62, 0.42), Color(0.82, 0.38, 0.24)]
        var uniform_color := accent if index == 0 else guest_palette[(index - 6) % guest_palette.size()] if guest_style else Color(0.12 + float(index) * 0.08, 0.16, 0.24 + float(index) * 0.06)
        var torso := MeshInstance3D.new()
        torso.name = "Torso"
        var torso_mesh := CapsuleMesh.new()
        torso_mesh.radius = 0.25
        torso_mesh.height = 0.92
        torso.mesh = torso_mesh
        torso.position.y = 0.82
        torso.material_override = _mat(uniform_color, index == 0)
        person.add_child(torso)
        for limb_name in ["ArmLeft", "ArmRight", "LegLeft", "LegRight"]:
            var limb := MeshInstance3D.new()
            limb.name = limb_name
            var limb_mesh := CapsuleMesh.new()
            limb_mesh.radius = 0.09 if limb_name.begins_with("Leg") else 0.075
            limb_mesh.height = 0.72 if limb_name.begins_with("Leg") else 0.58
            limb.mesh = limb_mesh
            if limb_name == "ArmLeft":
                limb.position = Vector3(-0.31, 0.98, 0.0)
                limb.rotation.z = -0.22
            elif limb_name == "ArmRight":
                limb.position = Vector3(0.31, 0.98, 0.0)
                limb.rotation.z = 0.22
            elif limb_name == "LegLeft":
                limb.position = Vector3(-0.13, 0.34, 0.0)
            else:
                limb.position = Vector3(0.13, 0.34, 0.0)
            limb.material_override = _mat(uniform_color.darkened(0.18))
            person.add_child(limb)
        var head := MeshInstance3D.new()
        head.name = "Head"
        var head_mesh := SphereMesh.new()
        head_mesh.radius = 0.23
        head_mesh.height = 0.46
        head.mesh = head_mesh
        head.position.y = 1.52
        head.material_override = _mat(Color(0.58 + float(index) * 0.08, 0.38 + float(index) * 0.05, 0.28 + float(index) * 0.04))
        person.add_child(head)
        if guest_style:
            var hair := MeshInstance3D.new()
            hair.name = "StyledHair"
            var hair_mesh := SphereMesh.new()
            hair_mesh.radius = 0.245
            hair_mesh.height = 0.32
            hair.mesh = hair_mesh
            hair.position = Vector3(0.0, 1.69, 0.045)
            var hair_colors := [Color(0.08, 0.045, 0.035), Color(0.32, 0.12, 0.055), Color(0.68, 0.42, 0.16), Color(0.12, 0.1, 0.18)]
            hair.material_override = _mat(hair_colors[(index - 6) % hair_colors.size()])
            person.add_child(hair)
            var outfit_detail := MeshInstance3D.new()
            outfit_detail.name = "EveningWearDetail"
            var detail_mesh := BoxMesh.new()
            detail_mesh.size = Vector3(0.12, 0.58, 0.29)
            outfit_detail.mesh = detail_mesh
            outfit_detail.position = Vector3(0.0, 0.92, -0.19)
            outfit_detail.material_override = _mat(accent.lightened(0.22), true)
            person.add_child(outfit_detail)
        var badge := MeshInstance3D.new()
        badge.name = "UniformBadge"
        var badge_mesh := BoxMesh.new()
        badge_mesh.size = Vector3(0.12, 0.16, 0.035)
        badge.mesh = badge_mesh
        badge.position = Vector3(0.13, 1.0, -0.235)
        badge.material_override = _mat(accent, true)
        person.add_child(badge)
        var label := Label3D.new()
        label.name = "RoleLabel"
        label.text = roles[index]
        label.position.y = 2.0
        label.font_size = 18
        label.modulate = Color(1.0, 0.82, 0.92) if guest_style else accent.lightened(0.2)
        label.outline_size = 4
        person.add_child(label)
        room.add_child(person)
        interior_people.append(person)

func _update_customer_activity(person: Node3D, delta: float) -> void:
    # Ambient customers visibly cycle through a small shopping journey. These
    # are presentation-only transactions: they never spend the player's money
    # or mutate inventory behind the player's back.
    var remaining := float(person.get_meta("customer_state_remaining", 3.5)) - delta
    var state := str(person.get_meta("customer_state", "BROWSING"))
    var transitions := int(person.get_meta("customer_state_transitions", 0))
    var state_order := ["BROWSING", "QUEUING", "BEING SERVED", "LEAVING"]
    var durations := {"BROWSING": 3.5, "QUEUING": 2.4, "BEING SERVED": 3.0, "LEAVING": 2.0}
    var safety := 0
    while remaining <= 0.0 and safety < 8:
        safety += 1
        var current_index := state_order.find(state)
        state = state_order[(current_index + 1) % state_order.size()]
        remaining += float(durations[state])
        transitions += 1
    person.set_meta("customer_state", state)
    person.set_meta("customer_state_remaining", remaining)
    person.set_meta("customer_state_transitions", transitions)
    var origin: Vector3 = person.get_meta("wander_origin", person.position)
    var slot := int(person.get_meta("customer_slot", 0))
    var target := origin
    match state:
        "QUEUING":
            target = Vector3(-0.8 + float(slot) * 1.4, origin.y, -2.7)
        "BEING SERVED":
            target = Vector3(-0.55 + float(slot) * 1.1, origin.y, -3.45)
        "LEAVING":
            target = Vector3(-0.9 + float(slot) * 1.8, origin.y, 6.2)
    person.set_meta("customer_target", target)
    var role_label := person.get_node_or_null("RoleLabel")
    if role_label is Label3D:
        role_label.text = state


func _build_location_dressing(room: Node3D, location: String, accent: Color) -> void:
    # Layered architectural details make each reusable room read as a distinct
    # commercial space instead of the same empty box with a different sign.
    _box(room, "CeilingLightStrip", Vector3(0.0, 3.82, 0.0), Vector3(14.0, 0.06, 0.12), accent, false, true)
    _box(room, "RearWallDisplay", Vector3(0.0, 2.25, -8.68), Vector3(7.0, 0.72, 0.08), accent.darkened(0.25), false, true)
    _box(room, "WelcomeMat", Vector3(0.0, 0.025, 5.4), Vector3(5.0, 0.05, 2.2), accent.darkened(0.55), false, true)
    match location:
        "harbor_control":
            for terminal_index in range(3):
                var terminal_x := -5.0 + float(terminal_index) * 5.0
                _box(room, "HarborConsole_" + str(terminal_index), Vector3(terminal_x, 1.1, -2.0), Vector3(2.2, 2.2, 1.0), Color(0.015, 0.12, 0.18), false, true)
                _box(room, "HarborConsoleScreen_" + str(terminal_index), Vector3(terminal_x, 2.0, -2.55), Vector3(1.7, 0.72, 0.08), accent, false, true)
            _box(room, "HarborRadarTable", Vector3(0.0, 0.82, 3.0), Vector3(6.0, 1.5, 4.0), Color(0.04, 0.16, 0.2), false, true)
            _box(room, "HarborSecurityGate", Vector3(0.0, 1.5, -7.8), Vector3(8.0, 3.0, 0.18), Color(0.8, 0.22, 0.12), false, true)
            var harbor_log := Label3D.new()
            harbor_log.text = "ARCHIVE NODE 07 • BEACON TELEMETRY\nSECURITY GRID OFFLINE • Q TO RECOVER LOGS"
            harbor_log.position = Vector3(0.0, 3.1, -8.45)
            harbor_log.font_size = 20
            harbor_log.modulate = accent
            room.add_child(harbor_log)
        "azure_estate", "palm_mansion", "pearl_palace":
            _box(room, "MansionGrandStaircase", Vector3(0.0, 1.1, 2.0), Vector3(12.0, 2.2, 4.0), accent, true)
            _box(room, "MansionLivingSofa", Vector3(-19.0, 0.65, 4.0), Vector3(12.0, 1.3, 3.0), Color(0.18, 0.22, 0.3), false)
            _box(room, "MansionGlassCoffeeTable", Vector3(-19.0, 0.9, 0.0), Vector3(8.0, 0.25, 2.0), Color(0.12, 0.42, 0.55), false, true)
            _box(room, "MansionDiningTable", Vector3(18.0, 1.0, 3.0), Vector3(12.0, 0.3, 4.0), Color(0.28, 0.2, 0.16), false)
            _box(room, "MansionKitchenIsland", Vector3(18.0, 0.7, -8.0), Vector3(10.0, 1.4, 3.0), Color(0.16, 0.22, 0.28), false)
            _box(room, "MansionBedroomBed", Vector3(-22.0, 0.5, -18.0), Vector3(10.0, 1.0, 8.0), Color(0.34, 0.28, 0.48), false)
            _box(room, "MansionIndoorPool", Vector3(0.0, 0.2, -23.0), Vector3(18.0, 0.2, 7.0), Color(0.02, 0.48, 0.72), false, true)
            _box(room, "MansionCinemaScreen", Vector3(0.0, 4.0, 25.0), Vector3(18.0, 8.0, 0.25), Color(0.12, 0.82, 1.0), false, true)
            _box(room, "MansionGarageDisplay", Vector3(29.0, 0.8, -22.0), Vector3(12.0, 1.6, 8.0), Color(0.12, 0.18, 0.25), false, true)
        "clothing":
            for rack_index in range(3):
                var rack_x := -6.5 + float(rack_index) * 6.5
                _box(room, "ClothingRack_" + str(rack_index), Vector3(rack_x, 1.45, 2.0), Vector3(0.16, 2.8, 0.16), Color(0.42, 0.52, 0.64))
                _box(room, "RackRail_" + str(rack_index), Vector3(rack_x, 2.65, 2.0), Vector3(2.6, 0.1, 0.1), accent, false, true)
                for hanger_index in range(4):
                    var garment_color := [Color(0.08, 0.72, 0.9), Color(0.88, 0.12, 0.38), Color(0.72, 0.52, 0.18), Color(0.36, 0.82, 0.52)][(hanger_index + rack_index) % 4]
                    _box(room, "Garment_" + str(rack_index) + "_" + str(hanger_index), Vector3(rack_x - 0.9 + float(hanger_index) * 0.6, 1.85, 2.0), Vector3(0.48, 1.2, 0.12), garment_color, false, true)
        "tech":
            for terminal_index in range(3):
                var terminal_x := -6.0 + float(terminal_index) * 6.0
                _box(room, "TechTerminal_" + str(terminal_index), Vector3(terminal_x, 1.15, 2.2), Vector3(1.5, 2.3, 0.8), Color(0.025, 0.09, 0.14), false, true)
                _box(room, "TerminalScreen_" + str(terminal_index), Vector3(terminal_x, 2.0, 1.76), Vector3(1.18, 0.72, 0.06), accent, false, true)
        "clinic":
            for bed_index in range(2):
                var bed_x := -5.0 + float(bed_index) * 10.0
                _box(room, "MedicalBed_" + str(bed_index), Vector3(bed_x, 0.55, 2.5), Vector3(3.0, 0.3, 4.0), Color(0.58, 0.72, 0.78))
                _box(room, "MedicalPillow_" + str(bed_index), Vector3(bed_x, 0.78, 1.1), Vector3(1.3, 0.18, 0.8), Color(0.82, 0.9, 0.92))
                _box(room, "MedicalMonitor_" + str(bed_index), Vector3(bed_x + 2.1, 1.6, 1.4), Vector3(0.12, 2.2, 0.9), accent, false, true)
        "black_market":
            for crate_index in range(4):
                var crate_x := -7.0 + float(crate_index % 2) * 14.0
                var crate_z := -1.0 + float(crate_index / 2) * 5.0
                _box(room, "SupplyCrate_" + str(crate_index), Vector3(crate_x, 0.55, crate_z), Vector3(2.2, 1.1, 1.8), Color(0.12, 0.14, 0.19))
                _box(room, "CrateMark_" + str(crate_index), Vector3(crate_x, 1.13, crate_z), Vector3(1.3, 0.035, 0.08), accent, false, true)
        "safehouse":
            _box(room, "SafehouseBedFrame", Vector3(-5.0, 0.35, 1.8), Vector3(4.0, 0.7, 6.0), Color(0.08, 0.12, 0.19))
            _box(room, "SafehouseMattress", Vector3(-5.0, 0.78, 1.8), Vector3(3.7, 0.22, 5.7), Color(0.22, 0.34, 0.48))
            _box(room, "SafehousePillow", Vector3(-5.0, 0.94, -0.25), Vector3(2.1, 0.18, 1.0), Color(0.72, 0.82, 0.9))
            _box(room, "SafehouseLocker", Vector3(7.0, 1.2, -1.5), Vector3(2.2, 2.4, 1.1), Color(0.08, 0.18, 0.22), false, true)
            _box(room, "BusinessUpgradeTerminal", Vector3(5.0, 1.05, -4.0), Vector3(2.0, 2.1, 0.55), Color(0.02, 0.65, 0.9), false, true)
            _box(room, "BusinessStaffTerminal", Vector3(5.0, 1.05, 4.0), Vector3(2.0, 2.1, 0.55), Color(0.08, 0.8, 0.45), false, true)
            var upgrade_label := Label3D.new()
            upgrade_label.text = "BUSINESS UPGRADES" + "\\n" + "INTERACT TO IMPROVE"
            upgrade_label.position = Vector3(5.0, 2.55, -4.0)
            upgrade_label.font_size = 17
            upgrade_label.modulate = Color(0.2, 0.85, 1.0)
            room.add_child(upgrade_label)
            var staff_label := Label3D.new()
            staff_label.text = "STAFF RECRUITMENT" + "\\n" + "INTERACT TO HIRE"
            staff_label.position = Vector3(5.0, 2.55, 4.0)
            staff_label.font_size = 17
            staff_label.modulate = Color(0.2, 1.0, 0.62)
            room.add_child(staff_label)
            _box(room, "SafehouseWindow", Vector3(0.0, 2.25, -8.68), Vector3(5.5, 1.0, 0.08), accent, false, true)
        "arcade":
            for machine_index in range(5):
                var machine_x := -8.0 + float(machine_index) * 4.0
                _box(room, "ArcadeCabinet_" + str(machine_index), Vector3(machine_x, 1.2, 2.2), Vector3(1.5, 2.4, 1.0), Color(0.035, 0.06, 0.12), false, true)
                _box(room, "ArcadeScreen_" + str(machine_index), Vector3(machine_x, 1.75, 1.66), Vector3(1.05, 0.72, 0.06), accent, false, true)
        "nightclub":
            _box(room, "DanceFloor", Vector3(0.0, 0.06, 2.0), Vector3(10.0, 0.12, 7.0), accent.darkened(0.5), false, true)
            for beam_index in range(4):
                var beam_x := -6.0 + float(beam_index) * 4.0
                _box(room, "ClubLight_" + str(beam_index), Vector3(beam_x, 3.4, -1.0), Vector3(0.16, 0.16, 5.0), accent, false, true)
        "garage":
            for bay_index in range(2):
                var bay_x := -5.0 + float(bay_index) * 10.0
                _box(room, "GarageLift_" + str(bay_index), Vector3(bay_x, 0.12, 2.0), Vector3(5.0, 0.24, 7.0), Color(0.16, 0.18, 0.22), false, true)
                _box(room, "ToolWall_" + str(bay_index), Vector3(bay_x, 1.5, -7.2), Vector3(4.0, 2.6, 0.18), accent, false, true)
        "food_hall":
            for table_index in range(3):
                var table_x := -6.0 + float(table_index) * 6.0
                _box(room, "FoodCounter_" + str(table_index), Vector3(table_x, 0.65, 2.0), Vector3(4.0, 1.3, 1.5), accent, false, true)
        "gallery":
            for art_index in range(4):
                var art_x := -7.5 + float(art_index) * 5.0
                _box(room, "ArtPanel_" + str(art_index), Vector3(art_x, 2.0, -8.55), Vector3(3.0, 2.2, 0.12), accent if art_index % 2 == 0 else accent.lightened(0.25), false, true)
        "volt_club", "silk_club":
            _box(room, "DanceFloor", Vector3(0.0, 0.06, 0.0), Vector3(12.0, 0.12, 8.0), accent.darkened(0.55), false, true)
            _box(room, "DJBooth", Vector3(0.0, 0.9, -6.0), Vector3(8.0, 1.8, 1.5), accent, false, true)
            for speaker_x in [-9.0, 9.0]:
                _box(room, "ClubSpeaker_" + str(speaker_x), Vector3(speaker_x, 1.8, -5.5), Vector3(1.2, 3.6, 1.0), Color(0.025, 0.035, 0.06), false, true)
            for beam_x in [-5.0, 0.0, 5.0]:
                _box(room, "ClubLight_" + str(beam_x), Vector3(beam_x, 3.5, 0.0), Vector3(0.22, 0.12, 5.0), accent, false, true)
        "megadome", "festival_park":
            _box(room, "EventStage", Vector3(0.0, 0.8, -22.0), Vector3(30.0, 1.6, 8.0), accent, true, true)
            _box(room, "MainScreen", Vector3(0.0, 8.0, -27.0), Vector3(28.0, 12.0, 0.5), Color(0.015, 0.025, 0.045), false, true)
            _box(room, "ArenaFloor", Vector3(0.0, 0.08, 0.0), Vector3(36.0, 0.16, 24.0), accent.darkened(0.65), false, true)
            for tier in range(4):
                var tier_y := 1.2 + float(tier) * 1.15
                for side in [-1.0, 1.0]:
                    _box(room, "ArenaSeat_" + str(tier) + "_" + str(side), Vector3(side * (23.0 + float(tier) * 2.0), tier_y, 0.0), Vector3(8.0, 0.7, 48.0), accent.darkened(0.25 + float(tier) * 0.08), false, true)
        "residence":
            _box(room, "LivingRoomSofa", Vector3(-4.0, 0.65, -1.0), Vector3(6.0, 1.3, 2.0), Color(0.24, 0.3, 0.38))
            _box(room, "CoffeeTable", Vector3(-4.0, 0.42, 2.0), Vector3(3.2, 0.18, 1.6), Color(0.34, 0.22, 0.14))
            _box(room, "Television", Vector3(-4.0, 2.0, -8.1), Vector3(4.0, 2.2, 0.18), Color(0.06, 0.22, 0.3), false, true)
            _box(room, "KitchenIsland", Vector3(6.0, 0.62, -3.0), Vector3(5.0, 1.2, 2.0), Color(0.28, 0.3, 0.34))
            _box(room, "KitchenCabinets", Vector3(6.0, 1.6, -7.5), Vector3(7.0, 2.4, 1.0), Color(0.18, 0.22, 0.28))
            _box(room, "DiningTable", Vector3(5.0, 0.7, 4.5), Vector3(4.0, 0.2, 2.5), Color(0.42, 0.28, 0.16))
            _box(room, "BedroomBed", Vector3(-6.0, 0.55, 6.0), Vector3(4.0, 0.35, 5.0), Color(0.2, 0.32, 0.46))
            _box(room, "BedroomHeadboard", Vector3(-6.0, 1.2, 3.45), Vector3(4.2, 1.5, 0.25), Color(0.28, 0.18, 0.14))
            _box(room, "Wardrobe", Vector3(8.0, 1.5, 5.8), Vector3(2.0, 3.0, 2.0), Color(0.22, 0.18, 0.16))
        "drug_house":
            _box(room, "StashHouseWorkTable", Vector3(0.0, 0.72, -1.5), Vector3(7.0, 1.4, 2.5), Color(0.12, 0.1, 0.12))
            for crate_index in range(5):
                var crate_x := -8.0 + float(crate_index % 3) * 8.0
                var crate_z := 4.0 + float(crate_index / 3) * 3.0
                _box(room, "SealedContrabandCrate_" + str(crate_index), Vector3(crate_x, 0.7, crate_z), Vector3(2.5, 1.4, 2.0), Color(0.16, 0.12, 0.13))
                _box(room, "EvidenceTag_" + str(crate_index), Vector3(crate_x, 1.43, crate_z), Vector3(0.9, 0.04, 0.12), accent, false, true)
            _box(room, "SecurityMonitorWall", Vector3(0.0, 2.6, -8.4), Vector3(6.0, 2.4, 0.18), accent, false, true)
            _box(room, "LookoutDesk", Vector3(-7.0, 0.6, -5.5), Vector3(3.0, 1.2, 1.6), Color(0.08, 0.1, 0.12))
        "eclipse_house":
            _box(room, "ReceptionCounter", Vector3(0.0, 0.72, 7.0), Vector3(9.0, 1.4, 1.6), Color(0.12, 0.06, 0.1), false, true)
            _box(room, "ReceptionDisplay", Vector3(0.0, 2.0, 6.1), Vector3(4.0, 1.2, 0.12), accent, false, true)
            _box(room, "MainLoungeSofa", Vector3(-5.0, 0.65, -1.0), Vector3(6.0, 1.3, 2.0), Color(0.22, 0.08, 0.14))
            _box(room, "LoungeCoffeeTable", Vector3(-5.0, 0.4, 1.0), Vector3(3.0, 0.18, 1.4), Color(0.42, 0.28, 0.16))
            _box(room, "RefreshmentBar", Vector3(6.0, 0.65, -5.0), Vector3(7.0, 1.3, 1.6), Color(0.08, 0.1, 0.16), false, true)
            for suite_index in range(3):
                var suite_x := -7.0 + float(suite_index) * 7.0
                _box(room, "PrivateSuiteDoor_" + str(suite_index), Vector3(suite_x, 1.5, -8.55), Vector3(3.2, 3.0, 0.18), Color(0.18, 0.08, 0.13), false, true)
                _box(room, "SuiteLight_" + str(suite_index), Vector3(suite_x, 3.25, -8.3), Vector3(2.4, 0.12, 0.2), accent, false, true)
            _box(room, "HouseRulesDisplay", Vector3(0.0, 2.0, -8.35), Vector3(4.8, 1.0, 0.12), Color(0.3, 0.12, 0.18), false, true)
        "jail":
            _box(room, "BookingDesk", Vector3(-13.0, 0.72, 9.0), Vector3(10.0, 1.4, 2.0), Color(0.12, 0.18, 0.24))
            _box(room, "BookingScreen", Vector3(-13.0, 2.0, 8.0), Vector3(3.0, 1.4, 0.12), accent, false, true)
            for cell_index in range(3):
                var cell_x := -12.0 + float(cell_index) * 12.0
                _box(room, "CellBack_" + str(cell_index), Vector3(cell_x, 2.0, -10.0), Vector3(10.0, 4.0, 0.25), Color(0.22, 0.28, 0.34), true)
                _box(room, "CellSide_" + str(cell_index), Vector3(cell_x - 5.0, 2.0, -6.0), Vector3(0.25, 4.0, 8.0), Color(0.22, 0.28, 0.34), true)
                _box(room, "CellSideRight_" + str(cell_index), Vector3(cell_x + 5.0, 2.0, -6.0), Vector3(0.25, 4.0, 8.0), Color(0.22, 0.28, 0.34), true)
                for bar_index in range(5):
                    _box(room, "CellBar_" + str(cell_index) + "_" + str(bar_index), Vector3(cell_x - 4.0 + float(bar_index) * 2.0, 2.0, -2.0), Vector3(0.1, 4.0, 0.1), accent, false, true)
                _box(room, "CellBench_" + str(cell_index), Vector3(cell_x, 0.55, -7.0), Vector3(4.0, 0.3, 1.4), Color(0.32, 0.36, 0.4))
            _box(room, "GuardStation", Vector3(13.0, 0.7, 8.0), Vector3(7.0, 1.4, 2.0), Color(0.08, 0.13, 0.19))
        "massage_spa":
            for bed_index in range(3):
                var bed_x := -7.0 + float(bed_index) * 7.0
                _box(room, "MassageTable_" + str(bed_index), Vector3(bed_x, 0.62, 1.8), Vector3(3.6, 0.32, 5.0), Color(0.12, 0.22, 0.25), false, true)
                _box(room, "MassageHeadrest_" + str(bed_index), Vector3(bed_x, 0.83, -0.45), Vector3(1.1, 0.18, 0.8), Color(0.32, 0.48, 0.48))
                _box(room, "SpaTowel_" + str(bed_index), Vector3(bed_x, 0.82, 2.2), Vector3(2.8, 0.08, 2.4), Color(0.78, 0.88, 0.82))
                _box(room, "SpaPrivacyScreen_" + str(bed_index), Vector3(bed_x, 1.35, -2.0), Vector3(3.0, 2.7, 0.12), accent.darkened(0.45), false, true)
            _box(room, "SpaReceptionDesk", Vector3(0.0, 0.7, -5.8), Vector3(8.0, 1.4, 1.4), Color(0.04, 0.12, 0.14), false, true)
            _box(room, "SpaWaterFeature", Vector3(0.0, 0.55, 5.2), Vector3(5.0, 1.1, 1.0), Color(0.05, 0.35, 0.42), false, true)
            for light_x in [-7.0, 0.0, 7.0]:
                _box(room, "SpaLantern_" + str(light_x), Vector3(light_x, 3.35, -5.0), Vector3(0.6, 0.16, 0.6), accent, false, true)
        "casino":
            for slot_index in range(4):
                var slot_x := -8.0 + float(slot_index) * 5.3
                _box(room, "SlotCabinet_" + str(slot_index), Vector3(slot_x, 1.25, 2.6), Vector3(1.8, 2.5, 1.25), Color(0.035, 0.025, 0.07), false, true)
                _box(room, "SlotScreen_" + str(slot_index), Vector3(slot_x, 1.8, 1.94), Vector3(1.35, 0.8, 0.08), accent, false, true)
            for table_x in [-6.0, 6.0]:
                _box(room, "CasinoTable_" + str(table_x), Vector3(table_x, 0.9, -1.2), Vector3(5.0, 0.35, 3.4), Color(0.025, 0.32, 0.18), false, true)
                _box(room, "CasinoTableTrim_" + str(table_x), Vector3(table_x, 1.12, -1.2), Vector3(5.1, 0.08, 3.5), accent, false, true)
            _box(room, "VIPBar", Vector3(0.0, 0.8, -6.5), Vector3(10.0, 1.6, 1.2), Color(0.08, 0.06, 0.12), false, true)
            _box(room, "CasinoChandelier", Vector3(0.0, 3.55, 0.0), Vector3(12.0, 0.12, 0.12), accent, false, true)
            var game_names := ["ROULETTE • 25 CREDITS", "BLACKJACK • 25 CREDITS", "SLOTS • 25 CREDITS"]
            var game_positions := [Vector3(-6.0, 2.3, -3.2), Vector3(6.0, 2.3, -3.2), Vector3(6.0, 2.3, 1.4)]
            for sign_index in range(game_names.size()):
                var game_label := Label3D.new()
                game_label.text = game_names[sign_index]
                game_label.position = game_positions[sign_index]
                game_label.font_size = 15
                game_label.modulate = accent
                room.add_child(game_label)
        "grand_hotel":
            _box(room, "ReceptionDesk", Vector3(0.0, 0.9, -19.0), Vector3(22.0, 1.8, 2.0), accent, false, true)
            _box(room, "LobbyChandelier", Vector3(0.0, 9.0, -5.0), Vector3(12.0, 0.25, 12.0), accent, false, true)
            _box(room, "LobbyWaterFeature", Vector3(0.0, 0.18, 4.0), Vector3(12.0, 0.35, 8.0), Color(0.03, 0.42, 0.62), false, true)
            for wing in [-1.0, 1.0]:
                for suite_index in range(3):
                    var suite_x := wing * (24.0 + float(suite_index) * 1.5)
                    _box(room, "SuiteLounge_" + str(wing) + "_" + str(suite_index), Vector3(suite_x, 0.55, -5.0 + float(suite_index) * 11.0), Vector3(7.0, 1.1, 4.0), Color(0.16, 0.12, 0.2), false, true)
            _box(room, "SkyPool", Vector3(24.0, 0.12, 15.0), Vector3(22.0, 0.24, 14.0), Color(0.02, 0.45, 0.72), false, true)
            _box(room, "PoolRim", Vector3(24.0, 0.3, 15.0), Vector3(23.0, 0.12, 15.0), accent, false, true)
            for cabana_index in range(3):
                var cabana_x := 13.0 + float(cabana_index) * 10.0
                _box(room, "PoolCabana_" + str(cabana_index), Vector3(cabana_x, 1.7, 25.0), Vector3(7.0, 0.2, 4.0), accent, false, true)
        "velvet_circuit":
            _box(room, "MainStage", Vector3(0.0, 0.85, -21.0), Vector3(34.0, 1.7, 10.0), Color(0.07, 0.025, 0.07), true, true)
            _box(room, "StageApron", Vector3(0.0, 1.75, -15.7), Vector3(34.0, 0.18, 0.5), accent, false, true)
            for pole_x in [-10.0, 0.0, 10.0]:
                _box(room, "StageColumn_" + str(pole_x), Vector3(pole_x, 4.8, -21.0), Vector3(0.16, 6.0, 0.16), Color(0.82, 0.84, 0.92), false, true)
                _box(room, "StageSpotlight_" + str(pole_x), Vector3(pole_x, 8.0, -21.0), Vector3(1.6, 0.35, 1.6), accent, false, true)
            for booth_index in range(6):
                var booth_x := -30.0 + float(booth_index % 3) * 30.0
                var booth_z := -2.0 + float(booth_index / 3) * 15.0
                _box(room, "VIPBooth_" + str(booth_index), Vector3(booth_x, 0.65, booth_z), Vector3(12.0, 1.3, 5.0), Color(0.12, 0.025, 0.09), false, true)
                _box(room, "VIPBoothTrim_" + str(booth_index), Vector3(booth_x, 1.35, booth_z), Vector3(12.2, 0.12, 5.2), accent, false, true)
            _box(room, "MainBar", Vector3(0.0, 0.9, 26.0), Vector3(26.0, 1.8, 3.0), Color(0.035, 0.045, 0.09), false, true)
            _box(room, "BarLight", Vector3(0.0, 1.85, 24.35), Vector3(26.0, 0.12, 0.12), Color(0.08, 0.86, 1.0), false, true)
            for beam_index in range(8):
                var beam_x := -28.0 + float(beam_index) * 8.0
                _box(room, "CeilingBeam_" + str(beam_index), Vector3(beam_x, 10.8, -4.0), Vector3(0.25, 0.12, 34.0), accent, false, true)
            var club_notice := Label3D.new()
            club_notice.text = "21+ VENUE • STYLIZED LIVE SHOWS • RESPECT THE STAFF"
            club_notice.position = Vector3(0.0, 4.0, 28.5)
            club_notice.font_size = 20
            club_notice.modulate = accent
            room.add_child(club_notice)
        "rooftop":
            _box(room, "RooftopViewDeck", Vector3(0.0, 0.08, 2.0), Vector3(16.0, 0.16, 8.0), Color(0.08, 0.16, 0.2), false, true)
            for rail_x in [-8.0, 8.0]:
                _box(room, "ViewRail_" + str(rail_x), Vector3(rail_x, 1.1, 2.0), Vector3(0.16, 2.2, 8.0), accent, false, true)
        "dojo":
            for mat_index in range(3):
                var mat_x := -6.0 + float(mat_index) * 6.0
                _box(room, "TrainingMat_" + str(mat_index), Vector3(mat_x, 0.035, 2.2), Vector3(4.4, 0.07, 5.0), Color(0.08, 0.1, 0.14))
                _box(room, "MatTrim_" + str(mat_index), Vector3(mat_x, 0.08, -0.32), Vector3(4.4, 0.035, 0.08), accent, false, true)

func _play_casino_game(game_name: String) -> void:
    if not is_instance_valid(services):
        return
    var wager := 25
    var balance := int(services.get("credits"))
    if balance < wager:
        services.emit_signal("state_changed", "CASINO TABLE • " + str(wager) + " CITY CREDITS REQUIRED • YOUR BALANCE IS " + str(balance) + ".")
        return
    services.set("credits", balance - wager)
    var roll := randi_range(1, 100)
    var payout := 0
    if game_name == "SLOT MACHINES":
        payout = 150 if roll >= 96 else (50 if roll >= 76 else 0)
    elif game_name == "ROULETTE":
        payout = 100 if roll >= 91 else (50 if roll >= 66 else 0)
    else:
        payout = 100 if roll >= 86 else (50 if roll >= 61 else 0)
    if payout > 0:
        services.call("add_credits", payout, game_name + " PAYOUT")
        services.call("add_experience", 5)
        services.emit_signal("state_changed", game_name + " • WIN • WAGER 25 • PAYOUT " + str(payout) + " • NET " + str(payout - wager) + " CITY CREDITS.")
    else:
        services.emit_signal("state_changed", game_name + " • NO WIN • 25 CITY CREDITS USED • TRY ANOTHER TABLE IF YOU CHOOSE.")

func _get_location_welcome(location: String) -> String:
    match location:
        "clothing":
            return "STYLE CONSULTANT: Welcome in. New looks just landed—take your time."
        "tech":
            return "SYSTEMS TECH: Welcome to Nova Forge. Keep your hands clear of the live prototypes."
        "clinic":
            return "MEDIC: You're safe here. Let me know if you need treatment."
        "black_market":
            return "MARKET BROKER: No names, no pressure. Browse the stock and make your choice."
        "dojo":
            return "INSTRUCTOR: Respect the mat. Pick a discipline and put in the work."
        "safehouse":
            return "SAFEHOUSE SYSTEM: Secure room unlocked. Rest, recover and plan your next move."
        "arcade":
            return "ARCADE HOST: Tournament board is live. Step up and chase the city high score."
        "nightclub":
            return "PROMOTER: Welcome to Afterhours. The dance floor is open and the city is outside."
        "garage":
            return "MASTER MECHANIC: Pull into a bay. We build, tune and repair the machines that own the streets."
        "food_hall":
            return "FOOD HALL MANAGER: Grab a table, meet the neighborhood and refuel."
        "gallery":
            return "CURATOR: New city artists are on the walls. Take a look around."
        "rooftop":
            return "LOUNGE HOST: Best skyline view in Afterglow. Stay a while."
        "casino":
            return "CASINO HOST: Welcome to the House of Neon. Slots, roulette and blackjack are open. All wagers use fictional city credits."
        "velvet_circuit":
            return "DOOR HOST: Welcome to the Velvet Circuit. This is a fictional 21+ nightlife venue with live stage shows, VIP booths and a full bar. Keep it respectful and follow staff directions."
        "eclipse_house":
            return "FRONT DESK: Welcome to Eclipse House. This fictional 21+ adult hospitality venue has a lounge, private suites and house rules. All guests and staff are adults; interactions remain non-explicit and consensual."
        "azure_estate":
            return "ESTATE CONCIERGE: Welcome to Azure Crown. Your over-water residence includes a panoramic lounge, indoor pool, cinema and private yacht dock."
        "palm_mansion":
            return "ESTATE MANAGER: Palm Regalia is your private island-style mansion with a grand staircase, garden terrace and marina access."
        "pearl_palace":
            return "HOUSE AI: Neptune Pearl is online. Enjoy the ocean-view pool, private garage, cinema and secured yacht berth."
        "harbor_control":
            return "CONTROL SYSTEM: Emergency power restored. Recover the archived survey logs and identify who erased the harbor patrol network."
        _:
            return "Welcome inside."

func enter_location(location: String) -> void:
    if not room_positions.has(location) or not is_instance_valid(player):
        return
    if location == "safehouse" and (not is_instance_valid(services) or not (services.get("inventory") as Dictionary).get("property", []).has("Safehouse Key")):
        services.emit_signal("state_changed", "SAFEHOUSE LOCKED • PURCHASE A SAFEHOUSE KEY FROM THE TECH STORE OR UNDERGROUND EXCHANGE.")
        return
    _build_room(location)
    return_position = player.global_position
    active_location = location
    _refresh_shop_display(location)
    player.global_position = room_positions[location] + Vector3(0.0, 1.0, 1.0)
    player.velocity = Vector3.ZERO
    var welcome := _get_location_welcome(location)
    if is_instance_valid(services):
        services.emit_signal("state_changed", "ENTERED " + location.to_upper().replace("_", " ") + " • " + welcome + " • APPROACH THE COUNTER TO INTERACT.")
    else:
        print("Entered ", location, " • ", welcome)

func browse_shop_item(direction: int) -> bool:
    if active_location not in ["clothing", "tech", "black_market"]:
        return false
    var catalog: Array = STORE_CATALOGS.get(active_location, [])
    if catalog.is_empty():
        return false
    var index := int(shop_selection_index.get(active_location, 0))
    index = posmod(index + (1 if direction >= 0 else -1), catalog.size())
    shop_selection_index[active_location] = index
    pending_shop_purchase[active_location] = false
    _refresh_shop_display(active_location)
    if is_instance_valid(services):
        var item_name := str(catalog[index])
        var item: Dictionary = services.call("get_shop_item", item_name)
        services.emit_signal("state_changed", "BROWSING STOCK • " + item_name.to_upper() + " • " + str(item.get("price", 0)) + " CREDITS • " + str(item.get("purchase_status", "AVAILABLE")) + " • Q TO QUOTE / BUY.")
    return true

func _refresh_shop_display(location: String) -> void:
    if not shop_display_labels.has(location) or not is_instance_valid(services):
        return
    var catalog: Array = STORE_CATALOGS.get(location, [])
    if catalog.is_empty():
        return
    var index := int(shop_selection_index.get(location, 0)) % catalog.size()
    var item_name := str(catalog[index])
    var item: Dictionary = services.call("get_shop_item", item_name)
    if item.is_empty():
        return
    var discount := int(item.get("discount_percent", 0))
    var discount_line := "\n" + str(discount) + "% FACTION DISCOUNT" if discount > 0 else ""
    var label: Label3D = shop_display_labels[location]
    label.text = item_name.to_upper() + "\n" + str(item.get("price", 0)) + " CREDITS" + discount_line + "\n" + str(item.get("purchase_status", "AVAILABLE")) + "\n◀ / ▶ BROWSE • Q QUOTE / BUY"

func _interact_with_store_counter(location: String) -> void:
    if not is_instance_valid(services):
        return
    var catalog: Array = STORE_CATALOGS.get(location, [])
    if catalog.is_empty():
        return
    var index := int(shop_selection_index.get(location, 0)) % catalog.size()
    var item_name := str(catalog[index])
    var item: Dictionary = services.call("get_shop_item", item_name)
    if item.is_empty():
        services.emit_signal("state_changed", "STORE STOCK ERROR • " + item_name)
        return
    var price := int(item.get("price", 0))
    if not bool(pending_shop_purchase.get(location, false)):
        pending_shop_purchase[location] = true
        var quote_status := str(item.get("purchase_status", "AVAILABLE"))
        var discount := int(item.get("discount_percent", 0))
        var quote_text := " • " + str(discount) + "% FACTION DISCOUNT" if discount > 0 else ""
        services.emit_signal("state_changed", "STORE SELECTION • " + item_name.to_upper() + " • " + str(price) + " CREDITS" + quote_text + " • " + quote_status + " • INTERACT AGAIN TO BUY.")
        return
    pending_shop_purchase[location] = false
    var purchased := bool(services.call("purchase", item_name))
    # Always advance after a confirmed attempt. An owned item or insufficient
    # balance must not trap the player on the same catalog entry.
    shop_selection_index[location] = (index + 1) % catalog.size()
    _refresh_shop_display(location)
    if not purchased:
        services.emit_signal("state_changed", "PURCHASE NOT COMPLETED • " + item_name.to_upper() + " • NEXT ITEM READY TO BROWSE.")

func _get_next_managed_business(action: String) -> String:
    var owned: Array = services.get("inventory").get("property", [])
    var key := "business_upgrades" if action == "upgrade" else "business_employees"
    for business_name in ["Night Market Stall", "Skyline Noodle Bar"]:
        if owned.has(business_name) and int(services.get(key).get(business_name, 0)) < 3:
            return business_name
    return ""

func interact_inside() -> void:
    if active_location.is_empty() or not is_instance_valid(player):
        return
    var center: Vector3 = room_positions[active_location]
    if active_location == "harbor_control" and player.global_position.distance_to(center + Vector3(-5.0, 0.0, -2.0)) <= 3.5:
        var first_recovery := bool(services.call("record_harbor_control_recovery"))
        if first_recovery:
            services.call("add_experience", 90)
            services.call("add_credits", 500, "DEEP CURRENT ARCHIVE RECOVERY")
            services.emit_signal("state_changed", "DEEP CURRENT ARCHIVE RECOVERED • +90 XP • +500 CREDITS • SECURITY GRID MAP UNLOCKED. PRESS F8 FOR INTEL.")
        else:
            services.emit_signal("state_changed", "HARBOR ARCHIVE ALREADY COPIED • SECURITY GRID MAP STORED IN STORY INTEL.")
        return
    if active_location == "safehouse" and player.global_position.distance_to(center + Vector3(-5.0, 0.0, 1.8)) < 4.0:
        var current_health := float(services.get("health"))
        var maximum_health := float(services.get("max_health"))
        services.set("health", maximum_health)
        services.emit_signal("state_changed", "SAFEHOUSE REST COMPLETE • HEALTH RESTORED " + str(roundi(current_health)) + " → " + str(roundi(maximum_health)) + ".")
        return
    if active_location == "safehouse" and player.global_position.distance_to(center + Vector3(5.0, 0.0, -4.0)) < 3.5:
        services.call("upgrade_business", _get_next_managed_business("upgrade"))
        return
    if active_location == "safehouse" and player.global_position.distance_to(center + Vector3(5.0, 0.0, 4.0)) < 3.5:
        services.call("hire_business_employee", _get_next_managed_business("staff"))
        return
    if active_location == "grand_hotel" and player.global_position.distance_to(center + Vector3(24.0, 0.0, 15.0)) <= 6.0:
        var old_health := float(services.get("health"))
        var max_health := float(services.get("max_health"))
        services.set("health", minf(max_health, old_health + 15.0))
        services.call("add_experience", 20)
        services.emit_signal("state_changed", "GRAND HOTEL SKY POOL BREAK • +20 XP • HEALTH RESTORED BY " + str(roundi(float(services.get("health")) - old_health)) + ".")
        return
    if active_location in ["azure_estate", "palm_mansion", "pearl_palace"] and player.global_position.distance_to(center + Vector3(-22.0, 0.0, -18.0)) <= 5.0:
        var rest_health := float(services.get("health"))
        var rest_max := float(services.get("max_health"))
        services.set("health", rest_max)
        services.call("add_experience", 15)
        services.emit_signal("state_changed", "WATERFRONT ESTATE REST • +15 XP • HEALTH RESTORED BY " + str(roundi(rest_max - rest_health)) + ".")
        return
    if active_location in ["azure_estate", "palm_mansion", "pearl_palace"] and player.global_position.distance_to(center + Vector3(0.0, 0.0, -23.0)) <= 7.0:
        services.call("add_experience", 10)
        services.emit_signal("state_changed", "PRIVATE INFINITY POOL • ESTATE AMENITY VISITED • +10 XP.")
        return
    if active_location == "residence" and player.global_position.distance_to(center + Vector3(-6.0, 0.0, 6.0)) <= 3.5:
        var old_health := float(services.get("health"))
        var max_health := float(services.get("max_health"))
        services.set("health", minf(max_health, old_health + 20.0))
        services.emit_signal("state_changed", "HOME REST • HEALTH RESTORED BY " + str(roundi(float(services.get("health")) - old_health)) + ".")
        return
    if active_location == "drug_house" and player.global_position.distance_to(center + Vector3(0.0, 0.0, -1.5)) <= 4.0:
        services.emit_signal("state_changed", "REDLINE SAFE DEN • SEALED CONTRABAND CRATES LOGGED AS EVIDENCE • GANG ACTIVITY REPORTED. NO PLAYER TRAFFICKING OR CRAFTING.")
        return
    if active_location == "jail" and player.global_position.distance_to(center + Vector3(-13.0, 0.0, 9.0)) <= 5.0:
        services.call("settle_bail")
        return
    if active_location == "eclipse_house" and player.global_position.distance_to(center + Vector3(-5.0, 0.0, -1.0)) <= 4.0:
        if services.call("spend_credits", 120, "ECLIPSE HOUSE VIP LOUNGE RESERVATION"):
            services.call("add_experience", 25)
            services.call("change_faction_reputation", "Nightlife Circuit", 3)
            services.emit_signal("state_changed", "ECLIPSE HOUSE VIP RESERVATION CONFIRMED • +25 XP • NIGHTLIFE CIRCUIT REP +3.")
        return
    if active_location == "massage_spa":
        var treatment_points := [center + Vector3(-7.0, 0.0, 1.8), center + Vector3(0.0, 0.0, 1.8), center + Vector3(7.0, 0.0, 1.8)]
        for treatment_point in treatment_points:
            if player.global_position.distance_to(treatment_point) <= 3.2:
                if spa_treatment_cooldown > 0.0:
                    services.emit_signal("state_changed", "MIRAGE SPA RECOVERY IN PROGRESS • RETURN IN " + str(ceili(spa_treatment_cooldown)) + " SECONDS.")
                    return
                if is_instance_valid(services) and bool(services.call("spend_credits", 60, "MIRAGE SPA MASSAGE TREATMENT")):
                    var old_health := float(services.get("health"))
                    var max_health := float(services.get("max_health"))
                    services.set("health", minf(max_health, old_health + 35.0))
                    services.call("add_experience", 10)
                    spa_treatment_cooldown = 45.0
                    services.emit_signal("state_changed", "MIRAGE SPA TREATMENT COMPLETE • 60 CREDITS • +10 XP • HEALTH RESTORED BY " + str(roundi(float(services.get("health")) - old_health)) + " • 45 SECOND RECOVERY COOLDOWN.")
                return
    if active_location == "casino":
        var casino_games := [
            {"name": "SLOT MACHINES", "position": center + Vector3(6.0, 0.0, 2.6)},
            {"name": "ROULETTE", "position": center + Vector3(-6.0, 0.0, -1.2)},
            {"name": "BLACKJACK", "position": center + Vector3(6.0, 0.0, -1.2)}
        ]
        for game in casino_games:
            if player.global_position.distance_to(game["position"]) <= 3.2:
                _play_casino_game(str(game["name"]))
                return
    if player.global_position.distance_to(center + Vector3(0.0, 0.0, 7.0)) < 4.0:
        player.global_position = return_position
        player.velocity = Vector3.ZERO
        var previous := active_location
        active_location = ""
        if is_instance_valid(services):
            services.emit_signal("state_changed", "EXITED " + previous.to_upper().replace("_", " ") + ".")
        return
    for person in interior_people:
        if not is_instance_valid(person) or not bool(person.get_meta("is_business_contact", false)):
            continue
        if str(person.get_meta("business_location", "")) != active_location:
            continue
        if player.global_position.distance_to(person.global_position) <= 3.0:
            services.call("meet_business_contact", active_location)
            return
    if player.global_position.distance_to(center + Vector3(0.0, 0.0, -4.5)) > 6.0:
        if is_instance_valid(services):
            services.emit_signal("state_changed", "MOVE TO THE STAFF CONTACT, COUNTER OR EXIT PAD.")
        return
    match active_location:
        "clothing", "tech", "black_market":
            _interact_with_store_counter(active_location)
        "clinic":
            services.call("purchase_medical_treatment")
        "dojo":
            services.call("train_style", DOJO_STYLES[dojo_style_index])
            dojo_style_index = (dojo_style_index + 1) % DOJO_STYLES.size()
        "arcade":
            services.call("add_experience", 35)
            services.call("add_credits", 15, "ARCADE TOURNAMENT")
            services.emit_signal("state_changed", "ARCADE RUN COMPLETE • +35 XP • +15 CREDITS • TRY ANOTHER MACHINE.")
        "nightclub":
            services.call("record_city_event_visit")
            services.call("add_experience", 25)
            services.emit_signal("state_changed", "AFTERHOURS SOCIAL SET • +25 XP • CITY EVENT REPUTATION INCREASED.")
        "garage":
            services.call("add_experience", 30)
            services.emit_signal("state_changed", "GARAGE SESSION COMPLETE • +30 XP • YOUR VEHICLE SERVICE CONTACTS KNOW YOU.")
        "food_hall":
            var before_health := float(services.get("health"))
            services.set("health", minf(float(services.get("max_health")), before_health + 20.0))
            services.emit_signal("state_changed", "FOOD HALL BREAK • HEALTH RESTORED BY " + str(roundi(float(services.get("health")) - before_health)) + ".")
        "gallery":
            services.call("add_experience", 30)
            services.emit_signal("state_changed", "GALLERY WALK COMPLETE • +30 XP • LOCAL ART SCENE DISCOVERED.")
        "rooftop":
            services.call("record_city_event_visit")
            services.call("add_credits", 20, "ROOFTOP PHOTO COMMISSION")
            services.emit_signal("state_changed", "ROOFTOP PHOTO COMMISSION • +20 CREDITS • CITY EVENT LOG UPDATED.")
        "casino":
            services.call("record_city_event_visit")
            services.call("add_experience", 20)
            services.emit_signal("state_changed", "HOUSE OF NEON CASINO • +20 XP FOR DISCOVERING THE FLOOR. CHOOSE A GAME TABLE TO PLAY WITH CITY CREDITS.")
        "volt_club", "silk_club":
            services.call("record_city_event_visit")
            services.call("add_experience", 40)
            services.call("add_credits", 30, "NIGHTLIFE EVENT")
            services.emit_signal("state_changed", "CLUB NIGHT COMPLETE • +40 XP • +30 CREDITS • EVENT REPUTATION UP.")
        "megadome", "festival_park":
            services.call("record_city_event_visit")
            services.call("add_experience", 60)
            services.call("add_credits", 50, "MAJOR CITY EVENT")
            services.emit_signal("state_changed", "MAJOR EVENT ATTENDED • +60 XP • +50 CREDITS • CITYWIDE REPUTATION UP.")
        "grand_hotel":
            services.call("record_city_event_visit")
            services.call("add_experience", 35)
            services.call("add_credits", 25, "GRAND HOTEL VISIT")
            services.emit_signal("state_changed", "AFTERGLOW GRAND HOTEL CHECK-IN • +35 XP • +25 CREDITS • SKY POOL AND LOUNGE OPEN.")
