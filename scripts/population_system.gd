extends Node3D
## Scalable population director: a large simulated census with a small active crowd.
## Never instantiate millions of 3D nodes. Stream a local crowd around the player instead.
signal population_message(message: String)

const CITY_CENSUS := 2400000
const ACTIVE_CROWD_TARGET := 42
const SPAWN_RADIUS := 92.0
const DESPAWN_RADIUS := 125.0

const PROFESSIONS := [
    {"role":"paramedic","traits":["calm under pressure","compassionate","blunt"],"lines":["Take care of yourself. This city eats the careless.","Med-bay is two blocks east. Don't wait until it's serious."]},
    {"role":"nurse","traits":["patient","observant","warm"],"lines":["Long shift. Longer city. You doing okay?","The clinic needs supplies again. Same story every week."]},
    {"role":"doctor","traits":["analytical","tired","idealistic"],"lines":["New implants are impressive. Their side effects aren't.","A healthy city starts with people, not corporations."]},
    {"role":"teacher","traits":["curious","encouraging","principled"],"lines":["The kids know more about tech than I do.","History matters. The future keeps repeating it."]},
    {"role":"student","traits":["ambitious","restless","funny"],"lines":["I'm building a better city in a school lab. Watch me.","Rent is wild. Dreams are expensive."]},
    {"role":"chef","traits":["loud","generous","perfectionist"],"lines":["You hungry? Everybody deserves a hot meal.","My grandmother's recipe survived three centuries."]},
    {"role":"server","traits":["quick-witted","social","overworked"],"lines":["Welcome in. Ignore the floating menu; it's moody.","The night crowd tips better, usually."]},
    {"role":"street vendor","traits":["resourceful","friendly","shrewd"],"lines":["Fresh fruit, clean batteries, good stories!","I know everybody on this block. Everybody."]},
    {"role":"mechanic","traits":["inventive","impatient","loyal"],"lines":["If it rattles, I can fix it. If it talks, that's extra.","Keep your old parts. New doesn't always mean better."]},
    {"role":"engineer","traits":["precise","curious","reserved"],"lines":["The city's power grid is one bad update from chaos.","I design prosthetics that feel like your own hand."]},
    {"role":"software developer","traits":["introverted","clever","sleep-deprived"],"lines":["I wrote the transit app. Please stop reporting the pigeons.","Everything is connected. That's the problem."]},
    {"role":"lawyer","traits":["articulate","ambitious","skeptical"],"lines":["Read the contract twice. Especially the friendly ones.","Rights don't enforce themselves."]},
    {"role":"journalist","traits":["persistent","curious","fearless"],"lines":["If you saw something, tell me what actually happened.","The truth is harder to delete than a headline."]},
    {"role":"artist","traits":["expressive","idealistic","eccentric"],"lines":["I paint the city as it feels, not as it looks.","The old world had texture. I'm bringing it back."]},
    {"role":"musician","traits":["charismatic","dreamy","spontaneous"],"lines":["Every district has its own rhythm.","You can't synthesize a real feeling."]},
    {"role":"delivery rider","traits":["energetic","street-smart","impatient"],"lines":["Shortcut? I know twelve. None are legal for bikes.","Package delivered. Gravity still undefeated."]},
    {"role":"transit operator","traits":["reliable","dry-humored","watchful"],"lines":["Last train is never really the last train here.","Please stand clear. The doors have opinions."]},
    {"role":"security guard","traits":["cautious","fair","observant"],"lines":["I keep the peace. I don't pick sides.","Big night. Keep your head on straight."]},
    {"role":"corporate analyst","traits":["polished","anxious","ambitious"],"lines":["The numbers say the city is thriving. The sidewalks disagree.","I should've taken that job in the old quarter."]},
    {"role":"financial broker","traits":["charming","calculating","competitive"],"lines":["Markets move on confidence. People move on rent.","I can read a trend. People are harder."]},
    {"role":"social worker","traits":["empathetic","determined","patient"],"lines":["Everyone deserves somewhere safe to sleep.","A little help can change an entire block."]},
    {"role":"retired veteran","traits":["disciplined","reflective","protective"],"lines":["I've seen cities change. People are what matter.","Look after your neighbors. That's how you survive."]},
    {"role":"farmer","traits":["practical","grounded","generous"],"lines":["Hydroponics keeps the towers fed. Soil still tastes better.","The old ways taught us patience."]},
    {"role":"park ranger","traits":["adventurous","knowledgeable","protective"],"lines":["Respect the wilds and they'll let you pass.","The forest isn't empty. It's listening."]},
    {"role":"fortune teller","traits":["mysterious","playful","perceptive"],"lines":["Your future has many doors. Your choices hold the keys.","I read the cards. You write the ending."]},
    {"role":"witch","traits":["wry","independent","wise"],"lines":["Magic is a name for things people haven't learned yet.","Don't confuse mystery with malice."]},
    {"role":"warlock scholar","traits":["erudite","secretive","intense"],"lines":["Old knowledge is not always safe knowledge.","The stars changed when the city was built."]},
    {"role":"frontier marshal","traits":["honorable","gruff","steadfast"],"lines":["Out here, your word still means something.","Keep your hands visible and your promises."]},
    {"role":"jungle guide","traits":["resourceful","respectful","bold"],"lines":["The Greenveil has paths older than the towers.","Listen before you step."]},
    {"role":"community elder","traits":["wise","dignified","welcoming"],"lines":["Our traditions are living things, not museum pieces.","Come learn with respect and an open mind."]},
    {"role":"cybernetic courier","traits":["fast-talking","confident","restless"],"lines":["Carbon-fiber legs. Still late for everything.","Upgrade the body, not the attitude."]},
    {"role":"prosthetics designer","traits":["creative","empathetic","meticulous"],"lines":["A replacement limb should fit the person, not the catalog.","Customization is dignity."]},
    {"role":"street racer","traits":["reckless","charming","competitive"],"lines":["The streets are a track if you know the rhythm.","Nice ride. Want to see what it can do?"]},
    {"role":"nightclub host","traits":["flirtatious","connected","dramatic"],"lines":["Guest list? I can make a name appear.","The best stories start after midnight."]}
]

const AUGMENT_STYLES := ["natural","one cybernetic arm","both cybernetic legs","ocular implant","neural interface ports","prosthetic hand","reinforced spine","synthetic lower face","bioluminescent skin tattoos"]
const DISTRICTS := [
    {"name":"Afterglow","center":Vector3(0,0,-90),"radius":42},
    {"name":"The Sink","center":Vector3(78,0,42),"radius":42},
    {"name":"Glass Mile","center":Vector3(-75,0,-48),"radius":42},
    {"name":"Saint Circuit","center":Vector3(-75,0,52),"radius":42},
    {"name":"Nocturne Heights","center":Vector3(78,0,-62),"radius":42},
    {"name":"Old Quarter","center":Vector3(-35,0,-28),"radius":36},
    {"name":"Dustwind Frontier","center":Vector3(175,0,15),"radius":30},
    {"name":"Greenveil Wilds","center":Vector3(0,0,178),"radius":34},
    {"name":"Wanderlight Caravan","center":Vector3(-175,0,10),"radius":24}
]

const BLACK_MARKET_LISTINGS := [
    {"name":"Ghostline identity mask","price":420,"desc":"Fictional disguise cosmetic and story access token"},
    {"name":"Scrap-tech prosthetic upgrade","price":680,"desc":"Cosmetic limb upgrade blueprint"},
    {"name":"Encrypted fixer introduction","price":300,"desc":"Unlocks a contact and side mission"},
    {"name":"Prototype hoverboard core","price":900,"desc":"Experimental mobility equipment"},
    {"name":"Corporate archive fragment","price":550,"desc":"Lore clue for a corporate conspiracy"},
    {"name":"Cryptid field dossier","price":260,"desc":"Investigation lead for the Floodline"}
]

var rng := RandomNumberGenerator.new()
var active_npcs: Array[Node3D] = []
var nearby_contact: Dictionary = {}
var nearby_market := false
var player_ref: Node3D
var refresh_clock := 0.0
var credits := 2500
var bought_listings: Array[String] = []

func _ready() -> void:
    rng.randomize()
    _build_market_terminal()
    _refresh_crowd()

func _process(delta: float) -> void:
    refresh_clock += delta
    if refresh_clock >= 8.0:
        refresh_clock = 0.0
        _refresh_crowd()

func _refresh_crowd() -> void:
    if not is_instance_valid(player_ref):
        var players := get_tree().get_nodes_in_group("player")
        if players.size() > 0:
            player_ref = players[0]
    if not is_instance_valid(player_ref):
        return
    for i in range(active_npcs.size() - 1, -1, -1):
        var npc := active_npcs[i]
        if not is_instance_valid(npc):
            active_npcs.remove_at(i)
        elif npc.global_position.distance_to(player_ref.global_position) > DESPAWN_RADIUS:
            npc.queue_free()
            active_npcs.remove_at(i)
    var attempts := 0
    while active_npcs.size() < ACTIVE_CROWD_TARGET and attempts < ACTIVE_CROWD_TARGET * 5:
        attempts += 1
        var district: Dictionary = DISTRICTS[rng.randi_range(0,DISTRICTS.size()-1)]
        var angle := rng.randf_range(0.0,TAU)
        var distance := rng.randf_range(8.0,float(district.radius))
        var point: Vector3 = district.center + Vector3(cos(angle)*distance,0,sin(angle)*distance)
        if point.distance_to(player_ref.global_position) > SPAWN_RADIUS:
            continue
        _spawn_citizen(point)

func _spawn_citizen(pos: Vector3) -> void:
    var profile: Dictionary = PROFESSIONS[rng.randi_range(0,PROFESSIONS.size()-1)]
    var citizen := Node3D.new()
    citizen.name = "Citizen_" + str(rng.randi())
    citizen.position = pos
    var augmented := rng.randf() < 0.38
    var augmentation: String = AUGMENT_STYLES[rng.randi_range(0,AUGMENT_STYLES.size()-1)] if augmented else "natural"
    var color := Color.from_hsv(rng.randf(),rng.randf_range(0.35,0.8),rng.randf_range(0.55,0.95))
    citizen.set_meta("profession",profile.role)
    citizen.set_meta("personality",profile.traits[rng.randi_range(0,profile.traits.size()-1)])
    citizen.set_meta("augmentation",augmentation)
    citizen.set_meta("dialogue",profile.lines[rng.randi_range(0,profile.lines.size()-1)])
    citizen.set_meta("relationship",0)
    var body := MeshInstance3D.new()
    var capsule := CapsuleMesh.new()
    capsule.radius = rng.randf_range(0.26,0.38)
    capsule.height = rng.randf_range(1.45,1.8)
    body.mesh = capsule
    body.position.y = 0.85
    body.material_override = _mat(color)
    citizen.add_child(body)
    var head := MeshInstance3D.new()
    var head_mesh := SphereMesh.new()
    head_mesh.radius = 0.23
    head.mesh = head_mesh
    head.position.y = 1.82
    head.material_override = _mat(Color(0.62,0.43,0.31) if rng.randf() < 0.5 else Color(0.88,0.68,0.53))
    citizen.add_child(head)
    if augmented and augmentation != "natural":
        var implant := MeshInstance3D.new()
        var implant_mesh := BoxMesh.new()
        implant_mesh.size = Vector3(0.14,0.48,0.16)
        implant.mesh = implant_mesh
        implant.position = Vector3(0.34,0.95,0)
        implant.material_override = _mat(Color(0.12,0.85,1.0),true)
        citizen.add_child(implant)
    var area := Area3D.new()
    var collision := CollisionShape3D.new()
    var sphere := SphereShape3D.new()
    sphere.radius = 2.5
    collision.shape = sphere
    area.add_child(collision)
    area.body_entered.connect(_on_citizen_entered.bind(citizen))
    area.body_exited.connect(_on_citizen_exited.bind(citizen))
    citizen.add_child(area)
    add_child(citizen)
    active_npcs.append(citizen)

func _on_citizen_entered(body: Node3D, citizen: Node3D) -> void:
    if body.is_in_group("player"):
        nearby_contact = {"node":citizen}
        population_message.emit(str(citizen.get_meta("profession")) + " • " + str(citizen.get_meta("personality")) + " • " + str(citizen.get_meta("augmentation")) + " • PRESS Q TO TALK")

func _on_citizen_exited(body: Node3D, citizen: Node3D) -> void:
    if body.is_in_group("player") and nearby_contact.get("node") == citizen:
        nearby_contact = {}

func interact() -> bool:
    if nearby_market:
        _show_market()
        return true
    var citizen: Node3D = nearby_contact.get("node")
    if is_instance_valid(citizen):
        citizen.set_meta("relationship",int(citizen.get_meta("relationship",0))+1)
        population_message.emit(str(citizen.get_meta("profession")).to_upper() + ": " + str(citizen.get_meta("dialogue")) + "  •  RELATIONSHIP " + str(citizen.get_meta("relationship")))
        return true
    return false

func _build_market_terminal() -> void:
    var terminal := Node3D.new()
    terminal.name = "ObsidianExchange"
    terminal.position = Vector3(82,0,49)
    var kiosk := MeshInstance3D.new()
    var box := BoxMesh.new()
    box.size = Vector3(2.2,2.8,1.0)
    kiosk.mesh = box
    kiosk.position.y = 1.4
    kiosk.material_override = _mat(Color(0.025,0.035,0.08))
    terminal.add_child(kiosk)
    var screen := MeshInstance3D.new()
    var screen_mesh := BoxMesh.new()
    screen_mesh.size = Vector3(1.8,1.4,0.08)
    screen.mesh = screen_mesh
    screen.position = Vector3(0,1.8,-0.55)
    screen.material_override = _mat(Color(0.2,0.02,0.34),true)
    terminal.add_child(screen)
    var sign := Label3D.new()
    sign.text = "OBSIDIAN EXCHANGE\nINVITE-ONLY SHADOW MARKET"
    sign.position.y = 3.3
    sign.font_size = 18
    sign.modulate = Color(0.8,0.3,1.0)
    terminal.add_child(sign)
    var area := Area3D.new()
    var collision := CollisionShape3D.new()
    var sphere := SphereShape3D.new()
    sphere.radius = 4.5
    collision.shape = sphere
    area.add_child(collision)
    area.body_entered.connect(func(body: Node3D):
        if body.is_in_group("player"):
            nearby_market = true
            population_message.emit("OBSIDIAN EXCHANGE • ENCRYPTED FICTIONAL BLACK MARKET • PRESS Q TO BROWSE"))
    area.body_exited.connect(func(body: Node3D):
        if body.is_in_group("player"):
            nearby_market = false)
    terminal.add_child(area)
    add_child(terminal)

func _show_market() -> void:
    var labels: Array[String] = []
    for listing in BLACK_MARKET_LISTINGS:
        labels.append(str(listing.name) + " • " + str(listing.price) + " CR")
    population_message.emit("OBSIDIAN EXCHANGE • " + str(credits) + " CR • " + PackedStringArray(labels).join(" | "))

func buy_market_listing(listing_name: String) -> bool:
    for listing in BLACK_MARKET_LISTINGS:
        if listing.name == listing_name:
            if bought_listings.has(listing_name):
                population_message.emit("Already acquired: " + listing_name)
                return false
            if credits < int(listing.price):
                population_message.emit("Insufficient credits.")
                return false
            credits -= int(listing.price)
            bought_listings.append(listing_name)
            population_message.emit("ACQUIRED: " + listing_name + " • " + str(credits) + " CR LEFT")
            return true
    return false

func _mat(color: Color, glow: bool = false) -> StandardMaterial3D:
    var material := StandardMaterial3D.new()
    material.albedo_color = color
    if glow:
        material.emission_enabled = true
        material.emission = color
        material.emission_energy_multiplier = 1.7
    return material
