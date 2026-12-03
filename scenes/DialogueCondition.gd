class_name DialogueCondition
extends Resource

enum ConditionType {
	FLAG,
	QUEST,
	ITEM,
	LEVEL
}

enum Comparison {
	EQUAL,
	NOT_EQUAL,
	GREATER,
	GREATER_EQUAL,
	LESS,
	LESS_EQUAL
}

@export_category("Condition")
@export var type: ConditionType = ConditionType.FLAG
@export var key: String = ""
@export var comparison: Comparison = Comparison.EQUAL
@export var value: Variant = true
