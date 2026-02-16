## DialogueData.gd
## Resource class for dialogue data loaded from JSON

extends Resource
class_name DialogueData

## Single dialogue line
class DialogueLine:
	var speaker: String = ""
	var text: String = ""
	var portrait: String = ""
	var animation: String = ""
	var camera_target: String = ""
	var wait_time: float = 0.0
	var choices: Array[DialogueChoice] = []
	
	func _init(data: Dictionary = {}) -> void:
		speaker = data.get("speaker", "")
		text = data.get("text", "")
		portrait = data.get("portrait", "")
		animation = data.get("animation", "")
		camera_target = data.get("camera_target", "")
		wait_time = data.get("wait_time", 0.0)
		
		if data.has("choices"):
			for choice_data in data.choices:
				choices.append(DialogueChoice.new(choice_data))

## Player choice option
class DialogueChoice:
	var text: String = ""
	var next_node: String = ""
	var condition: String = ""
	
	func _init(data: Dictionary = {}) -> void:
		text = data.get("text", "")
		next_node = data.get("next_node", "")
		condition = data.get("condition", "")

## Dialogue node containing multiple lines
class DialogueNode:
	var id: String = ""
	var lines: Array[DialogueLine] = []
	var next_node: String = ""
	var on_start_event: String = ""
	var on_end_event: String = ""
	
	func _init(data: Dictionary = {}) -> void:
		id = data.get("id", "")
		next_node = data.get("next_node", "")
		on_start_event = data.get("on_start_event", "")
		on_end_event = data.get("on_end_event", "")
		
		if data.has("lines"):
			for line_data in data.lines:
				lines.append(DialogueLine.new(line_data))

var dialogue_name: String = ""
var nodes: Dictionary = {} # id -> DialogueNode

func load_from_json(json_path: String) -> bool:
	if not FileAccess.file_exists(json_path):
		push_error("Dialogue file not found: " + json_path)
		return false
	
	var file: FileAccess = FileAccess.open(json_path, FileAccess.READ)
	if file == null:
		push_error("Failed to open dialogue file: " + json_path)
		return false
	
	var json_string: String = file.get_as_text()
	file.close()
	
	var json: JSON = JSON.new()
	var error: Error = json.parse(json_string)
	
	if error != OK:
		push_error("Failed to parse dialogue JSON: " + json.get_error_message())
		return false
	
	var data: Dictionary = json.data
	dialogue_name = data.get("name", "")
	
	if data.has("nodes"):
		for node_data in data.nodes:
			var node: DialogueNode = DialogueNode.new(node_data)
			nodes[node.id] = node
	
	return true

func get_node(node_id: String) -> DialogueNode:
	return nodes.get(node_id, null)

func get_start_node() -> DialogueNode:
	return nodes.get("start", null)
