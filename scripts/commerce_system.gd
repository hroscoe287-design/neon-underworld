extends Node3D
## Clothing boutiques and experimental mobility/armor technology stores.
signal shop_message(message: String)
signal item_purchased(item_name: String)
signal shop_opened(shop_name: String, items: Array, balance: int)

const SHOPS := [
    {"name":"THREADS OF TOMORROW","kind":"clothing","pos":Vector3(-28,0,-42),"color":Color(1.0,0.18,0.62),"subtitle":"Cyber couture • streetwear • armor skins"},
    {"name":"NOVA FORGE TECHNOLOGIES","kind":"tech","pos":Vector3(34,0,-42),"color":Color(0.1,0.85,1.0),"subtitle":"Personal mobility • exo-suits • gadgets"}
]
const ITEMS := {
    "clothing":[
        {"name":"Neon Runner Outfit","price":120},
        {"name":"Chrome Samurai Jacket","price":180},
        {"name":"Wasteland Duster","price":150},
        {"name":"Shadowweave Suit","price":240},
        {"name":"Jungle Scout Gear","price":135},
        {"name":"Vampire Court Formalwear","price":210}
    ],
    "tech":[
        {"name":"Hoverboard","price":350},
        {"name":"Vector Jetpack","price":900},
        {"name":"Gundam-Style Titan Exosuit","price":2400},
        {"name":"Aero-Step Flying Boots","price":700},
        {"name":"Pulse Carbine","price":550},
        {"name":"Photon Sidearm","price":300}
    ]
}
var nearby_shop: Dictionary = {}
var credits := 2500
var owned_items: Array[String] = []
var equipped_outfit := "Street Basics"
var equipped_tech := "Standard Gear"

func _ready() -> void:
    for shop in SHOPS:
        _build_shop(shop)

func _mat(color: Color, glow: bool = false) -> StandardMaterial3D:
    var m := StandardMaterial3D.new()
    m.albedo_color = color
    if glow:
        m.emission_enabled = true
        m.emission = color
        m.emission_energy_multiplier = 2.0
    return m

func _build_shop(data: Dictionary) -> void:
    var node := Node3D.new()
    node.name = String(data.name).replace(" ","_")
    node.position = data.pos
    var building := MeshInstance3D.new()
    var box := BoxMesh.new()
    box.size = Vector3(11,4.5,8)
    building.mesh = box
    building.position.y = 2.25
    building.material_override = _mat(Color(0.055,0.07,0.12))
    node.add_child(building)
    var roof := MeshInstance3D.new()
    var roof_mesh := BoxMesh.new()
    roof_mesh.size = Vector3(11.2,0.16,8.2)
    roof.mesh = roof_mesh
    roof.position.y = 4.55
    roof.material_override = _mat(data.color,true)
    node.add_child(roof)
    var sign := Label3D.new()
    sign.text = data.name + "\n" + data.subtitle
    sign.position = Vector3(0,5.7,0)
    sign.font_size = 20
    sign.modulate = data.color
    sign.outline_size = 8
    node.add_child(sign)
    var area := Area3D.new()
    var collision := CollisionShape3D.new()
    var sphere := SphereShape3D.new()
    sphere.radius = 6.0
    collision.shape = sphere
    area.add_child(collision)
    area.body_entered.connect(_on_shop_entered.bind(data))
    area.body_exited.connect(_on_shop_exited.bind(data))
    node.add_child(area)
    add_child(node)

func _on_shop_entered(body: Node3D, data: Dictionary) -> void:
    if body.is_in_group("player"):
        nearby_shop = data
        shop_message.emit(data.name + " • " + data.subtitle + " • PRESS Q TO BROWSE")

func _on_shop_exited(body: Node3D, data: Dictionary) -> void:
    if body.is_in_group("player") and nearby_shop.get("name","") == data.name:
        nearby_shop = {}
        shop_message.emit("You left the store.")

func interact() -> bool:
    if nearby_shop.is_empty():
        return false
    var catalog: Array = ITEMS[nearby_shop.kind]
    var names: Array[String] = []
    for item in catalog:
        names.append(item.name + " (" + str(item.price) + " CR)")
    shop_message.emit(nearby_shop.name + " • CREDITS " + str(credits) + " • " + PackedStringArray(names).join(" | "))
    shop_opened.emit(nearby_shop.name, catalog, credits)
    return true

func purchase_item(item_name: String) -> bool:
    if nearby_shop.is_empty():
        shop_message.emit("Stand inside a store to shop.")
        return false
    for item in ITEMS[nearby_shop.kind]:
        if item.name == item_name:
            if owned_items.has(item_name):
                shop_message.emit(item_name + " is already owned.")
                return false
            if credits < int(item.price):
                shop_message.emit("Not enough credits for " + item_name + ".")
                return false
            credits -= int(item.price)
            owned_items.append(item_name)
            if nearby_shop.kind == "clothing":
                equipped_outfit = item_name
            else:
                equipped_tech = item_name
            item_purchased.emit(item_name)
            shop_message.emit("PURCHASED " + item_name + " • REMAINING CREDITS " + str(credits))
            return true
    shop_message.emit("That item isn't sold here.")
    return false
