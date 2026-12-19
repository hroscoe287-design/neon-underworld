extends Node3D
## Data-driven open-world layer: original factions, districts, mission hooks and safehouse hubs.
signal world_message(message: String)

const DISTRICTS := [
    {"name":"THE GLASS MILE","tag":"CORPORATE SKYLINE • ROOFTOP CLUBS","pos":Vector3(-76,0,-54),"color":Color(0.05,0.85,1.0),"kind":"district"},
    {"name":"THE SINK","tag":"UNDERCITY • BLACK MARKET • TRAP HOUSES","pos":Vector3(76,0,48),"color":Color(1.0,0.12,0.42),"kind":"district"},
    {"name":"SAINT CIRCUIT","tag":"FIGHT CLUBS • STREET CREWS","pos":Vector3(-78,0,54),"color":Color(1.0,0.55,0.08),"kind":"district"},
    {"name":"NOCTURNE HEIGHTS","tag":"VAMPIRE ELITE • OCCULT ESTATES","pos":Vector3(78,0,-62),"color":Color(0.65,0.3,1.0),"kind":"district"},
    {"name":"THE FLOODLINE","tag":"SUBWAY RUINS • CRYPTID TERRITORY","pos":Vector3(0,0,104),"color":Color(0.2,1.0,0.55),"kind":"district"},
    {"name":"AFTERGLOW","tag":"NIGHTCLUBS • ROOFTOP PARTIES","pos":Vector3(0,0,-104),"color":Color(1.0,0.25,0.65),"kind":"district"}
]
const LOCATIONS := [
    {"name":"MERCY-9 SAFEHOUSE","tag":"Recruit crew • manage hideout","pos":Vector3(-76,0,54),"kind":"crew"},
    {"name":"RED STATIC TRAP HOUSE","tag":"Fictional contraband missions • street economy","pos":Vector3(76,0,48),"kind":"hustle"},
    {"name":"THE VELVET ROOF","tag":"Rooftop club • social missions","pos":Vector3(0,0,-104),"kind":"club"},
    {"name":"IRON CORNER ARENA","tag":"Boxing • underground fight circuit","pos":Vector3(-13,0,5),"kind":"training"},
    {"name":"THE VEIL CONSULATE","tag":"Elite vampire court • infiltration missions","pos":Vector3(78,0,-62),"kind":"occult"},
    {"name":"FLOODLINE ACCESS","tag":"Cryptid hunts • abandoned transit tunnels","pos":Vector3(0,0,104),"kind":"cryptid"},
    {"name":"NEON JUSTICE SIGNAL","tag":"Meet a masked vigilante","pos":Vector3(-76,0,-54),"kind":"vigilante"}
]
const FACTIONS := [
    "Mercy-9 — recruitable neighborhood crew",
    "Chrome Serpents — rival street syndicate",
    "Velvet Knives — elite contract network",
    "The Veil — ancient vampire society",
    "Dawnwatch — independent masked vigilantes",
    "The Hollow Choir — cryptid-worshipping cult"
]
const VILLAINS := [
    "Grinwire — theatrical chaos architect",
    "Janus Vale — dual-persona crime strategist",
    "Morrowmorph — unstable synthetic shapeshifter",
    "Countess Vesper — leader of the vampire court",
    "The Pale Signal — unknown intelligence beneath the city"
]
const MISSION_ARCS := [
    "Block by Block: earn trust, recruit allies and defend neighborhood safehouses.",
    "Neon Crown: infiltrate the Glass Mile and expose a corporate surveillance cartel.",
    "House of Velvet: investigate the vampire elite and decide whether to bargain or resist.",
    "Below the Floodline: track cryptid sightings through abandoned stations and flooded tunnels.",
    "Masks in the Rain: work with, evade or expose the Dawnwatch vigilantes.",
    "The Laughing Circuit: stop Grinwire's citywide chain of staged distractions.",
    "Double Exposure: unravel Janus Vale's rival identities and competing crime fronts.",
    "Borrowed Faces: uncover Morrowmorph's origins in an illegal biotech lab."
]

var active_location: Dictionary = {}
var player: CharacterBody3D
var location_label: Label3D

func _ready() -> void:
    _build_districts()
    _build_locations()

func _mat(color: Color, glow: bool = false) -> StandardMaterial3D:
    var material := StandardMaterial3D.new()
    material.albedo_color = color
    if glow:
        material.emission_enabled = true
        material.emission = color
        material.emission_energy_multiplier = 2.2
    return material

func _build_districts() -> void:
    for district in DISTRICTS:
        var marker := MeshInstance3D.new()
        var ring := TorusMesh.new()
        ring.inner_radius = 5.2
        ring.outer_radius = 5.5
        marker.mesh = ring
        marker.position = district.pos + Vector3(0,0.08,0)
        marker.material_override = _mat(district.color, true)
        add_child(marker)
        var sign := Label3D.new()
        sign.text = district.name + "\n" + district.tag
        sign.position = district.pos + Vector3(0,3.0,0)
        sign.font_size = 24
        sign.modulate = district.color
        sign.outline_size = 8
        add_child(sign)
        var beacon := MeshInstance3D.new()
        var pillar := BoxMesh.new()
        pillar.size = Vector3(0.35,5.5,0.35)
        beacon.mesh = pillar
        beacon.position = district.pos + Vector3(0,2.75,0)
        beacon.material_override = _mat(district.color, true)
        add_child(beacon)

func _build_locations() -> void:
    for place in LOCATIONS:
        var area := Area3D.new()
        area.position = place.pos
        area.set_meta("place_data", place)
        var shape_node := CollisionShape3D.new()
        var shape := SphereShape3D.new()
        shape.radius = 5.5
        shape_node.shape = shape
        area.add_child(shape_node)
        area.body_entered.connect(_on_location_entered.bind(place))
        area.body_exited.connect(_on_location_exited.bind(place))
        add_child(area)

func _on_location_entered(body: Node3D, place: Dictionary) -> void:
    if body.is_in_group("player"):
        player = body as CharacterBody3D
        active_location = place
        world_message.emit(place.name + " • " + place.tag + " • PRESS Q / INTERACT")

func _on_location_exited(body: Node3D, place: Dictionary) -> void:
    if body == player and active_location.get("name","") == place.name:
        active_location = {}
        world_message.emit("Explore the city. Find a district marker or mission contact.")

func interact() -> void:
    if active_location.is_empty():
        world_message.emit("No contact nearby. Explore the marked districts.")
        return
    var kind: String = active_location.get("kind","")
    match kind:
        "crew":
            world_message.emit("MERCY-9: Crew recruitment hub discovered. Recruitable allies and loyalty missions are planned here.")
        "hustle":
            world_message.emit("RED STATIC: Fictional street-economy mission hub discovered. Contraband sales are represented as abstract game objectives.")
        "club":
            world_message.emit("THE VELVET ROOF: Social hub discovered. Party events, contacts and rooftop missions are planned here.")
        "occult":
            world_message.emit("THE VEIL: Vampire court discovered. Begin the House of Velvet story arc.")
        "cryptid":
            world_message.emit("FLOODLINE: Cryptid investigation discovered. Track clues into the underground.")
        "vigilante":
            world_message.emit("DAWNWATCH: A masked vigilante is watching the district. Choose alliance, rivalry or investigation.")
        "training":
            world_message.emit("Training arena: visit the marked school to learn a fighting style.")
        _:
            world_message.emit(active_location.name + " discovered.")
