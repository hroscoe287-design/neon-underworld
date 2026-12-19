extends CharacterBody3D

## Original procedural NPC art direction: grounded open-world crowd variety,
## bold graphic-novel silhouettes, and optimistic/dystopian future-city details.
## No character is a recreation of a copyrighted game, comic, or real person.

var citizen_name: String = "Unknown"
var cultural_heritage: String = "Mixed and multi-heritage"
var district_name: String = "Neon Market"
var district_control_tier: String = "CONTESTED"
var district_social_chance: float = 0.58
var district_watchfulness: float = 0.0
var faction_standing: String = "UNKNOWN"
var weather_condition: String = "CLEAR"
var _weather_umbrella: Node3D
var occupation: String = "Resident"
var personality: String = "Friendly"
var temperament: String = "Calm"
var interest: String = "Music"
var background: String = "New to the district"
var faction: String = "Independent"
var style_archetype: String = "Streetwear"
var speech_profile: String = "Modern City Casual"
var slang_level: float = 0.45
var speech_cadence: String = "relaxed"
var home_position: Vector3
var work_position: Vector3
var social_position: Vector3
var relationship: float = 0.0
var routine_clock: float = 0.0
var schedule_offset: float = 0.0
var _last_routine_phase: int = -1
var destination: Vector3
var is_business_employee: bool = false
var employee_shift_phase: int = 0
var employee_workstation: Vector3 = Vector3.ZERO
var employee_break_position: Vector3 = Vector3.ZERO
var pause_timer: float = 0.0
var walk_speed: float = 1.5
var base_walk_speed: float = 1.5
var panic_timer: float = 0.0
var event_timer: float = 0.0
var body_color: Color = Color(0.2, 0.7, 0.9)
var skin_color: Color = Color(0.58, 0.39, 0.28)
var hair_color: Color = Color(0.08, 0.055, 0.045)
var accent_color: Color = Color(0.05, 0.8, 1.0)
var pants_color: Color = Color(0.08, 0.1, 0.16)
var memory: Array[String] = []
var known_player_actions: Dictionary = {"help": 0, "threaten": 0, "talk": 0}
var social_bonds: Dictionary = {}
var event_socialized_pairs: Dictionary = {}
var _gravity: float = 18.0
var _gait_clock: float = 0.0
var _idle_clock: float = 0.0
var _idle_turn: float = 0.0
var _movement_blend: float = 0.0
var _left_leg: Node3D
var _right_leg: Node3D
var _left_arm: Node3D
var _right_arm: Node3D
var _outfit_root: Node3D
var _head_pivot: Node3D
var _phone_prop: MeshInstance3D
var _activity_name: String = "look_around"
var _social_partner: Node3D
var _activity_timer: float = 0.0
var _event_social_scan_timer: float = 0.0
var _path_probe_timer: float = 0.0
var _stuck_check_timer: float = 0.0
var _stuck_duration: float = 0.0
var _stuck_recovery_timer: float = 0.0
var _stuck_recovery_side: float = 1.0
var _last_stuck_position: Vector3 = Vector3.ZERO
var _path_steering: Vector3 = Vector3.ZERO
var _crowd_steering: Vector3 = Vector3.ZERO
var _crowd_scan_cursor: int = 0
var crowd_registry: Array = []
var _activity_rng := RandomNumberGenerator.new()
var _rng := RandomNumberGenerator.new()

const HAIR_COLORS: Array[Color] = [
    Color(0.035, 0.025, 0.02), Color(0.16, 0.075, 0.035),
    Color(0.36, 0.19, 0.08), Color(0.62, 0.43, 0.2),
    Color(0.12, 0.14, 0.19), Color(0.48, 0.12, 0.25),
    Color(0.12, 0.42, 0.48), Color(0.72, 0.72, 0.76)
]
const SKIN_TONES: Array[Color] = [
    Color(0.96, 0.76, 0.61), Color(0.78, 0.54, 0.39),
    Color(0.58, 0.37, 0.25), Color(0.36, 0.22, 0.16),
    Color(0.88, 0.66, 0.49), Color(0.48, 0.31, 0.23),
    Color(0.72, 0.48, 0.34), Color(0.27, 0.17, 0.14)
]
const STYLE_NAMES: Array[String] = [
    "Streetwear", "Corporate Tech", "Neo-Retro", "Utility Worker",
    "Nightlife", "Skater", "Solar Nomad", "Chrome Minimalist",
    "Afrofuturist", "Analog Punk", "Transit Commuter", "Bio-Urban",
    "Rooftop Luxe", "Industrial Goth", "Retro Arcade", "Desert Runner",
    "Street Medic", "Metro Professional", "Synthwave Clubber", "Eco Builder",
    "Underground Racer", "Data Broker", "Community Organizer", "Harbor Workwear",
    "Neo Western", "DIY Inventor", "Quiet Academic", "Security Contractor",
    "Festival Nomad", "High-Fashion Experimental", "Neo-Han Tailoring",
    "Tartan Techwear", "Andean Future Utility", "Mediterranean Minimal",
    "Afro-Atlantic Futurism", "Desert Lightwear", "Arctic Modular",
    "Pacific Weave Tech", "Diaspora Street Couture", "Global Market Mix",
    "Neo-Baroque Formal", "Solarpunk Artisan", "Monsoon Commuter",
    "Future Folk Layering", "Cyber-Cowboy", "Transnational Clubwear",
    "Adaptive Everyday", "Ceremonial Future Formal",
    "Neo-Hip-Hop", "Luxury Rap Couture", "Rooftop DJ", "Streetball Icon",
    "Cyber Skater", "Metro Graffiti Artist", "Afrofuture Soundclash",
    "Chrome Sneakerhead", "Night Market Trendsetter", "Underground Producer",
    "Neo-Soul Stylist", "Afro-Tech Dancer", "Luxury Street Tailor",
    "Holo-Sports Athlete", "Rave Engineer", "Vintage Futurist",
    "Skate Crew Photographer", "Cybernetic B-Boy", "Indie Pop Star",
    "Midnight Courier", "Digital Fashion Designer", "Rooftop Athlete",
    "Afro-Tech Executive", "Neo-Tokyo Street Racer", "Solarpunk Gardener",
    "Underground Battle MC", "Hologram Street Artist", "Quantum Lab Casual",
    "Harbor Deckhand", "Transit Night Worker", "Vintage Vinyl Collector",
    "Luxury Minimalist", "Indie Film Crew", "Street Food Entrepreneur",
    "Climate Activist", "Cybersecurity Freelancer", "Rooftop Mechanic",
    "Festival Light Artist", "Community Sports Coach", "Future Folk Dancer",
    "Adaptive Techwear", "Arcade Regular", "Night Market Chef",
    "Modular Techwear", "Kinetic Tailoring", "Solar Festival Utility", "Harbor Luxe",
    "Analog Athletics", "Bioluminescent Streetwear", "Neo-Celtic Futurism", "Quantum Knitwear",
    "Chrome Workwear", "Sound-System Couture", "Urban Explorer Layers", "Adaptive Performance"
]
const ACCENTS: Array[Color] = [
    Color(0.05, 0.82, 1.0), Color(1.0, 0.12, 0.48),
    Color(0.72, 0.42, 1.0), Color(0.94, 0.72, 0.22),
    Color(0.18, 0.9, 0.55), Color(1.0, 0.38, 0.16),
    Color(0.82, 0.9, 0.96), Color(0.22, 0.52, 1.0)
]

func configure(profile_name: String, job: String, trait: String, mood: String, hobby: String, color: Color, home: Vector3, work: Vector3, social: Vector3, heritage: String = "Mixed and multi-heritage", district: String = "Neon Market") -> void:
    citizen_name = profile_name
    cultural_heritage = heritage
    district_name = district
    occupation = job
    personality = trait
    temperament = mood
    interest = hobby
    body_color = color
    home_position = home
    work_position = work
    social_position = social
    destination = work_position
    walk_speed = 1.0 + float(abs(profile_name.hash()) % 9) * 0.12
    if job in ["Courier", "Delivery rider", "Fitness coach", "Street racer", "Skater", "Jogger"]:
        walk_speed *= 1.28
    elif job in ["Elder", "Retired", "Accessibility assistant"]:
        walk_speed *= 0.78
    base_walk_speed = walk_speed
    _rng.seed = abs(profile_name.hash()) + 918273
    skin_color = SKIN_TONES[_rng.randi_range(0, SKIN_TONES.size() - 1)]
    hair_color = HAIR_COLORS[_rng.randi_range(0, HAIR_COLORS.size() - 1)]
    accent_color = ACCENTS[_rng.randi_range(0, ACCENTS.size() - 1)]
    pants_color = Color(clampf(body_color.r * 0.28, 0.025, 0.28), clampf(body_color.g * 0.28, 0.025, 0.3), clampf(body_color.b * 0.32, 0.035, 0.36))
    if _rng.randf() < 0.36:
        style_archetype = STYLE_NAMES[_rng.randi_range(48, STYLE_NAMES.size() - 1)]
    else:
        style_archetype = STYLE_NAMES[_rng.randi_range(0, 47)]
    _choose_speech_profile()
    faction = _choose_faction()
    background = _make_background()

func configure_business_employee(employer: String, role: String, shift_phase: int, workplace: Vector3) -> void:
    is_business_employee = true
    employee_shift_phase = posmod(shift_phase, 3)
    employee_workstation = workplace
    employee_break_position = workplace + Vector3(0.0, 0.0, 5.0 + float(employee_shift_phase) * 1.5)
    set_meta("business_employer", employer)
    set_meta("business_role", role)
    set_meta("employee_shift", ["DAY", "EVENING", "NIGHT"][employee_shift_phase])
    _choose_routine_destination()


func _ready() -> void:
    add_to_group("city_citizens")
    _build_appearance()
    _activity_rng.seed = abs(citizen_name.hash()) + 445566
    _activity_timer = _activity_rng.randf_range(1.0, 4.0)
    # Spread crowd social scans across frames instead of making every resident
    # inspect every other resident on the same frame.
    _event_social_scan_timer = float(abs(citizen_name.hash()) % 65) / 100.0
    schedule_offset = float(abs(citizen_name.hash()) % 1800)
    pause_timer = float(abs(citizen_name.hash()) % 8) * 0.4
    _choose_routine_destination()

func _material(color: Color, metallic: float = 0.0, glow: bool = false) -> StandardMaterial3D:
    var material := StandardMaterial3D.new()
    material.albedo_color = color
    material.roughness = 0.68
    material.metallic = metallic
    if glow:
        material.emission_enabled = true
        material.emission = color
        material.emission_energy_multiplier = 1.35
    return material

func _add_capsule(parent: Node3D, part_name: String, position: Vector3, radius: float, height: float, color: Color, metallic: float = 0.0) -> MeshInstance3D:
    var node := MeshInstance3D.new()
    node.name = part_name
    var mesh := CapsuleMesh.new()
    mesh.radius = radius
    mesh.height = height
    node.mesh = mesh
    node.position = position
    node.material_override = _material(color, metallic)
    parent.add_child(node)
    return node

func _add_box(parent: Node3D, part_name: String, position: Vector3, size: Vector3, color: Color, metallic: float = 0.0, glow: bool = false) -> MeshInstance3D:
    var node := MeshInstance3D.new()
    node.name = part_name
    var mesh := BoxMesh.new()
    mesh.size = size
    node.mesh = mesh
    node.position = position
    node.material_override = _material(color, metallic, glow)
    parent.add_child(node)
    return node

func _add_sphere(parent: Node3D, part_name: String, position: Vector3, scale_value: Vector3, color: Color) -> MeshInstance3D:
    var node := MeshInstance3D.new()
    node.name = part_name
    var mesh := SphereMesh.new()
    mesh.radius = 0.5
    mesh.height = 1.0
    node.mesh = mesh
    node.position = position
    node.scale = scale_value
    node.material_override = _material(color)
    parent.add_child(node)
    return node

func _build_appearance() -> void:
    var outfit := Node3D.new()
    outfit.name = "ProceduralOutfit"
    _outfit_root = outfit
    add_child(outfit)

    var body_height := _rng.randf_range(1.46, 1.94)
    var build_scale := _rng.randf_range(0.84, 1.18)
    var shoulder_width := _rng.randf_range(0.88, 1.2)
    var torso_width := _rng.randf_range(0.88, 1.16)
    var leg_width := _rng.randf_range(0.9, 1.12)
    outfit.scale = Vector3(build_scale, body_height / 1.68, build_scale)

    # Randomized proportions create varied silhouettes, not just recolored clones.
    _add_capsule(outfit, "Torso", Vector3(0.0, 0.98, 0.0), 0.32 * torso_width, 0.9, body_color)
    _add_capsule(outfit, "Shoulders", Vector3(0.0, 1.31, 0.0), 0.36 * shoulder_width, 0.28, body_color)
    
    _add_capsule(outfit, "Neck", Vector3(0.0, 1.48, 0.0), 0.105, 0.24, skin_color)
    var head_width := _rng.randf_range(0.84, 1.18)
    var head_height := _rng.randf_range(0.88, 1.2)
    var head_depth := _rng.randf_range(0.82, 1.16)
    _head_pivot = Node3D.new()
    _head_pivot.name = "HeadLookPivot"
    _head_pivot.position = Vector3(0.0, 1.75, 0.0)
    outfit.add_child(_head_pivot)
    _add_sphere(_head_pivot, "Head", Vector3.ZERO, Vector3(0.46 * head_width, 0.54 * head_height, 0.4 * head_depth), skin_color)
    _add_sphere(_head_pivot, "LeftEar", Vector3(-0.225 * head_width, -0.01, 0.0), Vector3(0.09, 0.14, 0.08), skin_color)
    _add_sphere(_head_pivot, "RightEar", Vector3(0.225 * head_width, -0.01, 0.0), Vector3(0.09, 0.14, 0.08), skin_color)
    _left_leg = _add_capsule(outfit, "LeftLeg", Vector3(-0.13, 0.39, 0.0), 0.115 * leg_width, 0.76, pants_color)
    _right_leg = _add_capsule(outfit, "RightLeg", Vector3(0.13, 0.39, 0.0), 0.115 * leg_width, 0.76, pants_color)
    _left_arm = _add_capsule(outfit, "LeftArm", Vector3(-0.39 * shoulder_width, 1.04, 0.0), 0.095 * shoulder_width, 0.72, body_color)
    _right_arm = _add_capsule(outfit, "RightArm", Vector3(0.39 * shoulder_width, 1.04, 0.0), 0.095 * shoulder_width, 0.72, body_color)
    _add_capsule(outfit, "LeftHand", Vector3(-0.4, 0.63, 0.0), 0.075, 0.17, skin_color)
    _add_capsule(outfit, "RightHand", Vector3(0.4, 0.63, 0.0), 0.075, 0.17, skin_color)
    _phone_prop = _add_box(outfit, "PersonalDevice", Vector3(0.43, 0.84, -0.13), Vector3(0.105, 0.17, 0.025), Color(0.025, 0.04, 0.065), 0.45, true)
    _build_weather_umbrella()
    _phone_prop.visible = false
    _add_box(outfit, "LeftShoe", Vector3(-0.13, 0.055, -0.075), Vector3(0.2, 0.12, 0.34), accent_color)
    _add_box(outfit, "RightShoe", Vector3(0.13, 0.055, -0.075), Vector3(0.2, 0.12, 0.34), accent_color)

    # Expanded hair silhouettes: distinct cuts, curls, braids, locs and futuristic styles.
    var hair_style := _rng.randi_range(0, 11)
    if hair_style == 0:
        _add_capsule(outfit, "HairCap", Vector3(0.0, 1.94, 0.015), 0.24, 0.2, hair_color)
    elif hair_style == 1:
        _add_box(outfit, "HairCrest", Vector3(0.0, 1.99, -0.015), Vector3(0.34, 0.19, 0.28), hair_color)
    elif hair_style == 2:
        _add_capsule(outfit, "HairBun", Vector3(0.0, 1.91, 0.17), 0.12, 0.22, hair_color)
        _add_capsule(outfit, "HairTop", Vector3(0.0, 1.96, 0.0), 0.23, 0.12, hair_color)
    elif hair_style == 3:
        _add_box(outfit, "Hood", Vector3(0.0, 1.76, 0.09), Vector3(0.48, 0.43, 0.2), body_color)
    elif hair_style == 4:
        _add_capsule(outfit, "LongHair", Vector3(0.0, 1.77, 0.16), 0.245, 0.48, hair_color)
    elif hair_style == 5:
        _add_sphere(outfit, "CurlyHairMass", Vector3(0.0, 1.94, 0.02), Vector3(0.29, 0.22, 0.27), hair_color)
        for curl_index in range(5):
            var curl_x := -0.19 + float(curl_index) * 0.095
            _add_sphere(outfit, "CurlDetail", Vector3(curl_x, 1.99, -0.045), Vector3(0.09, 0.09, 0.09), hair_color.lightened(0.08))
    elif hair_style == 6:
        _add_box(outfit, "BraidedTop", Vector3(0.0, 1.98, 0.0), Vector3(0.32, 0.14, 0.3), hair_color)
        for braid_index in range(4):
            _add_capsule(outfit, "SideBraid", Vector3(-0.2 + float(braid_index % 2) * 0.4, 1.76 - float(braid_index / 2) * 0.12, 0.04), 0.045, 0.28, hair_color)
    elif hair_style == 7:
        _add_sphere(outfit, "LocTop", Vector3(0.0, 1.96, 0.0), Vector3(0.27, 0.18, 0.27), hair_color)
        for loc_index in range(5):
            var loc_x := -0.18 + float(loc_index) * 0.09
            _add_capsule(outfit, "Loc", Vector3(loc_x, 1.79, 0.02), 0.045, 0.34, hair_color)
    elif hair_style == 8:
        _add_capsule(outfit, "Mohawk", Vector3(0.0, 2.02, 0.0), 0.095, 0.38, hair_color)
    elif hair_style == 9:
        _add_sphere(outfit, "AfroSilhouette", Vector3(0.0, 1.96, 0.02), Vector3(0.32, 0.3, 0.31), hair_color)
    elif hair_style == 10:
        _add_box(outfit, "AsymmetricCut", Vector3(-0.07, 1.97, 0.0), Vector3(0.4, 0.18, 0.3), hair_color)
        _add_capsule(outfit, "LongSideCut", Vector3(0.2, 1.79, 0.04), 0.07, 0.42, hair_color)
    else:
        _add_sphere(outfit, "CyberHairBase", Vector3(0.0, 1.95, 0.0), Vector3(0.27, 0.18, 0.27), hair_color)
        _add_box(outfit, "CyberHairStripe", Vector3(0.0, 2.04, -0.11), Vector3(0.3, 0.035, 0.025), accent_color, 0.25, true)

    _build_face(outfit)

    # Personal style cues; small emissive details suggest wearable future tech.
    var jacket := _material(body_color.darkened(0.22))
    var strap := _material(accent_color, 0.35, true)
    var style_index := STYLE_NAMES.find(style_archetype)
    if style_index in [1, 7]:
        _add_box(outfit, "TechwearVest", Vector3(0.0, 1.03, -0.17), Vector3(0.48, 0.58, 0.055), body_color.lightened(0.2), 0.25)
        _add_box(outfit, "ChestInterface", Vector3(0.0, 1.16, -0.205), Vector3(0.16, 0.08, 0.025), accent_color, 0.2, true)
    elif style_index in [2, 5, 9]:
        _add_box(outfit, "GraphicJacketPanel", Vector3(0.0, 1.03, -0.18), Vector3(0.5, 0.24, 0.035), accent_color)
    elif style_index in [6, 8, 11]:
        _add_box(outfit, "UtilitySash", Vector3(0.0, 1.08, -0.2), Vector3(0.52, 0.09, 0.035), accent_color)
    else:
        _add_box(outfit, "JacketHem", Vector3(0.0, 0.7, -0.17), Vector3(0.5, 0.1, 0.045), body_color.darkened(0.32))

    if _rng.randf() > 0.35:
        _add_box(outfit, "WristDevice", Vector3(0.42, 0.83, -0.02), Vector3(0.12, 0.1, 0.16), accent_color, 0.55, true)
    if _rng.randf() > 0.62:
        _add_box(outfit, "ShoulderPatch", Vector3(-0.34, 1.25, -0.01), Vector3(0.16, 0.13, 0.18), accent_color, 0.1, true)
    _build_clothing_layers(outfit, style_index)
    _build_style_accessories(outfit, style_index)
    if style_index >= 48:
        _build_hiphop_futurist_details(outfit, style_index)

    var collision := CollisionShape3D.new()
    var shape := CapsuleShape3D.new()
    shape.radius = 0.34
    shape.height = 1.8
    collision.shape = shape
    collision.position.y = 0.9
    add_child(collision)

    var name_tag := Label3D.new()
    name_tag.text = citizen_name + " • " + occupation
    name_tag.position.y = 2.35
    name_tag.font_size = 12
    name_tag.modulate = Color(0.82, 0.92, 1.0)
    name_tag.outline_size = 5
    add_child(name_tag)

func _build_face(parent: Node3D) -> void:
    var eye_spacing := _rng.randf_range(0.065, 0.095)
    var eye_size := _rng.randf_range(0.022, 0.039)
    var eye_colors: Array[Color] = [Color(0.025, 0.03, 0.045), Color(0.12, 0.07, 0.035), Color(0.08, 0.22, 0.24), Color(0.24, 0.16, 0.09), Color(0.32, 0.38, 0.42)]
    var eye_color := eye_colors[_rng.randi_range(0, eye_colors.size() - 1)]
    for side in [-1.0, 1.0]:
        _add_sphere(parent, "Eye", Vector3(side * eye_spacing, 1.79, -0.195), Vector3(eye_size * 2.0, eye_size * 1.35, 0.025), eye_color)
        var brow := _add_box(parent, "Brow", Vector3(side * eye_spacing, 1.845, -0.19), Vector3(_rng.randf_range(0.055, 0.085), 0.014, 0.022), hair_color)
        brow.rotation.z = _rng.randf_range(-0.12, 0.12)
    var nose_width := _rng.randf_range(0.035, 0.065)
    _add_sphere(parent, "NoseBridge", Vector3(0.0, 1.735, -0.205), Vector3(nose_width, _rng.randf_range(0.07, 0.12), 0.045), skin_color.darkened(0.035))
    _add_sphere(parent, "NoseTip", Vector3(0.0, 1.705, -0.235), Vector3(nose_width * 1.25, 0.035, 0.035), skin_color)
    var mouth := _add_box(parent, "Mouth", Vector3(0.0, 1.645, -0.205), Vector3(_rng.randf_range(0.045, 0.09), _rng.randf_range(0.012, 0.025), 0.018), Color(0.25, 0.075, 0.09))
    mouth.rotation.z = _rng.randf_range(-0.08, 0.08)
    if _rng.randf() > 0.58:
        _add_sphere(parent, "CheekMarkLeft", Vector3(-0.13, 1.69, -0.17), Vector3(0.025, 0.018, 0.012), skin_color.darkened(0.12))
    if _rng.randf() > 0.58:
        _add_sphere(parent, "CheekMarkRight", Vector3(0.13, 1.69, -0.17), Vector3(0.025, 0.018, 0.012), skin_color.darkened(0.12))
    var facial_hair := _rng.randi_range(0, 5)
    if facial_hair == 1:
        _add_box(parent, "Mustache", Vector3(0.0, 1.67, -0.224), Vector3(0.12, 0.025, 0.025), hair_color)
    elif facial_hair == 2:
        _add_sphere(parent, "Goatee", Vector3(0.0, 1.605, -0.19), Vector3(0.07, 0.07, 0.045), hair_color)
    elif facial_hair == 3:
        for side in [-1.0, 1.0]:
            _add_sphere(parent, "Sideburn", Vector3(side * 0.19, 1.7, -0.06), Vector3(0.035, 0.11, 0.045), hair_color)

func _build_clothing_layers(parent: Node3D, style_index: int) -> void:
    var garment := _rng.randi_range(0, 9)
    var dark := body_color.darkened(0.32)
    var light := body_color.lightened(0.24)
    match garment:
        0:
            _add_box(parent, "HoodiePocket", Vector3(0.0, 0.83, -0.205), Vector3(0.27, 0.12, 0.035), dark)
            _add_box(parent, "HoodieDrawstring", Vector3(0.0, 1.34, -0.205), Vector3(0.13, 0.18, 0.018), accent_color)
        1:
            _add_box(parent, "LongCoatLeft", Vector3(-0.14, 0.91, -0.19), Vector3(0.19, 0.78, 0.07), dark)
            _add_box(parent, "LongCoatRight", Vector3(0.14, 0.91, -0.19), Vector3(0.19, 0.78, 0.07), dark)
            _add_box(parent, "CoatLapel", Vector3(0.0, 1.31, -0.225), Vector3(0.19, 0.22, 0.025), light)
        2:
            _add_box(parent, "Vest", Vector3(0.0, 1.03, -0.205), Vector3(0.42, 0.56, 0.045), dark)
            _add_box(parent, "VestZip", Vector3(0.0, 1.03, -0.232), Vector3(0.018, 0.48, 0.012), accent_color)
        3:
            _add_box(parent, "ShirtPanel", Vector3(0.0, 1.04, -0.205), Vector3(0.18, 0.56, 0.025), light)
            _add_box(parent, "Tie", Vector3(0.0, 1.08, -0.23), Vector3(0.055, 0.38, 0.025), accent_color)
        4:
            _add_box(parent, "UtilityRig", Vector3(0.0, 1.08, -0.22), Vector3(0.48, 0.3, 0.06), dark)
            for side in [-1.0, 1.0]:
                _add_box(parent, "ChestPouch", Vector3(side * 0.14, 0.98, -0.26), Vector3(0.12, 0.13, 0.06), accent_color)
        5:
            _add_box(parent, "Poncho", Vector3(0.0, 1.0, -0.16), Vector3(0.62, 0.48, 0.12), light)
            _add_box(parent, "PonchoTrim", Vector3(0.0, 0.75, -0.23), Vector3(0.58, 0.035, 0.025), accent_color)
        6:
            _add_box(parent, "WorkApron", Vector3(0.0, 0.91, -0.225), Vector3(0.32, 0.48, 0.035), dark)
            _add_box(parent, "ApronPocket", Vector3(0.0, 0.86, -0.25), Vector3(0.2, 0.13, 0.025), light)
        7:
            _add_box(parent, "ArmoredChest", Vector3(0.0, 1.08, -0.22), Vector3(0.48, 0.36, 0.08), dark, 0.55)
            _add_box(parent, "ArmorCore", Vector3(0.0, 1.12, -0.27), Vector3(0.12, 0.12, 0.025), accent_color, 0.4, true)
        8:
            _add_box(parent, "TunicHem", Vector3(0.0, 0.65, -0.17), Vector3(0.58, 0.18, 0.055), light)
            _add_box(parent, "TunicSash", Vector3(0.0, 0.83, -0.21), Vector3(0.52, 0.055, 0.035), accent_color)
        _:
            _add_box(parent, "LayeredJacket", Vector3(0.0, 1.08, -0.205), Vector3(0.5, 0.4, 0.055), dark)
            _add_box(parent, "JacketStripe", Vector3(0.0, 1.28, -0.24), Vector3(0.44, 0.045, 0.025), accent_color)
    if _rng.randf() > 0.48:
        _add_box(parent, "Belt", Vector3(0.0, 0.61, -0.19), Vector3(0.48, 0.055, 0.06), dark)
        _add_box(parent, "BeltBuckle", Vector3(0.0, 0.61, -0.23), Vector3(0.075, 0.07, 0.025), accent_color, 0.45)
    if _rng.randf() > 0.52:
        _add_box(parent, "KneePatch", Vector3(-0.13, 0.36, -0.105), Vector3(0.16, 0.18, 0.025), accent_color)

func _build_style_accessories(parent: Node3D, style_index: int) -> void:
    # Each look gets a recognizable accessory silhouette, not just a color swap.
    match style_index:
        0, 5, 14, 20:
            _add_box(parent, "StreetCap", Vector3(0.0, 1.98, -0.04), Vector3(0.46, 0.09, 0.42), accent_color)
            _add_box(parent, "CapBrim", Vector3(0.0, 1.93, -0.22), Vector3(0.48, 0.035, 0.25), hair_color)
        1, 7, 17, 21, 27:
            _add_box(parent, "SmartGlasses", Vector3(0.0, 1.785, -0.225), Vector3(0.38, 0.055, 0.035), accent_color, 0.55, true)
            _add_box(parent, "GlassesBridge", Vector3(0.0, 1.785, -0.245), Vector3(0.08, 0.025, 0.025), accent_color, 0.3)
        4, 12, 18, 28:
            _add_capsule(parent, "HeadphonesBand", Vector3(0.0, 1.96, 0.02), 0.27, 0.08, accent_color, 0.35)
            _add_box(parent, "LeftEarCup", Vector3(-0.245, 1.78, 0.0), Vector3(0.08, 0.2, 0.13), accent_color, 0.4, true)
            _add_box(parent, "RightEarCup", Vector3(0.245, 1.78, 0.0), Vector3(0.08, 0.2, 0.13), accent_color, 0.4, true)
        3, 15, 16, 23, 27:
            _add_box(parent, "UtilityPack", Vector3(0.0, 1.0, 0.25), Vector3(0.42, 0.5, 0.22), body_color.darkened(0.25), 0.2)
            _add_box(parent, "PackBeacon", Vector3(0.0, 1.1, 0.37), Vector3(0.12, 0.08, 0.025), accent_color, 0.2, true)
        6, 11, 19, 22, 28:
            _add_box(parent, "EcoTechShoulder", Vector3(0.0, 1.34, 0.0), Vector3(0.62, 0.12, 0.3), accent_color, 0.25)
        9, 13, 24, 29:
            _add_box(parent, "StatementCollar", Vector3(0.0, 1.42, -0.12), Vector3(0.48, 0.12, 0.16), accent_color, 0.2)
        _:
            if _rng.randf() > 0.45:
                _add_box(parent, "CrossbodyStrap", Vector3(0.0, 1.02, -0.205), Vector3(0.08, 0.76, 0.035), accent_color, 0.25)
            if _rng.randf() > 0.55:
                _add_box(parent, "WristBand", Vector3(-0.42, 0.82, 0.0), Vector3(0.13, 0.1, 0.15), accent_color, 0.4, true)

func _build_hiphop_futurist_details(parent: Node3D, style_index: int) -> void:
    # Original hip-hop silhouettes fused with functional future-city materials.
    var dark_fabric := body_color.darkened(0.38)
    var bright_trim := accent_color
    match style_index:
        48: # Neo-Hip-Hop: oversized hoodie and layered street utility.
            _add_box(parent, "OversizedHoodie", Vector3(0.0, 1.03, -0.015), Vector3(0.68, 0.68, 0.48), body_color, 0.05)
            _add_box(parent, "HoodieFrontGraphic", Vector3(0.0, 1.12, -0.265), Vector3(0.34, 0.22, 0.025), bright_trim, 0.0, true)
            _add_box(parent, "HoodSilhouette", Vector3(0.0, 1.52, 0.13), Vector3(0.48, 0.34, 0.34), dark_fabric)
        49: # Luxury rap-inspired tailoring, fully fictional insignia.
            _add_box(parent, "LongLuxuryCoat", Vector3(0.0, 0.92, 0.015), Vector3(0.62, 0.82, 0.3), dark_fabric, 0.25)
            _add_box(parent, "MetallicLapel", Vector3(-0.16, 1.28, -0.17), Vector3(0.12, 0.3, 0.035), bright_trim, 0.8, true)
            _add_box(parent, "CustomEmblem", Vector3(0.17, 1.18, -0.19), Vector3(0.09, 0.09, 0.025), bright_trim, 0.75)
        50: # DJ headphones and audio-reactive chest unit.
            _add_capsule(parent, "DJHeadphoneBand", Vector3(0.0, 1.99, 0.015), 0.27, 0.075, dark_fabric, 0.35)
            _add_box(parent, "DJLeftCup", Vector3(-0.25, 1.77, 0.015), Vector3(0.11, 0.2, 0.16), bright_trim, 0.45, true)
            _add_box(parent, "DJRightCup", Vector3(0.25, 1.77, 0.015), Vector3(0.11, 0.2, 0.16), bright_trim, 0.45, true)
            _add_box(parent, "AudioVisualizer", Vector3(0.0, 1.05, -0.23), Vector3(0.3, 0.12, 0.035), bright_trim, 0.4, true)
        51: # Streetball-inspired warm-up layers and high-top shoes.
            _add_box(parent, "BasketballJersey", Vector3(0.0, 1.03, -0.19), Vector3(0.52, 0.58, 0.06), body_color.lightened(0.18))
            _add_box(parent, "JerseyNumber", Vector3(0.0, 1.08, -0.235), Vector3(0.18, 0.2, 0.025), bright_trim, 0.0, true)
            _add_box(parent, "LeftHighTop", Vector3(-0.13, 0.08, -0.08), Vector3(0.23, 0.19, 0.38), bright_trim)
            _add_box(parent, "RightHighTop", Vector3(0.13, 0.08, -0.08), Vector3(0.23, 0.19, 0.38), bright_trim)
        52: # Skate silhouette with protective tech gear.
            _add_box(parent, "SkateShoulderLayer", Vector3(0.0, 1.28, 0.0), Vector3(0.66, 0.2, 0.42), dark_fabric)
            _add_box(parent, "KneeGuardLeft", Vector3(-0.13, 0.38, -0.12), Vector3(0.19, 0.2, 0.08), bright_trim, 0.45)
            _add_box(parent, "KneeGuardRight", Vector3(0.13, 0.38, -0.12), Vector3(0.19, 0.2, 0.08), bright_trim, 0.45)
        53: # Graffiti artist with paint rig and respirator.
            _add_box(parent, "ArtistUtilityVest", Vector3(0.0, 1.04, -0.22), Vector3(0.5, 0.48, 0.08), dark_fabric)
            for side in [-1.0, 1.0]:
                _add_box(parent, "PaintCan", Vector3(side * 0.29, 0.87, -0.08), Vector3(0.11, 0.25, 0.11), bright_trim, 0.35)
            _add_box(parent, "HalfMask", Vector3(0.0, 1.68, -0.23), Vector3(0.27, 0.13, 0.08), dark_fabric, 0.25)
        54: # Soundclash-inspired layered fabric and bright jewelry.
            _add_box(parent, "LayeredSash", Vector3(0.0, 1.05, -0.24), Vector3(0.58, 0.14, 0.045), bright_trim, 0.35, true)
            _add_sphere(parent, "Pendant", Vector3(0.0, 1.34, -0.27), Vector3(0.12, 0.15, 0.05), bright_trim)
        55: # Sneakerhead: custom luminous sole accents.
            _add_box(parent, "LeftCustomSneaker", Vector3(-0.13, 0.07, -0.08), Vector3(0.24, 0.16, 0.4), body_color.lightened(0.2))
            _add_box(parent, "RightCustomSneaker", Vector3(0.13, 0.07, -0.08), Vector3(0.24, 0.16, 0.4), body_color.lightened(0.2))
            _add_box(parent, "LeftSoleGlow", Vector3(-0.13, 0.015, -0.08), Vector3(0.24, 0.035, 0.4), bright_trim, 0.2, true)
            _add_box(parent, "RightSoleGlow", Vector3(0.13, 0.015, -0.08), Vector3(0.24, 0.035, 0.4), bright_trim, 0.2, true)
        56: # Market trendsetter with layered bag and visor.
            _add_box(parent, "CrossbodyUtilityBag", Vector3(0.27, 0.86, 0.13), Vector3(0.24, 0.28, 0.16), dark_fabric, 0.3)
            _add_box(parent, "ColorLensVisor", Vector3(0.0, 1.82, -0.22), Vector3(0.42, 0.09, 0.045), bright_trim, 0.55, true)
        57: # Underground producer with modular sound gear.
            _add_box(parent, "ProducerHarness", Vector3(0.0, 1.02, -0.22), Vector3(0.5, 0.42, 0.065), dark_fabric, 0.45)
            _add_box(parent, "SamplerController", Vector3(0.0, 0.83, -0.27), Vector3(0.26, 0.18, 0.055), bright_trim, 0.35, true)
            _add_box(parent, "EarMonitorLeft", Vector3(-0.25, 1.76, 0.0), Vector3(0.08, 0.12, 0.09), bright_trim, 0.4, true)
            _add_box(parent, "EarMonitorRight", Vector3(0.25, 1.76, 0.0), Vector3(0.08, 0.12, 0.09), bright_trim, 0.4, true)
    # Modular accessories vary the look while keeping every resident recognizable.
    if _rng.randf() > 0.38:
        _add_box(parent, "FuturistChain", Vector3(0.0, 1.39, -0.24), Vector3(0.24, 0.035, 0.025), Color(0.88, 0.72, 0.32), 0.9)
    if _rng.randf() > 0.48:
        _add_box(parent, "SmartLens", Vector3(0.0, 1.82, -0.245), Vector3(0.42, 0.075, 0.035), bright_trim, 0.5, true)
    if _rng.randf() > 0.52:
        _add_box(parent, "ModularCargoPocket", Vector3(0.28, 0.55, -0.12), Vector3(0.16, 0.22, 0.08), dark_fabric, 0.2)

func _build_weather_umbrella() -> void:
    if abs(citizen_name.hash()) % 100 >= 34:
        return
    _weather_umbrella = Node3D.new()
    _weather_umbrella.name = "PersonalRainUmbrella"
    _weather_umbrella.position = Vector3(0.0, 2.15, 0.0)
    _weather_umbrella.visible = false
    var canopy := MeshInstance3D.new()
    var canopy_mesh := SphereMesh.new()
    canopy_mesh.radius = 0.68
    canopy_mesh.height = 0.22
    canopy_mesh.radial_segments = 12
    canopy_mesh.rings = 4
    canopy.mesh = canopy_mesh
    canopy.scale = Vector3(1.0, 0.45, 1.0)
    var canopy_material := _material(accent_color, 0.18, true)
    canopy.material_override = canopy_material
    _weather_umbrella.add_child(canopy)
    var shaft := MeshInstance3D.new()
    var shaft_mesh := CylinderMesh.new()
    shaft_mesh.top_radius = 0.025
    shaft_mesh.bottom_radius = 0.035
    shaft_mesh.height = 1.05
    shaft.mesh = shaft_mesh
    shaft.position = Vector3(0.0, -0.48, 0.0)
    shaft.material_override = _material(Color(0.12, 0.16, 0.22), 0.6)
    _weather_umbrella.add_child(shaft)
    _outfit_root.add_child(_weather_umbrella)


func react_to_weather(weather_id: String) -> void:
    if weather_condition == weather_id:
        return
    weather_condition = weather_id
    var needs_cover := weather_id == "RAIN" or weather_id == "STORM"
    if is_instance_valid(_weather_umbrella):
        _weather_umbrella.visible = needs_cover
    if panic_timer > 0.0 or event_timer > 0.0:
        return
    if needs_cover:
        destination = _get_weather_shelter_destination()
        pause_timer = 0.0
        walk_speed = base_walk_speed * (1.35 if weather_id == "STORM" else 1.12)
        _activity_name = "seek_cover"
    else:
        walk_speed = base_walk_speed
        _choose_routine_destination()


func _get_weather_shelter_destination() -> Vector3:
    var shelters: Array[Vector3] = [home_position, work_position, social_position]
    var nearest := home_position
    var nearest_distance := global_position.distance_squared_to(home_position)
    for shelter in shelters:
        var distance := global_position.distance_squared_to(shelter)
        if distance < nearest_distance:
            nearest = shelter
            nearest_distance = distance
    return nearest


func _physics_process(delta: float) -> void:
    routine_clock = fposmod(routine_clock + delta, 1800.0)
    if _stuck_recovery_timer > 0.0:
        _stuck_recovery_timer = maxf(0.0, _stuck_recovery_timer - delta)
        if _stuck_recovery_timer <= 0.0 and panic_timer <= 0.0 and event_timer <= 0.0:
            _choose_routine_destination()
    var schedule_phase := int(fposmod(routine_clock + schedule_offset, 1800.0) / 600.0)
    var was_at_event := event_timer > 0.0
    event_timer = maxf(0.0, event_timer - delta)
    if was_at_event and event_timer <= 0.0:
        event_socialized_pairs.clear()
        if panic_timer <= 0.0:
            _choose_routine_destination()
    if schedule_phase != _last_routine_phase and panic_timer <= 0.0 and event_timer <= 0.0:
        _choose_routine_destination()

    panic_timer = maxf(0.0, panic_timer - delta)
    if panic_timer <= 0.0 and walk_speed > base_walk_speed:
        walk_speed = base_walk_speed
        _choose_routine_destination()
    pause_timer = maxf(0.0, pause_timer - delta)
    var desired_velocity := Vector3.ZERO
    var offset := destination - global_position
    offset.y = 0.0
    if pause_timer <= 0.0 and offset.length() > 1.15:
        var direction := offset.normalized()
        _path_probe_timer -= delta
        if _path_probe_timer <= 0.0:
            _path_steering = _get_obstacle_avoidance(direction)
            _crowd_steering = _get_crowd_avoidance()
            _path_probe_timer = 0.32 + float(abs(citizen_name.hash()) % 7) * 0.035
        direction += _path_steering
        direction += _crowd_steering
        direction.y = 0.0
        if direction.length_squared() > 0.001:
            direction = direction.normalized()
            desired_velocity = direction * walk_speed
            var target_yaw := atan2(-direction.x, -direction.z)
            rotation.y = lerp_angle(rotation.y, target_yaw, clampf(delta * 5.5, 0.0, 1.0))
    elif pause_timer <= 0.0:
        pause_timer = 1.8 + float(abs(citizen_name.hash()) % 4) * 0.55
        _choose_routine_destination()

    var acceleration := 3.8
    velocity.x = move_toward(velocity.x, desired_velocity.x, acceleration * delta)
    velocity.z = move_toward(velocity.z, desired_velocity.z, acceleration * delta)
    if not is_on_floor():
        velocity.y -= _gravity * delta
    else:
        velocity.y = -0.3
    move_and_slide()
    # Residents periodically re-plan when crowding or geometry leaves them
    # unable to make progress toward a routine destination.
    _stuck_check_timer += delta
    if _stuck_check_timer >= 1.0:
        var stuck_sample_delta := _stuck_check_timer
        _stuck_check_timer = 0.0
        var moved_distance := global_position.distance_to(_last_stuck_position)
        if panic_timer <= 0.0 and event_timer <= 0.0 and pause_timer <= 0.0 and offset.length() > 2.0 and desired_velocity.length_squared() > 0.25 and moved_distance < 0.35:
            _stuck_duration += stuck_sample_delta
        else:
            _stuck_duration = 0.0
        _last_stuck_position = global_position
        if _stuck_duration >= 2.0:
            _recover_from_stuck(offset)
    if event_timer > 0.0:
        _event_social_scan_timer -= delta
        if _event_social_scan_timer <= 0.0:
            _update_event_socializing()
            _event_social_scan_timer = 0.65
    if _movement_blend < 0.12:
        _activity_timer -= delta
        if _activity_timer <= 0.0 and event_timer <= 0.0:
            _choose_ambient_activity()
    else:
        _activity_name = "walking"
        if is_instance_valid(_phone_prop):
            _phone_prop.visible = false
    _animate_citizen(delta)

func _is_nightlife_district() -> bool:
    var district_key := district_name.to_lower()
    return district_key.contains("night") or district_key.contains("club") or district_key.contains("entertainment") or district_key.contains("market")


func _choose_ambient_activity() -> void:
    var choices: Array[String] = ["phone", "look_around", "stretch", "wait"]
    if occupation in ["Street vendor", "Night-market vendor", "Barista", "Retail worker", "Bartender", "Chef"]:
        choices.append("work_gesture")
    if occupation in ["Courier", "Delivery rider", "Street racer", "Skater", "Fitness coach"]:
        choices.append("restless")
    if occupation in ["DJ", "Dancer", "Club promoter", "Street performer"] or interest in ["Music", "Dance", "Fashion"]:
        choices.append("dance")
        choices.append("fit_check")
        choices.append("listen_music")
    if occupation in ["Photographer", "Journalist", "Artist", "Stream producer"] or interest in ["Photography", "Art", "Travel"]:
        choices.append("take_photo")
    if occupation in ["Fitness coach", "Personal trainer", "Boxing trainer", "Athlete"] or interest in ["Fitness", "Sports"]:
        choices.append("exercise")
    if occupation in ["Street performer", "Musician", "Busker"]:
        choices.append("street_perform")
    if occupation in ["College student", "Librarian", "Teacher", "Professor", "Research assistant"] or interest in ["Reading", "Science", "Learning"]:
        choices.append("read")
    if occupation in ["Barista", "Chef", "Food-truck owner", "Restaurant manager", "Night-market chef"] or interest in ["Food", "Cooking"]:
        choices.append("eat")
    if occupation in ["Photographer", "Drone photographer", "Podcast host", "Journalist"] or interest in ["Photography", "Drone videography"]:
        choices.append("record_clip")
    if occupation in ["Transit mechanic", "Motorcycle mechanic", "Bike-share mechanic", "Electrician"] or interest in ["Motor repair"]:
        choices.append("inspect_gear")
    if occupation in ["Teacher", "Youth mentor", "Community organizer", "Coach"] or interest in ["Volunteering"]:
        choices.append("wave_greet")
    if occupation in ["Streetball coach", "Boxing trainer", "Dance instructor", "Athlete"] or interest in ["Basketball", "Dance", "Martial arts"]:
        choices.append("practice_move")
    if occupation in ["Mechanic", "Transit mechanic", "Motorcycle mechanic", "Repair-shop owner", "Underground mechanic", "Electrician", "Drone technician"]:
        choices.append("repair_gear")
    if occupation in ["Nurse", "Paramedic", "ER doctor", "Community nurse", "Caregiver", "Underground medic"]:
        choices.append("medical_check")
    if occupation in ["Security guard", "Private security chief", "Bouncer", "Patrol officer", "Corrections officer"]:
        choices.append("security_scan")
    if occupation in ["Hotel concierge", "Restaurant manager", "Bartender", "Retail worker", "Hotel housekeeper", "Night-market vendor"]:
        choices.append("serve_customer")
    if occupation in ["Teacher", "Professor", "Music teacher", "Robotics tutor", "Youth mentor", "Boxing trainer"]:
        choices.append("teach_skill")
    # Neighborhood conditions alter visible pedestrian routines without
    # changing the resident's identity or permanently overriding their schedule.
    if district_control_tier == "GANG-DOMINATED":
        choices.append("look_around")
        choices.append("look_around")
    elif district_control_tier == "COMMUNITY-BACKED":
        choices.append("wave_greet")
        choices.append("wave_greet")
    elif district_control_tier == "PLAYER CONTROL" or district_control_tier == "SECURED":
        choices.append("chat")
        choices.append("wave_greet")
    if _is_nightlife_district():
        choices.append("dance")
        choices.append("listen_music")
        choices.append("record_clip")
        choices.append("eat")
        if interest in ["Music", "Dance", "Fashion", "Food"] or occupation in ["DJ", "Dancer", "Club promoter", "Bartender", "Night-market vendor"]:
            choices.append("dance")
            choices.append("chat")
    _social_partner = _find_social_partner()
    var social_chance := district_social_chance
    if _is_nightlife_district():
        social_chance = minf(0.92, social_chance + 0.18)
    if is_instance_valid(_social_partner) and _activity_rng.randf() < social_chance:
        _activity_name = "chat"
        record_social_interaction(_social_partner)
        if _social_partner.has_method("record_social_interaction"):
            _social_partner.call("record_social_interaction", self)
    else:
        _activity_name = choices[_activity_rng.randi_range(0, choices.size() - 1)]
    _activity_timer = _activity_rng.randf_range(2.5, 7.5)
    if is_instance_valid(_phone_prop):
        _phone_prop.visible = _activity_name == "phone"

func record_social_interaction(other: Node3D) -> void:
    if not is_instance_valid(other) or other == self:
        return
    var other_name := str(other.get("citizen_name"))
    if other_name.is_empty():
        return
    var bond := clampf(float(social_bonds.get(other_name, 0.0)) + 0.08, -1.0, 1.0)
    social_bonds[other_name] = bond
    if bond >= 0.24:
        var memory_line := "I know " + other_name + " from around the neighborhood"
        if not memory.has(memory_line):
            remember_event(memory_line)


func get_social_bond(other_name: String) -> float:
    return float(social_bonds.get(other_name, 0.0))


func get_social_status(other_name: String) -> String:
    var bond := get_social_bond(other_name)
    if bond >= 0.65:
        return "CLOSE FRIEND"
    if bond >= 0.24:
        return "FRIEND"
    if bond <= -0.25:
        return "RIVAL"
    return "ACQUAINTANCE"

func get_social_circle_text() -> String:
    if social_bonds.is_empty():
        return "NEIGHBORHOOD CIRCLE: No established connections yet."
    var names: Array[String] = []
    for other_name in social_bonds.keys():
        names.append(str(other_name))
    names.sort()
    var lines: Array[String] = ["NEIGHBORHOOD CIRCLE"]
    for other_name in names:
        var bond := get_social_bond(other_name)
        lines.append(other_name + " — " + get_social_status(other_name) + " (" + str(snappedf(bond, 0.01)) + ")")
    return "\n".join(lines)


func _find_social_partner() -> Node3D:
    var nearest: Node3D
    var nearest_distance := 3.2
    for other in (crowd_registry if not crowd_registry.is_empty() else get_parent().get_children()):
        if other == self or not other is CharacterBody3D or other.get_script() != CITIZEN_SCRIPT:
            continue
        if other.get("_movement_blend") > 0.12:
            continue
        var distance := global_position.distance_to(other.global_position)
        if distance < nearest_distance:
            nearest_distance = distance
            nearest = other
    return nearest

func _get_obstacle_avoidance(direction: Vector3) -> Vector3:
    if not is_inside_tree() or get_world_3d() == null:
        return Vector3.ZERO
    var forward := direction.normalized()
    var origin := global_position + Vector3.UP * 0.72
    var space := get_world_3d().direct_space_state
    var query := PhysicsRayQueryParameters3D.create(origin, origin + forward * 2.8, collision_mask, [get_rid()])
    var hit := space.intersect_ray(query)
    if hit.is_empty():
        return Vector3.ZERO
    var side := Vector3(-forward.z, 0.0, forward.x).normalized()
    var left_query := PhysicsRayQueryParameters3D.create(origin, origin + forward * 1.15 - side * 1.55, collision_mask, [get_rid()])
    var right_query := PhysicsRayQueryParameters3D.create(origin, origin + forward * 1.15 + side * 1.55, collision_mask, [get_rid()])
    var left_clear := space.intersect_ray(left_query).is_empty()
    var right_clear := space.intersect_ray(right_query).is_empty()
    if left_clear and right_clear:
        return side * (-1.0 if abs(citizen_name.hash()) % 2 == 0 else 1.0) * 1.35
    if left_clear:
        return -side * 1.5
    if right_clear:
        return side * 1.5
    return Vector3.ZERO

func _get_crowd_avoidance() -> Vector3:
    var avoidance := Vector3.ZERO
    var neighbors := 0
    var parent := get_parent()
    if not is_instance_valid(parent):
        return avoidance
    # Population-managed residents share the world's live citizen registry.
    # This avoids allocating a fresh full child list for every steering scan.
    var residents: Array = crowd_registry if not crowd_registry.is_empty() else parent.get_children()
    var resident_count := residents.size()
    if resident_count <= 1:
        return avoidance
    # Bound each resident's crowd scan so a dense city block does not make
    # every pedestrian inspect the entire population every steering tick.
    var scan_budget := mini(32, resident_count - 1)
    _crowd_scan_cursor = posmod(_crowd_scan_cursor + 11, resident_count)
    for scan_index in range(scan_budget):
        var candidate_index := posmod(_crowd_scan_cursor + scan_index, resident_count)
        var other := residents[candidate_index]
        if other == self or not other is CharacterBody3D or other.get_script() != CITIZEN_SCRIPT:
            continue
        var away := global_position - other.global_position
        away.y = 0.0
        var distance := away.length()
        if distance > 0.05 and distance < 1.45:
            avoidance += away.normalized() * (1.45 - distance)
            neighbors += 1
            if neighbors >= 5:
                break
    return avoidance * 1.15


func _animate_citizen(delta: float) -> void:
    var horizontal_speed := Vector2(velocity.x, velocity.z).length()
    var target_blend := clampf(horizontal_speed / maxf(walk_speed, 0.1), 0.0, 1.0)
    _movement_blend = move_toward(_movement_blend, target_blend, delta * 4.5)
    _gait_clock += delta * (5.5 + horizontal_speed * 1.8)
    _idle_clock += delta
    # Residents subtly scan the street; heightened neighborhood tension makes
    # their head checks more frequent and more pronounced.
    if is_instance_valid(_head_pivot):
        var scan_rate := 0.55 + district_watchfulness * 0.9
        var scan_angle := sin(_idle_clock * scan_rate + float(abs(citizen_name.hash()) % 100) * 0.07)
        var target_head_yaw := scan_angle * (0.08 + district_watchfulness * 0.2)
        if _activity_name == "chat":
            target_head_yaw *= 0.35
        if _activity_name == "phone":
            target_head_yaw *= 0.15
        _head_pivot.rotation.y = lerp_angle(_head_pivot.rotation.y, target_head_yaw, clampf(delta * 2.8, 0.0, 1.0))
        _head_pivot.rotation.x = sin(_idle_clock * 0.7 + float(abs(citizen_name.hash()) % 13)) * 0.025
    var stride := sin(_gait_clock) * 0.48 * _movement_blend
    var arm_swing := stride * 0.72
    if is_instance_valid(_left_leg):
        _left_leg.rotation.x = stride
    if is_instance_valid(_right_leg):
        _right_leg.rotation.x = -stride
    if is_instance_valid(_left_arm):
        _left_arm.rotation.x = -arm_swing + sin(_idle_clock * 1.7) * 0.035 * (1.0 - _movement_blend)
    if is_instance_valid(_right_arm):
        _right_arm.rotation.x = arm_swing + sin(_idle_clock * 1.35 + 1.2) * 0.035 * (1.0 - _movement_blend)
    if _movement_blend < 0.12:
        var idle_weight := 1.0 - _movement_blend
        if _activity_name == "phone" and is_instance_valid(_right_arm):
            _right_arm.rotation.x = -0.85 * idle_weight
            _right_arm.rotation.z = -0.22 * idle_weight
        elif _activity_name == "stretch":
            if is_instance_valid(_left_arm):
                _left_arm.rotation.x = -1.2 * idle_weight
            if is_instance_valid(_right_arm):
                _right_arm.rotation.x = -1.2 * idle_weight
        elif _activity_name == "work_gesture" and is_instance_valid(_right_arm):
            _right_arm.rotation.x = sin(_idle_clock * 3.0) * 0.42 * idle_weight
        elif _activity_name == "restless" and is_instance_valid(_left_arm):
            _left_arm.rotation.x = sin(_idle_clock * 2.5) * 0.18 * idle_weight
        elif _activity_name == "dance":
            if is_instance_valid(_left_arm):
                _left_arm.rotation.x = sin(_idle_clock * 4.1) * 0.72 * idle_weight - 0.25
                _left_arm.rotation.z = sin(_idle_clock * 2.3) * 0.42 * idle_weight
            if is_instance_valid(_right_arm):
                _right_arm.rotation.x = sin(_idle_clock * 4.1 + 1.4) * 0.72 * idle_weight - 0.25
                _right_arm.rotation.z = -sin(_idle_clock * 2.3 + 0.7) * 0.42 * idle_weight
            if is_instance_valid(_left_leg):
                _left_leg.rotation.x = sin(_idle_clock * 4.1) * 0.22 * idle_weight
            if is_instance_valid(_right_leg):
                _right_leg.rotation.x = -sin(_idle_clock * 4.1 + 1.4) * 0.22 * idle_weight
        elif _activity_name == "fit_check":
            if is_instance_valid(_right_arm):
                _right_arm.rotation.x = -0.35 * idle_weight + sin(_idle_clock * 1.6) * 0.12
                _right_arm.rotation.z = -0.5 * idle_weight
            if is_instance_valid(_outfit_root):
                _outfit_root.rotation.y = sin(_idle_clock * 1.2) * 0.24 * idle_weight
        elif _activity_name == "listen_music":
            if is_instance_valid(_left_arm):
                _left_arm.rotation.x = -0.72 * idle_weight
                _left_arm.rotation.z = 0.18 + sin(_idle_clock * 2.6) * 0.08
            if is_instance_valid(_right_arm):
                _right_arm.rotation.x = -0.72 * idle_weight
                _right_arm.rotation.z = -0.18 - sin(_idle_clock * 2.6 + 0.8) * 0.08
            if is_instance_valid(_outfit_root):
                _outfit_root.rotation.y = sin(_idle_clock * 2.6) * 0.07 * idle_weight
        elif _activity_name == "take_photo":
            if is_instance_valid(_right_arm):
                _right_arm.rotation.x = -1.05 * idle_weight
                _right_arm.rotation.z = -0.42 * idle_weight
            if is_instance_valid(_left_arm):
                _left_arm.rotation.x = -0.82 * idle_weight
        elif _activity_name == "exercise":
            if is_instance_valid(_left_arm):
                _left_arm.rotation.x = sin(_idle_clock * 3.2) * 0.68 * idle_weight
            if is_instance_valid(_right_arm):
                _right_arm.rotation.x = -sin(_idle_clock * 3.2) * 0.68 * idle_weight
            if is_instance_valid(_left_leg):
                _left_leg.rotation.x = sin(_idle_clock * 3.2) * 0.18 * idle_weight
            if is_instance_valid(_right_leg):
                _right_leg.rotation.x = -sin(_idle_clock * 3.2) * 0.18 * idle_weight
        elif _activity_name == "street_perform":
            if is_instance_valid(_left_arm):
                _left_arm.rotation.x = sin(_idle_clock * 3.7) * 0.82 * idle_weight
                _left_arm.rotation.z = -0.35 * idle_weight
            if is_instance_valid(_right_arm):
                _right_arm.rotation.x = sin(_idle_clock * 3.7 + 1.2) * 0.82 * idle_weight
                _right_arm.rotation.z = 0.35 * idle_weight
            if is_instance_valid(_outfit_root):
                _outfit_root.rotation.y = sin(_idle_clock * 1.8) * 0.18 * idle_weight
        elif _activity_name == "read":
            if is_instance_valid(_left_arm):
                _left_arm.rotation.x = -0.92 * idle_weight
                _left_arm.rotation.z = 0.16 * idle_weight
            if is_instance_valid(_right_arm):
                _right_arm.rotation.x = -0.92 * idle_weight
                _right_arm.rotation.z = -0.16 * idle_weight
            if is_instance_valid(_outfit_root):
                _outfit_root.rotation.x = 0.035 * idle_weight
        elif _activity_name == "eat":
            if is_instance_valid(_right_arm):
                _right_arm.rotation.x = -0.82 * idle_weight + sin(_idle_clock * 1.5) * 0.12
                _right_arm.rotation.z = -0.12 * idle_weight
            if is_instance_valid(_left_arm):
                _left_arm.rotation.x = -0.48 * idle_weight
        elif _activity_name == "record_clip":
            if is_instance_valid(_right_arm):
                _right_arm.rotation.x = -1.02 * idle_weight
                _right_arm.rotation.z = -0.32 * idle_weight
            if is_instance_valid(_left_arm):
                _left_arm.rotation.x = -0.58 * idle_weight
        elif _activity_name == "inspect_gear":
            if is_instance_valid(_left_arm):
                _left_arm.rotation.x = -0.72 * idle_weight
                _left_arm.rotation.z = 0.24 * idle_weight
            if is_instance_valid(_right_arm):
                _right_arm.rotation.x = -0.42 * idle_weight + sin(_idle_clock * 2.8) * 0.12
        elif _activity_name == "wave_greet":
            if is_instance_valid(_right_arm):
                _right_arm.rotation.x = -0.9 * idle_weight
                _right_arm.rotation.z = sin(_idle_clock * 5.0) * 0.48 * idle_weight - 0.18
        elif _activity_name == "practice_move":
            if is_instance_valid(_left_arm):
                _left_arm.rotation.x = sin(_idle_clock * 3.4) * 0.52 * idle_weight
                _left_arm.rotation.z = -0.28 * idle_weight
            if is_instance_valid(_right_arm):
                _right_arm.rotation.x = -sin(_idle_clock * 3.4 + 0.8) * 0.52 * idle_weight
                _right_arm.rotation.z = 0.28 * idle_weight
            if is_instance_valid(_left_leg):
                _left_leg.rotation.x = sin(_idle_clock * 3.4) * 0.16 * idle_weight
        elif _activity_name == "repair_gear":
            if is_instance_valid(_left_arm):
                _left_arm.rotation.x = -0.78 * idle_weight
                _left_arm.rotation.z = 0.24 * idle_weight
            if is_instance_valid(_right_arm):
                _right_arm.rotation.x = -0.55 * idle_weight + sin(_idle_clock * 4.2) * 0.2
                _right_arm.rotation.z = -0.18 * idle_weight
            if is_instance_valid(_head_pivot):
                _head_pivot.rotation.x = -0.12 * idle_weight
        elif _activity_name == "medical_check":
            if is_instance_valid(_left_arm):
                _left_arm.rotation.x = -0.58 * idle_weight
                _left_arm.rotation.z = 0.18 * idle_weight
            if is_instance_valid(_right_arm):
                _right_arm.rotation.x = -0.92 * idle_weight + sin(_idle_clock * 1.8) * 0.08
            if is_instance_valid(_head_pivot):
                _head_pivot.rotation.x = 0.1 * idle_weight
        elif _activity_name == "security_scan":
            if is_instance_valid(_right_arm):
                _right_arm.rotation.x = -0.32 * idle_weight
                _right_arm.rotation.z = -0.35 * idle_weight
            if is_instance_valid(_head_pivot):
                _head_pivot.rotation.y += sin(_idle_clock * 1.9) * 0.012 * idle_weight
        elif _activity_name == "serve_customer":
            if is_instance_valid(_right_arm):
                _right_arm.rotation.x = -0.7 * idle_weight + sin(_idle_clock * 2.1) * 0.12
                _right_arm.rotation.z = -0.28 * idle_weight
            if is_instance_valid(_left_arm):
                _left_arm.rotation.x = -0.42 * idle_weight
        elif _activity_name == "teach_skill":
            if is_instance_valid(_right_arm):
                _right_arm.rotation.x = -0.95 * idle_weight + sin(_idle_clock * 2.6) * 0.18
                _right_arm.rotation.z = -0.24 * idle_weight
            if is_instance_valid(_left_arm):
                _left_arm.rotation.x = -0.38 * idle_weight
        elif _activity_name == "chat":
            if is_instance_valid(_social_partner):
                var to_partner := _social_partner.global_position - global_position
                to_partner.y = 0.0
                if to_partner.length_squared() > 0.01:
                    rotation.y = lerp_angle(rotation.y, atan2(-to_partner.x, -to_partner.z), delta * 2.8)
            if is_instance_valid(_right_arm):
                _right_arm.rotation.x = sin(_idle_clock * 2.2) * 0.48 * idle_weight
            if is_instance_valid(_left_arm):
                _left_arm.rotation.x = sin(_idle_clock * 1.7 + 1.0) * 0.3 * idle_weight
    if is_instance_valid(_outfit_root):
        var idle_bob := sin(_idle_clock * 1.8) * 0.012 * (1.0 - _movement_blend)
        var walk_bob := absf(stride) * 0.045
        _outfit_root.position.y = idle_bob + walk_bob
        _outfit_root.rotation.z = sin(_gait_clock * 0.5) * 0.035 * _movement_blend

func _get_friend_route_destination(anchor: Vector3) -> Vector3:
    if not is_inside_tree():
        return anchor
    var best_friend: Node3D
    var best_bond := 0.64
    for other in (crowd_registry if not crowd_registry.is_empty() else get_parent().get_children()):
        if other == self or not other is CharacterBody3D or other.get_script() != CITIZEN_SCRIPT:
            continue
        if int(other.get("_last_routine_phase")) != _last_routine_phase:
            continue
        if global_position.distance_to(other.global_position) > 20.0:
            continue
        var bond := get_social_bond(str(other.get("citizen_name")))
        if bond > best_bond:
            best_bond = bond
            best_friend = other
    if is_instance_valid(best_friend):
        var side := Vector3(-sin(float(abs(citizen_name.hash()) % 628) / 100.0), 0.0, cos(float(abs(citizen_name.hash()) % 628) / 100.0))
        return best_friend.get("destination") + side * 2.0
    return anchor


func _recover_from_stuck(target_offset: Vector3) -> void:
    _stuck_duration = 0.0
    _path_steering = Vector3.ZERO
    _crowd_steering = Vector3.ZERO
    _path_probe_timer = 0.0
    pause_timer = 0.0
    # Use a short lateral escape waypoint so a resident does not repeatedly
    # select the same blocked work, home, or social destination.
    var forward := target_offset.normalized()
    var side := Vector3(-forward.z, 0.0, forward.x)
    _stuck_recovery_side *= -1.0
    if is_zero_approx(_stuck_recovery_side):
        _stuck_recovery_side = 1.0
    destination = global_position + side * _stuck_recovery_side * 4.0
    _stuck_recovery_timer = 3.5
    velocity.x = 0.0
    velocity.z = 0.0


func _choose_routine_destination() -> void:
    if weather_condition == "RAIN" or weather_condition == "STORM":
        destination = _get_weather_shelter_destination()
        return
    var phase := int(fposmod(routine_clock + schedule_offset, 1800.0) / 600.0)
    _last_routine_phase = phase
    if is_business_employee:
        destination = employee_workstation if phase == employee_shift_phase else employee_break_position
        return
    var anchor := home_position
    if phase == 0:
        anchor = work_position
    elif phase == 1:
        anchor = social_position
    elif phase == 2 and abs(citizen_name.hash()) % 4 != 0:
        # Residents make regular trips into the public city instead of endlessly
        # cycling between three arbitrary points around their spawn location.
        anchor = _get_civic_destination()
    var personal_offset := Vector3(
        sin(schedule_offset * 0.071) * 2.1,
        0.0,
        cos(schedule_offset * 0.053) * 2.1
    )
    destination = _get_friend_route_destination(anchor) + personal_offset

func witness_player_violence(threat_position: Vector3) -> void:
    relationship = clampf(relationship - 0.12, -1.0, 1.0)
    known_player_actions["threaten"] = int(known_player_actions.get("threaten", 0)) + 1
    remember_event("I saw you start a fight nearby")
    react_to_danger(threat_position)

func react_to_friend_danger(friend: Node3D, threat_position: Vector3, alert_depth: int = 1) -> void:
    if panic_timer > 0.0 or not is_instance_valid(friend) or not is_inside_tree():
        return
    var friend_name := str(friend.get("citizen_name"))
    if get_social_bond(friend_name) < 0.24:
        return
    var friend_alert_radius := 12.0
    if has_method("get_danger_response_radius"):
        friend_alert_radius = maxf(friend_alert_radius, float(call("get_danger_response_radius")))
    if global_position.distance_to(friend.global_position) > friend_alert_radius:
        return
    _flee_from_danger(threat_position)
    if panic_timer > 0.0:
        remember_event("I ran when " + friend_name + " was in danger")
        # A frightened resident can alert their own bonded circle, allowing
        # danger awareness to travel through a connected neighborhood group.
        var residents: Array = crowd_registry if not crowd_registry.is_empty() else get_parent().get_children()
        # Relay through a short social chain, but cap propagation so a
        # densely connected crowd cannot trigger an unbounded recursive wave.
        if alert_depth >= 2:
            return
        for neighbor in residents:
            if neighbor == self or neighbor == friend or not neighbor is CharacterBody3D or neighbor.get_script() != CITIZEN_SCRIPT:
                continue
            if get_social_bond(str(neighbor.get("citizen_name"))) >= 0.24:
                neighbor.call("react_to_friend_danger", self, threat_position, alert_depth + 1)


func get_danger_response_radius() -> float:
    # Residents in gang-dominated areas stay alert and react from farther away.
    # Safer districts reduce unnecessary panic while preserving a clear buffer.
    return 11.0 + district_watchfulness * 5.0


func react_to_danger(threat_position: Vector3, alert_depth: int = 0) -> void:
    _flee_from_danger(threat_position)
    if not is_inside_tree():
        return
    var residents: Array = crowd_registry if not crowd_registry.is_empty() else get_parent().get_children()
    for neighbor in residents:
        if neighbor == self or not neighbor is CharacterBody3D or neighbor.get_script() != CITIZEN_SCRIPT:
            continue
        if get_social_bond(str(neighbor.get("citizen_name"))) >= 0.24:
            neighbor.call("react_to_friend_danger", self, threat_position, alert_depth + 1)


func _flee_from_danger(threat_position: Vector3) -> void:
    if panic_timer > 0.0:
        return
    var escape_direction := global_position - threat_position
    escape_direction.y = 0.0
    if escape_direction.length_squared() < 0.01:
        escape_direction = Vector3.RIGHT.rotated(Vector3.UP, float(abs(citizen_name.hash()) % 628) / 100.0)
    destination = global_position + escape_direction.normalized() * 13.0
    # High-tension districts leave residents shaken for longer; secured
    # neighborhoods recover faster after danger has passed.
    panic_timer = lerpf(4.5, 7.0, district_watchfulness)
    pause_timer = 0.0
    walk_speed = base_walk_speed * 1.65
    _activity_name = "panic"
    if memory.size() < 8 and not memory.has("Witnessed violence nearby"):
        memory.append("Witnessed violence nearby")

func _update_event_socializing() -> void:
    if event_timer <= 0.0 or not is_inside_tree():
        return
    var event_name := str(get_meta("attending_city_event", ""))
    if event_name.is_empty():
        return
    for other in (crowd_registry if not crowd_registry.is_empty() else get_parent().get_children()):
        if other == self or not other is CharacterBody3D or other.get_script() != CITIZEN_SCRIPT:
            continue
        if float(other.get("event_timer")) <= 0.0 or str(other.get_meta("attending_city_event", "")) != event_name:
            continue
        if global_position.distance_to(other.global_position) > 4.5:
            continue
        var other_name := str(other.get("citizen_name"))
        var pair_names := [citizen_name, other_name]
        pair_names.sort()
        var pair_key := event_name + "|" + str(pair_names[0]) + "|" + str(pair_names[1])
        var other_pairs: Dictionary = other.get("event_socialized_pairs")
        if event_socialized_pairs.has(pair_key) or other_pairs.has(pair_key):
            event_socialized_pairs[pair_key] = true
            other_pairs[pair_key] = true
            continue
        event_socialized_pairs[pair_key] = true
        other_pairs[pair_key] = true
        record_social_interaction(other)
        other.call("record_social_interaction", self)
        if _movement_blend < 0.12 and float(other.get("_movement_blend")) < 0.12:
            _social_partner = other
            other.set("_social_partner", self)
            _activity_name = "chat"
            other.set("_activity_name", "chat")
            _activity_timer = maxf(_activity_timer, 4.0)
            other.set("_activity_timer", maxf(float(other.get("_activity_timer")), 4.0))
        remember_event("I met " + other_name + " at " + event_name)


func _get_friend_gathering_position(event_position: Vector3, event_name: String) -> Vector3:
    var best_friend: Node3D
    var best_bond := 0.23
    if not is_inside_tree():
        return event_position
    for other in (crowd_registry if not crowd_registry.is_empty() else get_parent().get_children()):
        if other == self or not other is CharacterBody3D or other.get_script() != CITIZEN_SCRIPT:
            continue
        if str(other.get_meta("attending_city_event", "")) != event_name:
            continue
        var bond := get_social_bond(str(other.get("citizen_name")))
        if bond > best_bond and global_position.distance_to(other.global_position) < 32.0:
            best_bond = bond
            best_friend = other
    if is_instance_valid(best_friend):
        var pair_seed := abs(citizen_name.hash())
        var angle := float(pair_seed % 628) / 100.0
        return best_friend.global_position + Vector3(cos(angle) * 1.8, 0.0, sin(angle) * 1.8)
    return event_position


func attend_city_event(event_name: String, event_position: Vector3, activity: String, duration: float = 55.0) -> void:
    if panic_timer > 0.0:
        return
    var seed_value := abs(citizen_name.hash())
    var angle := float(seed_value % 628) / 100.0
    var ring := 3.0 + float((seed_value / 7) % 9) * 0.62
    var gathering_center := _get_friend_gathering_position(event_position, event_name)
    destination = gathering_center + Vector3(cos(angle) * ring, 0.0, sin(angle) * ring)
    event_timer = maxf(event_timer, duration)
    _activity_name = activity
    _activity_timer = duration
    if is_instance_valid(_phone_prop):
        _phone_prop.visible = activity == "record_clip"
    set_meta("attending_city_event", event_name)

func accept_help() -> bool:
    if panic_timer <= 0.0:
        return false
    panic_timer = 0.0
    pause_timer = 1.2
    walk_speed = base_walk_speed
    destination = social_position
    _activity_name = "look_around"
    react_to_player_action("help")
    remember_event("you helped me get somewhere safe after the street incident")
    return true

func _get_civic_destination() -> Vector3:
    var destinations: Array[Vector3] = []
    if occupation in ["Nurse", "Doctor", "Paramedic", "Veterinarian", "Social worker"]:
        destinations.append(Vector3(-38.0, 1.0, 44.0))
    if occupation in ["Fitness coach", "Personal trainer", "Boxing trainer", "Athlete", "Jogger"]:
        destinations.append(Vector3(0.0, 1.0, 44.0))
    if occupation in ["Software engineer", "Drone technician", "Electrician", "DIY inventor", "Research assistant"]:
        destinations.append(Vector3(25.0, 1.0, -28.0))
    if occupation in ["Retail worker", "Fashion designer", "Hair stylist", "Photographer", "Artist"]:
        destinations.append(Vector3(-24.0, 1.0, -28.0))
    if occupation in ["Courier", "Delivery rider", "Bus driver", "Taxi driver", "Warehouse worker"]:
        destinations.append(Vector3(-15.0, 1.0, -34.0))
        destinations.append(Vector3(15.0, 1.0, 34.0))
    # Residents favor recognizable destinations in their own neighborhood,
    # while still crossing district lines for work, services and social life.
    match district_name:
        "Neon Market":
            destinations.append(Vector3(-58.0, 1.0, -48.0))
            destinations.append(Vector3(-24.0, 1.0, -28.0))
        "Glassline Financial":
            destinations.append(Vector3(58.0, 1.0, -48.0))
            destinations.append(Vector3(25.0, 1.0, -28.0))
        "Foundry Row":
            destinations.append(Vector3(-58.0, 1.0, 48.0))
            destinations.append(Vector3(-35.0, 1.0, 25.0))
        "Harbor Circuit":
            destinations.append(Vector3(58.0, 1.0, 48.0))
            destinations.append(Vector3(38.0, 1.0, 44.0))
        "Old Quarter":
            destinations.append(Vector3(0.0, 1.0, -82.0))
            destinations.append(Vector3(-15.0, 1.0, -34.0))
        "Skygarden Heights":
            destinations.append(Vector3(0.0, 1.0, 82.0))
            destinations.append(Vector3(0.0, 1.0, 44.0))
    destinations.append(Vector3(-58.0, 1.0, -58.0))
    destinations.append(Vector3(0.0, 1.0, 82.0))
    destinations.append(Vector3(58.0, 1.0, 58.0))
    destinations.append(Vector3(0.0, 1.0, 0.0))
    var index := abs(citizen_name.hash() + int(schedule_offset)) % destinations.size()
    return destinations[index]

func _choose_speech_profile() -> void:
    # Voice is a personal style, not assigned from skin tone or heritage.
    var profiles: Array[String] = [
        "Modern City Casual", "Fast-Talking Hustler", "Laid-Back Creative",
        "Polished Professional", "Playful Club Scene", "Skater Casual",
        "Neighborhood Elder", "Streetball Competitive", "Underground Music",
        "Tech-Savvy Minimal", "Warm Community Voice", "Blunt No-Nonsense",
        "Global City Mix", "Night Shift Slang"
    ]
    var voice_rng := RandomNumberGenerator.new()
    voice_rng.seed = abs(citizen_name.hash()) + 736291
    speech_profile = profiles[voice_rng.randi_range(0, profiles.size() - 1)]
    slang_level = voice_rng.randf_range(0.15, 0.9)
    speech_cadence = ["measured", "quick", "laid-back", "punchy", "expressive"][voice_rng.randi_range(0, 4)]

func _voice_opening() -> String:
    match speech_profile:
        "Fast-Talking Hustler":
            return ["Yo, what's the move? ", "Aight, talk to me. ", "You got a minute? "][_rng.randi_range(0, 2)]
        "Laid-Back Creative":
            return ["Hey, good energy. ", "What's inspiring you today? ", "Peace, how's your day flowing? "][_rng.randi_range(0, 2)]
        "Playful Club Scene":
            return ["Ayy, you outside tonight? ", "What's good, superstar? ", "The whole block's buzzing. "][_rng.randi_range(0, 2)]
        "Skater Casual":
            return ["Yo, what's up? ", "All good? ", "You catching the vibe? "][_rng.randi_range(0, 2)]
        "Neighborhood Elder":
            return ["How you holding up? ", "Good to see a familiar face. ", "Take your time, what's going on? "][_rng.randi_range(0, 2)]
        "Streetball Competitive":
            return ["What's the score, what's the word? ", "You ready to make a play? ", "Big energy out here. "][_rng.randi_range(0, 2)]
        "Underground Music":
            return ["Yo, you heard the new sound? ", "The frequency's different tonight. ", "Stay tuned, something's dropping. "][_rng.randi_range(0, 2)]
        "Tech-Savvy Minimal":
            return ["Hey. You tapped into the city feed? ", "What's your signal? ", "Everything connected today. "][_rng.randi_range(0, 2)]
        "Warm Community Voice":
            return ["Hey neighbor, how are you? ", "Good to see you out here. ", "We're looking out for each other. "][_rng.randi_range(0, 2)]
        "Blunt No-Nonsense":
            return ["Yeah? What's up? ", "Make it quick, I'm moving. ", "Talk straight to me. "][_rng.randi_range(0, 2)]
        "Night Shift Slang":
            return ["You still up? Whole city's on a different clock. ", "Night's young, stay sharp. ", "You know how this shift goes. "][_rng.randi_range(0, 2)]
        "Global City Mix":
            return ["Hey, what's happening? ", "Good to link up. ", "City's bringing everybody together. "][_rng.randi_range(0, 2)]
        "Polished Professional":
            return ["Hello. How's everything progressing? ", "Good to see you. What's the update? ", "Hope your day's going smoothly. "][_rng.randi_range(0, 2)]
        _:
            return ["Hey, what's good? ", "How's it going? ", "What's happening? "][_rng.randi_range(0, 2)]

func _voice_flavor(line: String) -> String:
    if slang_level < 0.32:
        return line
    var tags: Array[String] = ["for real", "no doubt", "that's the move", "good looks", "say less"]
    var tag := tags[_rng.randi_range(0, tags.size() - 1)]
    if speech_profile in ["Polished Professional", "Neighborhood Elder", "Warm Community Voice"] and slang_level < 0.72:
        return line
    if slang_level > 0.72 and not line.is_empty():
        return line + " " + tag + "."
    if speech_cadence == "punchy" and not line.is_empty():
        return line + " " + tag + "."
    return line

func _choose_faction() -> String:
    if occupation in ["Police officer", "Detective", "Firefighter", "Paramedic"]:
        return "City Services"
    if occupation in ["Gang lookout", "Fence", "Fixer", "Bodyguard", "Black-market broker", "Street racer"]:
        return "Underworld Network"
    if occupation in ["DJ", "Club owner", "Bartender", "Club promoter"]:
        return "Nightlife Circuit"
    if occupation in ["Scientist", "Cybersecurity analyst", "Drone technician", "Software tester"]:
        return "Tech Collective"
    return "Independent"

func _make_background() -> String:
    var origins := ["grew up in the old transit quarter", "moved here for work", "is rebuilding after a family setback", "runs a side hustle after hours", "is studying for a career change", "knows the neighborhood better than most"]
    return citizen_name + " has " + cultural_heritage + " heritage and " + origins[_rng.randi_range(0, origins.size() - 1)] + "."

func remember_event(event_text: String) -> void:
    var clean_event := event_text.strip_edges()
    if clean_event.is_empty():
        return
    # Keep the memory journal useful: repeated incidents refresh recency
    # instead of filling every slot with the same event.
    if memory.has(clean_event):
        memory.erase(clean_event)
    memory.append(clean_event)
    while memory.size() > 8:
        memory.pop_front()

func _recent_memory_summary() -> String:
    if memory.is_empty():
        return "We haven't crossed paths before."
    if memory.size() == 1:
        return "I remember: " + str(memory[memory.size() - 1]) + "."
    var latest := str(memory[memory.size() - 1])
    var previous := str(memory[memory.size() - 2])
    return "I remember " + previous + ", and more recently " + latest + "."

func update_district_control(tier: String) -> void:
    if tier == district_control_tier:
        return
    district_control_tier = tier
    # Territory changes influence the resident's social confidence and vigilance.
    match district_control_tier:
        "GANG-DOMINATED":
            district_social_chance = 0.22
            district_watchfulness = 1.0
        "COMMUNITY-BACKED":
            district_social_chance = 0.76
            district_watchfulness = 0.25
        "PLAYER CONTROL", "SECURED":
            district_social_chance = 0.82
            district_watchfulness = 0.15
        "LOCAL INFLUENCE":
            district_social_chance = 0.64
            district_watchfulness = 0.45
        _:
            district_social_chance = 0.48
            district_watchfulness = 0.7
    _activity_timer = minf(_activity_timer, 0.8)

func update_faction_standing(member_faction: String, standing: String) -> void:
    if member_faction != faction or standing == faction_standing:
        return
    faction_standing = standing
    remember_event("faction standing changed to " + standing.to_lower() + " with " + member_faction)


func _faction_standing_dialogue() -> String:
    if faction == "Independent":
        return ""
    match faction_standing:
        "HOSTILE":
            return " My people don't trust the way things are going with our crew. "
        "KNOWN":
            return " Word about your actions is getting around our circle. "
        "RESPECTED":
            return " You've earned real respect with our people. "
        "ALLIED":
            return " We're aligned now. Our people look out for each other. "
        _:
            return ""


func _district_control_dialogue() -> String:
    match district_control_tier:
        "GANG-DOMINATED":
            return " Keep your head down around here. The crews run this block. "
        "COMMUNITY-BACKED":
            return " The neighborhood is looking out for itself lately. "
        "PLAYER CONTROL", "SECURED":
            return " Things are changing around here. People are starting to feel safer. "
        "LOCAL INFLUENCE":
            return " Folks are starting to organize on this block. "
        _:
            return " Nobody really knows who runs this block yet. "

func get_relationship_status() -> String:
    if relationship <= -0.6:
        return "HOSTILE"
    if relationship <= -0.2:
        return "DISTRUSTFUL"
    if relationship < 0.25:
        return "NEUTRAL"
    if relationship < 0.65:
        return "FRIENDLY"
    return "TRUSTED"


func _relationship_reaction_line() -> String:
    match get_relationship_status():
        "HOSTILE":
            return "I remember what you did. Keep your distance. "
        "DISTRUSTFUL":
            return "I'm still not sure I can trust you. "
        "FRIENDLY":
            return "It's good seeing someone who treats people right. "
        "TRUSTED":
            return "You're one of the few people around here I can count on. "
        _:
            return ""


func _current_context_line() -> String:
    # Dialogue reacts to what this resident is doing right now, not only their
    # fixed personality and occupation profile.
    if panic_timer > 0.0:
        return "I'm still shaken up after what happened nearby. "
    if event_timer > 0.0:
        var event_name := str(get_meta("attending_city_event", "the neighborhood event"))
        return "I'm here for " + event_name + ". The block could use more nights like this. "
    if weather_condition == "STORM":
        return "This electric storm has everybody moving careful. "
    if weather_condition == "RAIN":
        return "Trying to stay dry out here. "
    match _activity_name:
        "phone", "record_clip":
            return "I'm catching up on the city feed right now. "
        "dance", "listen_music", "street_perform":
            return "The sound on this block is different today. "
        "exercise", "practice_move":
            return "Keeping the body sharp. You never know what the day brings. "
        "work_gesture":
            return "Busy shift, but we keep the neighborhood moving. "
        "take_photo":
            return "There's always a new angle to this city. "
        "read":
            return "Trying to learn something new between stops. "
        "eat":
            return "Had to grab a quick bite before getting back to it. "
        "inspect_gear":
            return "Making sure my equipment is ready before I head out. "
        "chat":
            return "Good conversations make this place feel smaller. "
        "seek_cover":
            return "I'm waiting for the weather to ease up. "
        _:
            return ""


func _routine_context_line() -> String:
    var phase := int(fposmod(routine_clock + schedule_offset, 1800.0) / 600.0)
    if weather_condition == "RAIN" or weather_condition == "STORM":
        return "I'm adjusting my plans to stay out of the weather. "
    match phase:
        0:
            return "I'm on my " + occupation.to_lower() + " shift around " + district_name + ". "
        1:
            if event_timer > 0.0:
                return "I'm making time for the neighborhood tonight. "
            return "I usually catch up with friends around " + district_name + " about now. "
        _:
            if abs(citizen_name.hash()) % 4 == 0:
                return "I'm heading back toward home after a long day. "
            return "I'm making a stop around the city before I call it a night. "

func speak_to_player() -> String:
    relationship = clampf(relationship + 0.08, -1.0, 1.0)
    known_player_actions["talk"] = int(known_player_actions.get("talk", 0)) + 1
    var greeting := _voice_opening()
    if relationship < -0.25:
        greeting = "I don't know you like that. "
    elif relationship > 0.45:
        greeting = "Good to see you again. "
    var line := ""
    match personality:
        "Optimistic":
            line = "This city can still become something great. "
        "Cynical":
            line = "Everybody's selling something around here. "
        "Bold":
            line = "If trouble starts, don't expect me to run. "
        "Shy":
            line = "Sorry, I'm not great at talking to strangers. "
        "Curious":
            line = "You ever wonder what goes on behind those locked doors? "
        "Ambitious":
            line = "I'm working on a way to get out of this district. "
        "Funny":
            line = "I had a plan today. Then the city happened. "
        "Protective":
            line = "Keep your eyes open. People here look after their own. "
        "Creative":
            line = "This city is full of stories if you know where to look. "
        "Independent":
            line = "I do things my own way. "
        _:
            line = "Just trying to get through the day. "
    var relationship_line := _relationship_reaction_line()
    if not relationship_line.is_empty():
        line = relationship_line
    var job_line := "I'm a " + occupation.to_lower() + " around " + district_name + ". "
    var hobby_line := "Off the clock, I'm into " + interest.to_lower() + ". "
    var district_line := _district_control_dialogue()
    var faction_line := _faction_standing_dialogue()
    var context_line := _current_context_line()
    if temperament == "Hot-headed" and relationship < 0.2:
        return citizen_name + ": What do you want? Don't waste my time." + _district_control_dialogue()
    if temperament == "Nervous":
        return citizen_name + ": " + greeting + "Things feel tense lately. " + _district_control_dialogue() + _recent_memory_summary()
    return citizen_name + ": " + _voice_flavor(greeting + line + job_line + district_line + faction_line + context_line + _routine_context_line() + hobby_line) + _recent_memory_summary()

func react_to_player_action(action: String) -> void:
    if action == "help":
        relationship = clampf(relationship + 0.35, -1.0, 1.0)
        known_player_actions["help"] = int(known_player_actions.get("help", 0)) + 1
        remember_event("you helped me")
    elif action == "threaten":
        relationship = clampf(relationship - 0.45, -1.0, 1.0)
        known_player_actions["threaten"] = int(known_player_actions.get("threaten", 0)) + 1
        remember_event("you threatened me")
