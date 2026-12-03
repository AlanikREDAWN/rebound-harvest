class_name DialogueData
extends Resource

@export_category("NPC")
@export var npc_id: String = ""
@export var display_name: String = ""

@export_category("Entry Points")
@export var entry_node_ids: Array[String] = []

@export_category("Dialogue")
@export var nodes: Array[DialogueNode] = []
