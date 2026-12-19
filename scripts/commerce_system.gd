extends Node3D
## Clothing boutiques and experimental mobility/armor technology stores.

signal shop_message(message: String)
signal item_purchased(item_name: String)
signal shop_opened(shop_name: String, items: Array, balance: int)

const SHOPS = [
	{"name": "THREADS OF TOMORROW", "kind": "clothing", "pos": Vector3(-28, 0, -42), "color": Color(1.0, 0.18, 0.62), "subtitle": "Cyber couture • streetwear • armor skins"},
	{"name": "NOVA FORGE TECHNOLOGIES", "kind": "tech", "pos": Vector3(34, 0, -42), "color": Color(0.1, 0.85, 1.0), "subtitle": "Personal mobility • exo-suits • gadgets"}
]

const ITEMS = {
	"clothing": [
		{"name": "Neon Runner Outfit", "price": 120},
		{"name": "Chrome Samurai Jacket", "price": 180},
		{"name": "Wasteland Duster", "price": 150},
		{"name": "Shadowweave Suit", "price": 240},
		{"name": "Jungle Scout Gear", "price": 135},
		{"name": "Vampire Court Formalwear", "price": 210}
	],
	"tech": [
		{"name": "Hoverboard", "price": 350},
		{"name": "Vector Jetpack", "price": 900},
		{"name": "Gundam-Style Titan Exosuit", "price": 2400},
		{"name": "Aero-Step Flying Boots", "price": 700},
		{"name": "Pulse Carbine", "price": 550},
		{"name": "Photon Sidearm", "price": 300}
	]
}

var nearby_shop: Dictionary = {}
var credits: int = 2500
var owned_items: Array[String] = []
var equipped_outfit: String = "Street Basics"
var equipped_tech: String = "Standard Gear"

func _ready() -> void:
	for shop_data in SHOPS:
		_build_shop(shop_data)

func _mat(color: Color, glow: bool = false) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	if glow:
		material.emission_enabled = true
		material.emission = color
		material.emission_energy_multiplier = 2.0
	return material

func _build_shop(shop_data: Dictionary) -> void:
	var shop_node := Node3D.new()
	shop_node.name = String(shop_data["name"]).replace(" ", "_")
	shop_node.position = shop_data["pos"]

	var building := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(11, 4.5, 8)
	building.mesh = box
	building.position.y = 2.25
	building.material_override = _mat(Color(0.055, 0.07, 0.12))
	shop_node.add_child(building)

	var roof := MeshInstance3D.new()
	var roof_mesh := BoxMesh.new()
	roof_mesh.size = Vector3(11.2, 0.16, 8.2)
	roof.mesh = roof_mesh
	roof.position.y = 4.55
	roof.material_override = _mat(shop_data["color"], true)
	shop_node.add_child(roof)

	var shop_sign := Label3D.new()
	shop_sign.text = String(shop_data["name"]) + "\n" + String(shop_data["subtitle"])
	shop_sign.position = Vector3(0, 5.7, 0)
	shop_sign.font_size = 20
	shop_sign.modulate = shop_data["color"]
	shop_sign.outline_size = 8
	shop_node.add_child(shop_sign)

	var area := Area3D.new()
	var collision := CollisionShape3D.new()
	var sphere := SphereShape3D.new()
	sphere.radius = 6.0
	collision.shape = sphere
	area.add_child(collision)
	area.body_entered.connect(_on_shop_entered.bind(shop_data))
	area.body_exited.connect(_on_shop_exited.bind(shop_data))
	shop_node.add_child(area)
	add_child(shop_node)

func _on_shop_entered(body: Node3D, shop_data: Dictionary) -> void:
	if body.is_in_group("player"):
		nearby_shop = shop_data
		shop_message.emit(String(shop_data["name"]) + " • " + String(shop_data["subtitle"]) + " • PRESS Q TO BROWSE")

func _on_shop_exited(body: Node3D, shop_data: Dictionary) -> void:
	if body.is_in_group("player") and String(nearby_shop.get("name", "")) == String(shop_data["name"]):
		nearby_shop = {}
		shop_message.emit("You left the store.")

func interact() -> bool:
	if nearby_shop.is_empty():
		return false
	var shop_kind: String = String(nearby_shop["kind"])
	var catalog: Array = ITEMS[shop_kind]
	var item_names: Array[String] = []
	for item in catalog:
		item_names.append(String(item["name"]) + " (" + str(item["price"]) + " CR)")
	var catalog_text := PackedStringArray(item_names).join(" | ")
	shop_message.emit(String(nearby_shop["name"]) + " • CREDITS " + str(credits) + " • " + catalog_text)
	shop_opened.emit(String(nearby_shop["name"]), catalog, credits)
	return true

func purchase_item(item_name: String) -> bool:
	if nearby_shop.is_empty():
		shop_message.emit("Stand inside a store to shop.")
		return false
	var shop_kind: String = String(nearby_shop["kind"])
	for item in ITEMS[shop_kind]:
		if String(item["name"]) == item_name:
			if owned_items.has(item_name):
				shop_message.emit(item_name + " is already owned.")
				return false
			var price: int = int(item["price"])
			if credits < price:
				shop_message.emit("Not enough credits for " + item_name + ".")
				return false
			credits -= price
			owned_items.append(item_name)
			if shop_kind == "clothing":
				equipped_outfit = item_name
			else:
				equipped_tech = item_name
			item_purchased.emit(item_name)
			shop_message.emit("PURCHASED " + item_name + " • REMAINING CREDITS " + str(credits))
			return true
	shop_message.emit("That item isn't sold here.")
	return false
