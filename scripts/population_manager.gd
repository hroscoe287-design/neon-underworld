extends Node
class_name CityPopulationManager

## Two million deterministic resident identities; only a small nearby subset is
## instantiated as full 3D actors. This avoids creating millions of scene nodes.

const TOTAL_POPULATION: int = 2000000
const DESKTOP_RESIDENT_BUDGET: int = 112
const MOBILE_RESIDENT_BUDGET: int = 48
const DESKTOP_STREAM_RADIUS: float = 80.0
const MOBILE_STREAM_RADIUS: float = 60.0
const DESKTOP_DESPAWN_RADIUS: float = 104.0
const MOBILE_DESPAWN_RADIUS: float = 76.0
const STREAM_INTERVAL: float = 2.0
const RESIDENT_SPAWNS_PER_FRAME: int = 8
const CITIZEN_SCRIPT = preload("res://scripts/city_citizen.gd")

const FIRST_NAMES: Array[String] = [
    "Amara", "Jordan", "Luis", "Tariq", "Grace", "Elena", "Caleb", "Zuri",
    "Owen", "Camila", "Rafael", "Mina", "DeShawn", "Lena", "Isaac", "Fatima",
    "Ethan", "Simone", "Diego", "Harper", "Nikhil", "Tessa", "Gabriel", "Yara",
    "Miles", "Anika", "Javier", "Brooke", "Samir", "Kiara", "Victor", "June",
    "Avery", "Imani", "Leo", "Sana", "Malik", "Priya", "Andre", "Sofia",
    "Noah", "Keisha", "Marcus", "Valentina", "Felix", "Maya", "Darius", "Inez",
    "Aaliyah", "Mateo", "Jun", "Mei", "Ari", "Renee", "Kofi", "Nadia",
    "Emilio", "Sasha", "Tomas", "Layla", "Ezra", "Mariam", "Rory", "Dante",
    "Celeste", "Hugo", "Tiana", "Bastien", "Amir", "Luz", "Niko", "Serena",
    "Cass", "Jules", "Milan", "Asha", "Zane", "Noemi", "Ravi", "Brielle",
    "Dmitri", "Esme", "Kendall", "Omar", "Suki", "Micah", "Anwar", "Freya",
    "Quinn", "Talia", "Ramon", "Indira", "Sol", "Elias", "Marlowe", "Yuki",
    "Aiko", "Bodhi", "Cleo", "Darius", "Eden", "Farah", "Gianni", "Hana",
    "Ilya", "Juno", "Kai", "Leila", "Maddox", "Nia", "Orion", "Paloma",
    "Rhea", "Soren", "Tenzin", "Uma", "Vera", "Wes", "Xiomara", "Yael",
    "Zoya", "Abel", "Bianca", "Cyrus", "Dahlia", "Enzo", "Faye", "Gideon",
    "Hiro", "Isla", "Jamal", "Kira", "Lucia", "Marcel", "Nolan", "Opal",
    "Pilar", "Rafi", "Sloane", "Thiago", "Una", "Vikram", "Willow", "Xavier",
    "Yasmin", "Zeke", "Amina", "Blaise", "Corinne", "Dion", "Elio", "Fern"
]
const LAST_NAMES: Array[String] = [
    "Bennett", "Rivera", "Patel", "Washington", "Foster", "Nguyen", "Turner",
    "Ahmed", "Price", "Santos", "Murphy", "Thompson", "Wong", "Campbell",
    "Hassan", "Brooks", "Diaz", "Morgan", "Reyes", "Parker", "James", "Wilson",
    "Khan", "Baker", "Robinson", "Lopez", "Edwards", "Clark", "Young", "Mitchell",
    "Carter", "Bell", "Adams", "Flores", "Ward", "Collins", "Okafor", "Kim",
    "Petrov", "Nakamura", "Singh", "Mensah", "Dubois", "Hernandez", "Kowalski",
    "Ibrahim", "Bouchard", "Sato", "Ali", "Fischer", "Costa", "Moretti",
    "Chavez", "Osei", "Park", "Ivanov", "Kaur", "Sullivan", "Mbeki", "Yamamoto",
    "Novak", "Rahman", "Bennett", "Silva", "Gonzalez", "Haddad", "Bauer",
    "Larsen", "Morrison", "Das", "Rossi", "Fujimoto", "Mensah", "Clarke",
    "Okoye", "Serrano", "Van Dijk", "MacLeod", "Schneider", "Ferreira",
    "Papadopoulos", "Gold", "Bouchard", "Kowalczyk", "Petrescu", "Alvarez",
    "Devereaux", "Svensson", "O'Connell", "Yilmaz", "Suleiman", "Costa",
    "Bianchi", "Tanaka", "Chowdhury", "Mendoza", "Dubois", "Kaur"
]
const CULTURAL_HERITAGES: Array[String] = [
    "Chinese", "Dutch", "Scottish", "German", "Portuguese", "Spanish",
    "Mexican", "Italian", "Greek", "Jewish diaspora", "African diaspora",
    "West African", "East African", "North African", "Caribbean",
    "African American", "Indigenous North American", "First Nations",
    "Māori", "Samoan", "Filipino", "Vietnamese", "Korean", "Japanese",
    "South Asian", "Punjabi", "Tamil", "Bengali", "Pakistani", "Persian",
    "Arab", "Turkish", "Armenian", "Lebanese", "Brazilian", "Colombian",
    "Peruvian", "Cuban", "Puerto Rican", "Dominican", "Irish", "Welsh",
    "English", "French", "Polish", "Ukrainian", "Russian", "Scandinavian",
    "Swedish", "Norwegian", "Danish", "Finnish", "Balkan", "Roma",
    "Ashkenazi Jewish", "Sephardi Jewish", "Mizrahi Jewish", "Ethiopian",
    "Haitian", "Jamaican", "Trinidadian", "Indonesian", "Thai", "Malaysian",
    "Cambodian", "Tibetan", "Nepali", "Sri Lankan", "Pacific Islander",
    "Mixed and multi-heritage", "Diaspora and blended backgrounds"
]
const JOBS: Array[String] = [
    "Nurse", "Bus driver", "Teacher", "Barista", "Construction worker",
    "Accountant", "Delivery rider", "Chef", "Electrician", "Hair stylist",
    "Architect", "Security guard", "College student", "Lawyer", "Firefighter",
    "Cleaner", "Retail worker", "Social worker", "Photographer", "Personal trainer",
    "DJ", "Warehouse worker", "Veterinarian", "Plumber", "Entrepreneur",
    "Software tester", "Artist", "Librarian", "Real-estate agent", "Bartender",
    "Journalist", "Transit mechanic", "Dental assistant", "Paramedic",
    "Landscaper", "Community organizer", "Police officer", "Detective",
    "Mechanic", "Cybersecurity analyst", "Pilot", "Scientist", "Chef",
    "Street vendor", "Club owner", "Courier", "Gang lookout", "Fence",
    "Underground medic", "Fixer", "Private investigator", "Bodyguard",
    "Street racer", "Dock worker", "Drone technician", "Black-market broker",
    "School principal", "Daycare worker", "Professor", "Research assistant",
    "Judge", "Public defender", "Court clerk", "City planner", "Civil engineer",
    "Architectural welder", "Transit dispatcher", "Train operator", "Taxi pilot",
    "Courier coordinator", "Food-truck owner", "Pastry chef", "Restaurant manager",
    "Hotel concierge", "Housekeeper", "Building superintendent", "Electrician",
    "Solar installer", "Water technician", "Waste collector", "Urban farmer",
    "Botanist", "Animal rescuer", "Veterinary surgeon", "Pharmacist",
    "ER doctor", "Radiology technician", "Therapist", "Caregiver",
    "Fitness coach", "Boxing trainer", "Professional gamer", "Esports coach",
    "Stream producer", "Sound engineer", "Film editor", "Actor", "Stunt performer",
    "Fashion model", "Tailor", "Jewelry maker", "Tattoo artist", "Muralist",
    "Museum curator", "Archivist", "Translator", "Sign-language interpreter",
    "Financial analyst", "Bank teller", "Insurance investigator", "Startup founder",
    "Venture capitalist", "Union organizer", "Political aide", "Lobbyist",
    "Investigative auditor", "Private security chief", "Cybercrime investigator",
    "Network engineer", "AI trainer", "Robotics engineer", "Bio-tech researcher",
    "Quantum technician", "3D-printing operator", "Repair-shop owner",
    "Scrap dealer", "Salvage diver", "Ship captain", "Port inspector",
    "Air-traffic controller", "Flight attendant", "Pilot instructor",
    "Emergency dispatcher", "Search-and-rescue worker", "Fire inspector",
    "Patrol officer", "Forensics analyst", "Corrections officer",
    "Community advocate", "Shelter coordinator", "Street outreach worker",
    "Night-market vendor", "Club DJ", "Promoter", "Bouncer", "Talent manager",
    "Smuggler", "Data thief", "Counterfeit artist", "Illegal racer crew chief",
    "Protection broker", "Information dealer", "Underground mechanic",
    "Black-market courier", "Safehouse operator", "Hacker-for-hire",
    "Corporate spy", "Debt collector", "Fence network manager", "Urban beekeeper", "Solar-grid inspector",
    "Augmented-reality guide", "Community nurse", "Bike-share mechanic",
    "Street-food courier", "Podcast host", "Indie game developer",
    "Accessibility designer", "Recycling artist", "Rooftop gardener",
    "Night-shift baker", "Transit cleaner", "Drone photographer",
    "Music teacher", "Youth mentor", "Piercing artist", "Sound curator",
    "Climate researcher", "Robotics tutor", "Personal shopper",
    "Courier dispatcher", "Festival technician", "Park ranger",
    "Museum guide", "Home energy auditor", "Emergency medic",
    "Neighborhood mediator", "Urban beekeeper"
]
const TRAITS: Array[String] = [
    "Optimistic", "Cynical", "Bold", "Shy", "Curious", "Ambitious", "Funny",
    "Protective", "Patient", "Independent", "Creative", "Practical", "Reserved",
    "Outgoing", "Empathetic", "Competitive", "Disciplined", "Rebellious",
    "Diplomatic", "Suspicious", "Generous", "Impulsive", "Methodical",
    "Charismatic", "Stubborn", "Observant", "Loyal", "Restless"
]
const MOODS: Array[String] = [
    "Calm", "Nervous", "Hot-headed", "Easygoing", "Focused", "Restless"
]
const HOBBIES: Array[String] = [
    "cooking", "basketball", "live music", "gardening", "gaming", "reading",
    "photography", "motorcycles", "fashion", "hiking", "dance", "science",
    "old movies", "street art", "cars", "chess", "fitness", "collecting records",
    "volunteering", "fishing", "robotics", "comedy", "nightlife", "technology",
    "skateboarding", "poetry", "fashion design", "drone racing", "street racing",
    "woodworking", "ceramics", "martial arts", "birdwatching", "astronomy",
    "home brewing", "urban farming", "beat making", "cosplay", "tabletop games",
    "motor repair", "sailing", "language exchange", "volunteer patrol",
    "collecting antiques", "virtual reality", "parkour", "mountain biking",
    "beatboxing", "DJ mixing", "sneaker customization", "fashion upcycling",
    "roller skating", "breakdance", "street photography", "spoken-word poetry",
    "drone videography", "community gardening", "bouldering", "e-sports",
    "robotics clubs", "bike restoration", "food blogging", "makeup artistry",
    "vinyl collecting", "urban exploration", "graffiti lettering",
    "salsa dancing", "sound-system building", "holographic art"
]
const COLORS: Array[Color] = [
    Color(0.82, 0.48, 0.34), Color(0.25, 0.55, 0.78),
    Color(0.72, 0.36, 0.62), Color(0.28, 0.68, 0.48),
    Color(0.82, 0.68, 0.3), Color(0.48, 0.42, 0.76),
    Color(0.22, 0.68, 0.72), Color(0.78, 0.38, 0.28)
]

var world_root: Node3D
var player: Node3D
var shared_citizens: Array
var streamed: Dictionary = {}
var pending_resident_ids: Array[int] = []
var resident_records: Dictionary = {}
var next_resident_id: int = 18
var stream_clock: float = 0.0
var total_population: int = TOTAL_POPULATION

func initialize_population(root: Node3D, player_node: Node3D, citizens: Array) -> void:
    world_root = root
    player = player_node
    shared_citizens = citizens
    _refresh_stream()

func _get_stream_limit() -> int:
    return MOBILE_RESIDENT_BUDGET if OS.has_feature("mobile") else DESKTOP_RESIDENT_BUDGET

func _get_stream_radius() -> float:
    return MOBILE_STREAM_RADIUS if OS.has_feature("mobile") else DESKTOP_STREAM_RADIUS

func _get_despawn_radius() -> float:
    return MOBILE_DESPAWN_RADIUS if OS.has_feature("mobile") else DESKTOP_DESPAWN_RADIUS

func _process(delta: float) -> void:
    if not is_instance_valid(player) or not is_instance_valid(world_root):
        pending_resident_ids.clear()
        return
    stream_clock += delta
    if stream_clock >= STREAM_INTERVAL:
        stream_clock = maxf(0.0, stream_clock - STREAM_INTERVAL)
        _refresh_stream()
    _process_pending_spawns()

func _process_pending_spawns() -> void:
    if not is_instance_valid(player) or not is_instance_valid(world_root):
        pending_resident_ids.clear()
        return
    var spawned := 0
    while not pending_resident_ids.is_empty() and spawned < RESIDENT_SPAWNS_PER_FRAME and streamed.size() < _get_stream_limit():
        var resident_id := pending_resident_ids.pop_front()
        if streamed.has(resident_id):
            continue
        var spawn_position := _get_resident_spawn_position(resident_id, player.global_position)
        _spawn_resident(resident_id, spawn_position)
        spawned += 1

func _get_resident_spawn_position(resident_id: int, player_position: Vector3) -> Vector3:
    var angle := float(resident_id * 137 % 360) * PI / 180.0
    var ring := 12.0 + float((resident_id * 17) % 4300) / 100.0
    var spawn_position := player_position + Vector3(cos(angle) * minf(ring, _get_stream_radius()), 0.0, sin(angle) * minf(ring, _get_stream_radius()))
    spawn_position.y = 1.0
    return spawn_position

func _refresh_stream() -> void:
    if not is_instance_valid(player) or not is_instance_valid(world_root):
        return
    var player_position := player.global_position
    var remove_ids: Array[int] = []
    for resident_id in streamed.keys():
        var actor: CharacterBody3D = streamed[resident_id]
        if not is_instance_valid(actor) or actor.global_position.distance_to(player_position) > _get_despawn_radius():
            remove_ids.append(int(resident_id))
    for resident_id in remove_ids:
        var old_actor: CharacterBody3D = streamed[resident_id]
        if is_instance_valid(old_actor):
            _capture_resident_record(resident_id, old_actor)
            shared_citizens.erase(old_actor)
            old_actor.queue_free()
        streamed.erase(resident_id)

    var attempts := 0
    while streamed.size() + pending_resident_ids.size() < _get_stream_limit() and attempts < _get_stream_limit() * 4:
        attempts += 1
        var resident_id := next_resident_id
        next_resident_id += 1
        if resident_id >= TOTAL_POPULATION:
            next_resident_id = 18
            resident_id = next_resident_id
            next_resident_id += 1
        if streamed.has(resident_id) or pending_resident_ids.has(resident_id):
            continue
        pending_resident_ids.append(resident_id)

func _spawn_resident(resident_id: int, spawn_position: Vector3) -> void:
    var rng := RandomNumberGenerator.new()
    rng.seed = resident_id * 7919 + 104729
    var first := FIRST_NAMES[resident_id % FIRST_NAMES.size()]
    var last := LAST_NAMES[int(resident_id / FIRST_NAMES.size()) % LAST_NAMES.size()]
    # The numeric suffix guarantees a unique identity even after name pools repeat.
    var full_name := first + " " + last + " #" + str(resident_id + 1)
    var home := spawn_position + Vector3(rng.randf_range(-18.0, 18.0), 0.0, rng.randf_range(-18.0, 18.0))
    var work := spawn_position + Vector3(rng.randf_range(-24.0, 24.0), 0.0, rng.randf_range(-24.0, 24.0))
    var social := spawn_position + Vector3(rng.randf_range(-20.0, 20.0), 0.0, rng.randf_range(-20.0, 20.0))
    var actor := CharacterBody3D.new()
    actor.set_script(CITIZEN_SCRIPT)
    actor.call("configure",
        full_name,
        JOBS[rng.randi_range(0, JOBS.size() - 1)],
        TRAITS[rng.randi_range(0, TRAITS.size() - 1)],
        MOODS[rng.randi_range(0, MOODS.size() - 1)],
        HOBBIES[rng.randi_range(0, HOBBIES.size() - 1)],
        COLORS[rng.randi_range(0, COLORS.size() - 1)],
        home, work, social,
        CULTURAL_HERITAGES[rng.randi_range(0, CULTURAL_HERITAGES.size() - 1)],
        _district_for_position(spawn_position)
    )
    actor.position = spawn_position
    actor.set("crowd_registry", shared_citizens)
    _restore_resident_record(resident_id, actor)
    actor.name = "Resident_" + str(resident_id)
    world_root.add_child(actor)
    shared_citizens.append(actor)
    streamed[resident_id] = actor

func _district_for_position(position: Vector3) -> String:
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
        var center: Vector3 = district["center"]
        var distance := position.distance_squared_to(center)
        if distance < nearest_distance:
            nearest_distance = distance
            nearest_name = str(district["name"])
    return nearest_name


func _vector_to_save_array(value: Vector3) -> Array[float]:
    return [value.x, value.y, value.z]


func _save_array_to_vector(value: Variant, fallback: Vector3) -> Vector3:
    if value is Array and value.size() == 3:
        return Vector3(float(value[0]), float(value[1]), float(value[2]))
    return fallback


func _capture_resident_record(resident_id: int, actor: CharacterBody3D) -> void:
    var resident_key := str(resident_id)
    var saved_memory: Array = actor.get("memory")
    var saved_actions: Dictionary = actor.get("known_player_actions")
    var saved_bonds: Dictionary = actor.get("social_bonds")
    var has_player_history := absf(float(actor.get("relationship"))) > 0.001 or not saved_memory.is_empty() or not saved_bonds.is_empty()
    if not has_player_history:
        for action_count in saved_actions.values():
            if int(action_count) > 0:
                has_player_history = true
                break
    if not has_player_history:
        resident_records.erase(resident_key)
        return
    resident_records[resident_key] = {
        "position": _vector_to_save_array(actor.position),
        "rotation_y": actor.rotation.y,
        "destination": _vector_to_save_array(actor.get("destination")),
        "home_position": _vector_to_save_array(actor.get("home_position")),
        "work_position": _vector_to_save_array(actor.get("work_position")),
        "social_position": _vector_to_save_array(actor.get("social_position")),
        "relationship": float(actor.get("relationship")),
        "memory": actor.get("memory").duplicate(true),
        "known_actions": actor.get("known_player_actions").duplicate(true),
        "social_bonds": actor.get("social_bonds").duplicate(true),
        "routine_clock": float(actor.get("routine_clock")),
        "schedule_offset": float(actor.get("schedule_offset")),
        "last_routine_phase": int(actor.get("_last_routine_phase")),
        "pause_timer": float(actor.get("pause_timer")),
        "walk_speed": float(actor.get("walk_speed")),
        "temperament": str(actor.get("temperament")),
        "activity_name": str(actor.get("_activity_name")),
        "activity_timer": float(actor.get("_activity_timer"))
    }


func _restore_resident_record(resident_id: int, actor: CharacterBody3D) -> void:
    var record: Dictionary = resident_records.get(str(resident_id), {})
    if record.is_empty():
        return
    actor.position = _save_array_to_vector(record.get("position", []), actor.position)
    actor.rotation.y = float(record.get("rotation_y", actor.rotation.y))
    actor.set("destination", _save_array_to_vector(record.get("destination", []), actor.get("destination")))
    actor.set("home_position", _save_array_to_vector(record.get("home_position", []), actor.get("home_position")))
    actor.set("work_position", _save_array_to_vector(record.get("work_position", []), actor.get("work_position")))
    actor.set("social_position", _save_array_to_vector(record.get("social_position", []), actor.get("social_position")))
    actor.set("relationship", float(record.get("relationship", 0.0)))
    actor.set("memory", record.get("memory", []).duplicate(true))
    actor.set("known_player_actions", record.get("known_actions", {}).duplicate(true))
    actor.set("social_bonds", record.get("social_bonds", {}).duplicate(true))
    actor.set("routine_clock", float(record.get("routine_clock", 0.0)))
    actor.set("schedule_offset", float(record.get("schedule_offset", actor.get("schedule_offset"))))
    actor.set("_last_routine_phase", int(record.get("last_routine_phase", -1)))
    actor.set("pause_timer", float(record.get("pause_timer", 0.0)))
    actor.set("walk_speed", float(record.get("walk_speed", actor.get("walk_speed"))))
    actor.set("temperament", str(record.get("temperament", actor.get("temperament"))))
    actor.set("_activity_name", str(record.get("activity_name", actor.get("_activity_name"))))
    actor.set("_activity_timer", float(record.get("activity_timer", 0.0)))


func get_save_data() -> Dictionary:
    var active_resident_ids: Array[int] = []
    for resident_id in streamed.keys():
        var actor: CharacterBody3D = streamed[resident_id]
        if is_instance_valid(actor):
            _capture_resident_record(int(resident_id), actor)
            active_resident_ids.append(int(resident_id))
    active_resident_ids.sort()
    return {
        "next_resident_id": next_resident_id,
        "active_resident_ids": active_resident_ids,
        "resident_records": resident_records.duplicate(true)
    }

func load_save_data(data: Dictionary) -> void:
    # Rebuild the streamed set from the save instead of keeping actors from the
    # previous timeline alive after a load.
    for resident_id in streamed.keys():
        var actor: CharacterBody3D = streamed[resident_id]
        if is_instance_valid(actor):
            shared_citizens.erase(actor)
            actor.queue_free()
    streamed.clear()
    pending_resident_ids.clear()

    next_resident_id = clampi(int(data.get("next_resident_id", next_resident_id)), 18, TOTAL_POPULATION - 1)
    var saved_records: Variant = data.get("resident_records", {})
    if saved_records is Dictionary:
        resident_records = saved_records.duplicate(true)
    else:
        resident_records.clear()

    var saved_active_ids: Variant = data.get("active_resident_ids", [])
    if saved_active_ids is Array:
        for saved_id in saved_active_ids:
            var resident_id := int(saved_id)
            if resident_id < 18 or resident_id >= TOTAL_POPULATION:
                continue
            if pending_resident_ids.has(resident_id):
                continue
            if pending_resident_ids.size() >= _get_stream_limit():
                break
            pending_resident_ids.append(resident_id)
    _refresh_stream()

func get_population_count() -> int:
    return TOTAL_POPULATION

func get_streamed_count() -> int:
    return streamed.size()

func get_population_summary() -> String:
    return "2,000,000 residents • " + str(streamed.size()) + " streamed 3D actors"
