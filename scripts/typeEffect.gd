@tool
class_name TypeEffect
extends RichTextEffect
# Syntax: [type delay=0.0 speed=20.0]

signal finished

var bbcode = "type"
var elapsed: float = 0.0
var _is_finished: bool = false
#var counter: int = 0

func reset() -> void:
	elapsed = 0.0
	_is_finished = false

func _process_custom_fx(char_fx: CharFXTransform) -> bool:
	var speed: float = char_fx.env.get("speed", 35.0)
	var delay: float = char_fx.env.get("delay", 0.0)
	var length: int = char_fx.env.get("length", -1)
	
	#if Engine.is_editor_hint():
		#char_fx.visible = true
		#return true

	char_fx.visible = false

	#if elapsed * speed - delay >= char_fx.relative_index:
	if char_fx.elapsed_time * speed - delay >= char_fx.relative_index:
		char_fx.visible = true
		
		if not _is_finished and length > 0 and char_fx.relative_index >= length - 1:
			_is_finished = true
			finished.emit()

	return true
