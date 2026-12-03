#extends Node
#
#signal label_finished(label: RichTextLabel)
#
#var _effects: Dictionary = {}
#var _finished_labels: Dictionary = {}
#var _was_visible: Dictionary = {}
#var _bbcode_regex := RegEx.new()
#
#func _ready() -> void:
	#_bbcode_regex.compile("\\[.*?\\]")
	#get_tree().node_added.connect(_on_node_added)
	#_scan_node(get_tree().root)
#
#func _on_node_added(node: Node) -> void:
	#_scan_node.call_deferred(node)
#
#func _scan_node(node: Node) -> void:
	#if not is_instance_valid(node):
		#return
	#
	#if node is RichTextLabel and node.is_in_group("label"):
		#_register_label(node)
	#
	#for child in node.get_children():
		#_scan_node(child)
#
#func _register_label(label: RichTextLabel) -> void:
	#if _effects.has(label):
		#return
	#
	#label.custom_effects.clear()
	#
	#var effect := TypeEffect.new()
	#label.install_effect(effect)
	#_effects[label] = effect
	#_finished_labels[label] = false
	#_was_visible[label] = label.is_visible_in_tree()
	#
	#effect.finished.connect(func(): 
		#if label.is_visible_in_tree() and not _finished_labels.get(label, false):
			#_finished_labels[label] = true
			#label_finished.emit(label)
	#)
	#label.tree_exiting.connect(func(): 
		#_effects.erase(label)
		#_finished_labels.erase(label)
		#_was_visible.erase(label)
	#)
	#label.visibility_changed.connect(func(): _on_label_visibility_changed(label))
	#
	#_prepare_label_text(label)
	##label.set_meta("saved_type_text", label.text)
	##if label.is_visible_in_tree():
		##_prepare_label_text(label)
	##else:
		##label.text = ""
#
#func _on_label_visibility_changed(label: RichTextLabel) -> void:
	#var now_visible: bool = label.is_visible_in_tree()
	#var prev_visible: bool = _was_visible.get(label, false)
	#_was_visible[label] = now_visible
	#
	#if now_visible and not prev_visible:
		#_finished_labels[label] = false
		#var effect: TypeEffect = _effects.get(label)
		#if effect:
			#effect.reset()
		#_prepare_label_text(label)
#
#func _prepare_label_text(label: RichTextLabel) -> void:
	#var current_text: String = label.text
	#if "[type" in label.text and not "length=" in label.text:
		#var visible_count: int = _get_visible_length(label.text)
		#current_text = current_text.replace("[type", "[type length=%d " % visible_count)
	#
	#label.text = ""
	#label.parse_bbcode(current_text) 
#
#func _get_visible_length(bbcode_text: String) -> int:
	#return _bbcode_regex.sub(bbcode_text, "", true).length()
#
#func play(label: RichTextLabel, raw_text: String, speed: float = 35.0, delay: float = 0.0) -> void:
	#if not _effects.has(label):
		#_register_label(label)
		#
	#_finished_labels[label] = false
	#var effect: TypeEffect = _effects[label]
	#effect.reset()
	#
	#var visible_count: int = _get_visible_length(raw_text)
#
	#var formatted_text := "[type speed=%s delay=%s length=%d]%s[/type]" % [
		#speed,
		#delay,
		#visible_count,
		#raw_text
	#]
	#
	#label.text = ""
	#label.parse_bbcode(formatted_text)


extends Node

signal label_finished(label: RichTextLabel)

var _effects: Dictionary = {}
var _finished_labels: Dictionary = {}
var _bbcode_regex := RegEx.new()

func _ready() -> void:
	_bbcode_regex.compile("\\[.*?\\]")
	get_tree().node_added.connect(_on_node_added)
	_scan_node(get_tree().root)

func _on_node_added(node: Node) -> void:
	_scan_node.call_deferred(node)

func _scan_node(node: Node) -> void:
	if not is_instance_valid(node):
		return

	if node is RichTextLabel and node.is_in_group("label"):
		_register_label(node)

	for child in node.get_children():
		_scan_node(child)

func _register_label(label: RichTextLabel) -> void:
	if _effects.has(label):
		return

	label.custom_effects.clear()

	var effect := TypeEffect.new()
	label.install_effect(effect)
	_effects[label] = effect
	_finished_labels[label] = false

	effect.finished.connect(func():
		# Guarantee this only fires ONCE until the label is reset/played again
		if not _finished_labels.get(label, false) and label.is_visible_in_tree():
			_finished_labels[label] = true
			label_finished.emit(label)
	)
	label.tree_exiting.connect(func():
		_effects.erase(label)
		_finished_labels.erase(label)
	)
	label.visibility_changed.connect(func(): _on_label_visibility_changed(label))

	_prepare_label_text(label)

func _on_label_visibility_changed(label: RichTextLabel) -> void:
	if label.is_visible_in_tree():
		_finished_labels[label] = false
		var effect: TypeEffect = _effects.get(label)
		if effect:
			effect.reset()
		_prepare_label_text(label)
	else:
		_finished_labels[label] = true

func _prepare_label_text(label: RichTextLabel) -> void:
	if "[type" in label.text and not "length=" in label.text:
		var visible_count: int = _get_visible_length(label.text)
		label.text = label.text.replace("[type", "[type length=%d " % visible_count)
	else:
		label.text = label.text

func _get_visible_length(bbcode_text: String) -> int:
	return _bbcode_regex.sub(bbcode_text, "", true).length()

func play(label: RichTextLabel, raw_text: String, speed: float = 35.0, delay: float = 0.0) -> void:
	if not _effects.has(label):
		_register_label(label)

	_finished_labels[label] = not label.is_visible_in_tree()
	var effect: TypeEffect = _effects[label]
	effect.reset()

	var visible_count: int = _get_visible_length(raw_text)
	label.text = "[type speed=%s delay=%s length=%d]%s[/type]" % [
		speed,
		delay,
		visible_count,
		raw_text
	]
