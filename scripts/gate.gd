class_name Gate

extends Node2D

@onready var collision_shape_2d: CollisionShape2D = $Area2D/CollisionShape2D
@export var gate_id: String

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Global.spawner_depleted.connect(_spawner_depleted)

func _spawner_depleted(id) -> void:
	if id != gate_id:
		return
	print(id)
	collision_shape_2d.disabled = true

func _entered_screen() -> void:
	pass # Replace with function body.


func _exited_screen() -> void:
	pass # Replace with function body.
