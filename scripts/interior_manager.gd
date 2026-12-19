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
var shop_selection_index: Dictionary = {"clothing": 0, "tech": 0}
var pending_shop_purchase: Dictionary = {}
const STORE_CATALOGS := {
    "clothing": ["Neon Runner Outfit"],
    "tech": ["Hoverboard Core", "Jetpack Rig", "Flying Boots", "Powered Exosuit", "Gundam-Class Frame", "Pulse Saber", "Street Bike", "Drone Companion", "Cyberdeck", "Safehouse Key"]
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
        "dojo": Vector3(556.0, 0.0, 420.0)
    }

func is_inside() -> bool:
    return not active_location.is_empty()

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
    _box(room, "Floor", Vector3(0.0, -0.25, 0.0), Vector3(22.0, 0.5, 18.0), Color(0.025, 0.035, 0.065), true)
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
    var lamp := OmniLight3D.new()
    lamp.position = Vector3(0.0, 3.4, 0.0)
    lamp.light_color = accent
    lamp.light_energy = 1.6
    lamp.omni_range = 20.0
    room.add_child(lamp)
    built_rooms[location] = room

func enter_location(location: String) -> void:
    if not room_positions.has(location) or not is_instance_valid(player):
        return
    _build_room(location)
    return_position = player.global_position
    active_location = location
    player.global_position = room_positions[location] + Vector3(0.0, 1.0, 1.0)
    player.velocity = Vector3.ZERO
    if is_instance_valid(services):
        services.emit_signal("state_changed", "ENTERED " + location.to_upper().replace("_", " ") + " • APPROACH THE COUNTER TO INTERACT.")
    else:
        print("Entered ", location)

func _interact_with_store_counter(location: String) -> void:
    if not is_instance_valid(services):
        return
    var catalog: Array = STORE_CATALOGS.get(location, [])
    if catalog.is_empty():
        return
    var index := int(shop_selection_index.get(location, 0)) % catalog.size()
    var item_name := str(catalog[index])
    var shop_items: Dictionary = services.get("SHOP_ITEMS")
    if not shop_items.has(item_name):
        services.emit_signal("state_changed", "STORE STOCK ERROR • " + item_name)
        return
    var item: Dictionary = shop_items[item_name]
    var price := int(item.get("price", 0))
    if not bool(pending_shop_purchase.get(location, false)):
        pending_shop_purchase[location] = true
        services.emit_signal("state_changed", "STORE SELECTION • " + item_name.to_upper() + " • " + str(price) + " CREDITS • INTERACT AGAIN TO BUY.")
        return
    pending_shop_purchase[location] = false
    var purchased := bool(services.call("purchase", item_name))
    if purchased:
        shop_selection_index[location] = (index + 1) % catalog.size()
    else:
        services.emit_signal("state_changed", "PURCHASE NOT COMPLETED • " + item_name.to_upper() + " • TRY AGAIN OR CHECK YOUR CREDITS.")

func interact_inside() -> void:
    if active_location.is_empty() or not is_instance_valid(player):
        return
    var center: Vector3 = room_positions[active_location]
    if player.global_position.distance_to(center + Vector3(0.0, 0.0, 7.0)) < 4.0:
        player.global_position = return_position
        player.velocity = Vector3.ZERO
        var previous := active_location
        active_location = ""
        if is_instance_valid(services):
            services.emit_signal("state_changed", "EXITED " + previous.to_upper().replace("_", " ") + ".")
        return
    if player.global_position.distance_to(center + Vector3(0.0, 0.0, -4.5)) > 6.0:
        if is_instance_valid(services):
            services.emit_signal("state_changed", "MOVE TO THE COUNTER OR THE EXIT PAD.")
        return
    match active_location:
        "clothing", "tech":
            _interact_with_store_counter(active_location)
        "clinic":
            services.call("heal", 65.0)
        "black_market":
            var inventory: Dictionary = services.get("inventory")
            var property_items: Array = inventory.get("property", [])
            if not property_items.has("Black Market Access"):
                services.call("purchase", "Black Market Access")
            else:
                var companion_items: Array = inventory.get("companion", [])
                if not companion_items.has("Robotic K9 Companion"):
                    services.call("purchase", "Robotic K9 Companion")
                else:
                    services.call("purchase", "Cyberdeck")
        "dojo":
            services.call("train_style", DOJO_STYLES[dojo_style_index])
            dojo_style_index = (dojo_style_index + 1) % DOJO_STYLES.size()
