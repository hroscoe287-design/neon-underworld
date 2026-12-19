extends CharacterBody3D
class_name CityCitizen

## Original procedural NPC art direction: grounded open-world crowd variety,
## bold graphic-novel silhouettes, and optimistic/dystopian future-city details.
## No character is a recreation of a copyrighted game, comic, or real person.

var citizen_name: String = "Unknown"
var occupation: String = "Resident"
var personality: String = "Friendly"
var temperament: String = "Calm"
var interest: String = "Music"
var background: String = "New to the district"
var faction: String = "Independent"
var style_archetype: String = "Streetwear"
var home_position: Vector3
var work_position: Vector3
var social_position: Vector3
var relationship: float = 0.0
var routine_clock: float = 0.0
var destination: Vector3
var pause_timer: float = 0.0
var walk_speed: float = 1.5
var body_color: Color = Color(0.2, 0.7, 0.9)
var skin_color: Color = Color(0.58, 0.39, 0.28)
var hair_color: Color = Color(0.08, 0.055, 0.045)
var accent_color: Color = Color(0.05, 0.8, 1.0)
var pants_color: Color = Color(0.08, 0.1, 0.16)
var memory: Array[String] = []
var known_player_actions: Dictionary = {"help": 0, "threaten": 0, "talk": 0}
var _gravity: float = 18.0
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
    "Afrofuturist", "Analog Punk", "Transit Commuter", "Bio-Urban"
]
const ACCENTS: Array[Color] = [
    Color(0.05, 0.82, 1.0), Color(1.0, 0.12, 0.48),
    Color(0.72, 0.42, 1.0), Color(0.94, 0.72, 0.22),
    Color(0.18, 0.9, 0.55), Color(1.0, 0.38, 0.16),
    Color(0.82, 0.9, 0.96), Color(0.22, 0.52, 1.0)
]

func configure(profile_name: String, job: String, trait: String, mood: String, hobby: String, color: Color, home: Vector3, work: Vector3, social: Vector3) -> void:
    citizen_name = profile_name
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
    _rng.seed = abs(profile_name.hash()) + 918273
    skin_color = SKIN_TONES[_rng.randi_range(0, SKIN_TONES.size() - 1)]
    hair_color = HAIR_COLORS[_rng.randi_range(0, HAIR_COLORS.size() - 1)]
    accent_color = ACCENTS[_rng.randi_range(0, ACCENTS.size() - 1)]
    pants_color = Color(body_color.r * 0.28, body_color.g * 0.28, body_color.b * 0.32).clamp(Color(0.025, 0.025, 0.035), Color(0.28, 0.3, 0.36))
    style_archetype = STYLE_NAMES[_rng.randi_range(0, STYLE_NAMES.size() - 1)]
    faction = _choose_faction()
    background = _make_background()

func _ready() -> void:
    _build_appearance()
    pause_timer = float(abs(citizen_name.hash()) % 8) * 0.4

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

func _build_appearance() -> void:
    var outfit := Node3D.new()
    outfit.name = "ProceduralOutfit"
    add_child(outfit)

    var body_height := _rng.randf_range(1.48, 1.88)
    var build_scale := _rng.randf_range(0.88, 1.14)
    outfit.scale = Vector3(build_scale, body_height / 1.68, build_scale)

    # Layered torso, shoulders, limbs and shoes make a readable human silhouette.
    _add_capsule(outfit, "Torso", Vector3(0.0, 0.98, 0.0), 0.32, 0.9, body_color)
    _add_capsule(outfit, "Neck", Vector3(0.0, 1.48, 0.0), 0.105, 0.24, skin_color)
    _add_capsule(outfit, "Head", Vector3(0.0, 1.73, 0.0), 0.235, 0.48, skin_color)
    _add_capsule(outfit, "LeftLeg", Vector3(-0.13, 0.39, 0.0), 0.115, 0.76, pants_color)
    _add_capsule(outfit, "RightLeg", Vector3(0.13, 0.39, 0.0), 0.115, 0.76, pants_color)
    _add_capsule(outfit, "LeftArm", Vector3(-0.39, 1.04, 0.0), 0.095, 0.72, body_color)
    _add_capsule(outfit, "RightArm", Vector3(0.39, 1.04, 0.0), 0.095, 0.72, body_color)
    _add_capsule(outfit, "LeftHand", Vector3(-0.4, 0.63, 0.0), 0.075, 0.17, skin_color)
    _add_capsule(outfit, "RightHand", Vector3(0.4, 0.63, 0.0), 0.075, 0.17, skin_color)
    _add_box(outfit, "LeftShoe", Vector3(-0.13, 0.055, -0.075), Vector3(0.2, 0.12, 0.34), accent_color)
    _add_box(outfit, "RightShoe", Vector3(0.13, 0.055, -0.075), Vector3(0.2, 0.12, 0.34), accent_color)

    # Hair silhouette variation: cropped cap, swept crest, bun, or hood-like profile.
    var hair_style := _rng.randi_range(0, 4)
    if hair_style == 0:
        _add_capsule(outfit, "HairCap", Vector3(0.0, 1.94, 0.015), 0.24, 0.2, hair_color)
    elif hair_style == 1:
        _add_box(outfit, "HairCrest", Vector3(0.0, 1.99, -0.015), Vector3(0.34, 0.19, 0.28), hair_color)
    elif hair_style == 2:
        _add_capsule(outfit, "HairBun", Vector3(0.0, 1.91, 0.17), 0.12, 0.22, hair_color)
        _add_capsule(outfit, "HairTop", Vector3(0.0, 1.96, 0.0), 0.23, 0.12, hair_color)
    elif hair_style == 3:
        _add_box(outfit, "Hood", Vector3(0.0, 1.76, 0.09), Vector3(0.48, 0.43, 0.2), body_color)
    else:
        _add_capsule(outfit, "LongHair", Vector3(0.0, 1.77, 0.16), 0.245, 0.48, hair_color)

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

func _physics_process(delta: float) -> void:
    routine_clock += delta
    if routine_clock >= 45.0:
        routine_clock = 0.0
        _choose_routine_destination()
    pause_timer = maxf(0.0, pause_timer - delta)
    if pause_timer <= 0.0:
        var offset := destination - global_position
        offset.y = 0.0
        if offset.length() < 1.3:
            pause_timer = 3.0 + float(abs(citizen_name.hash()) % 5)
            _choose_routine_destination()
        else:
            var direction := offset.normalized()
            velocity.x = direction.x * walk_speed
            velocity.z = direction.z * walk_speed
            rotation.y = atan2(-direction.x, -direction.z)
    else:
        velocity.x = move_toward(velocity.x, 0.0, delta * 2.5)
        velocity.z = move_toward(velocity.z, 0.0, delta * 2.5)
    if not is_on_floor():
        velocity.y -= _gravity * delta
    else:
        velocity.y = -0.3
    move_and_slide()

func _choose_routine_destination() -> void:
    var phase := int(Time.get_ticks_msec() / 45000) % 3
    if phase == 0:
        destination = work_position
    elif phase == 1:
        destination = social_position
    else:
        destination = home_position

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
    return citizen_name + " " + origins[_rng.randi_range(0, origins.size() - 1)] + "."

func remember_event(event_text: String) -> void:
    if event_text.strip_edges().is_empty():
        return
    memory.append(event_text)
    if memory.size() > 8:
        memory.pop_front()

func _recent_memory_summary() -> String:
    if memory.is_empty():
        return "We haven't crossed paths before."
    return "I remember: " + memory[memory.size() - 1] + "."

func speak_to_player() -> String:
    relationship = clampf(relationship + 0.08, -1.0, 1.0)
    known_player_actions["talk"] = int(known_player_actions.get("talk", 0)) + 1
    var greeting := "Hey. "
    if relationship < -0.25:
        greeting = "I don't know you. "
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
    var job_line := "I'm a " + occupation.to_lower() + " with the " + faction.to_lower() + ". "
    var hobby_line := "Off the clock, I'm into " + interest.to_lower() + ". "
    if temperament == "Hot-headed" and relationship < 0.2:
        return citizen_name + ": What do you want? Don't waste my time."
    if temperament == "Nervous":
        return citizen_name + ": " + greeting + "Things feel tense lately. " + _recent_memory_summary()
    return citizen_name + ": " + greeting + line + job_line + hobby_line + _recent_memory_summary()

func react_to_player_action(action: String) -> void:
    if action == "help":
        relationship = clampf(relationship + 0.35, -1.0, 1.0)
        known_player_actions["help"] = int(known_player_actions.get("help", 0)) + 1
        remember_event("you helped me")
    elif action == "threaten":
        relationship = clampf(relationship - 0.45, -1.0, 1.0)
        known_player_actions["threaten"] = int(known_player_actions.get("threaten", 0)) + 1
        remember_event("you threatened me")
