class_name DialogueNode
extends Resource

enum DialogueType {
	NORMAL
}

@export_category("Identity")
@export var id: String = ""
@export var dialogue_type: DialogueType = DialogueType.NORMAL
@export var speaker_name: String = ""

@export_category("Dialogue")
@export_multiline var text: String = ""
@export var portrait: Texture2D

@export_category("Navigation")
@export var next_node_id: String = ""

@export_category("Behavior")
@export var one_shot: bool = false

@export_category("Choices")
@export var choices: Array[DialogueChoice] = []
