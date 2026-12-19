extends Area3D

@export var display_name := "TRAINING HALL"
@export var style_name := "Boxing"

func _ready() -> void:
    body_entered.connect(_on_body_entered)
    body_exited.connect(_on_body_exited)

func _on_body_entered(body: Node3D) -> void:
    if body.is_in_group("player"):
        body.set_nearby_training_style(style_name)
        body.combat_message.emit("TRAINING AVAILABLE: " + display_name + "  •  PRESS E OR TRAIN")

func _on_body_exited(body: Node3D) -> void:
    if body.is_in_group("player"):
        body.set_nearby_training_style("")
