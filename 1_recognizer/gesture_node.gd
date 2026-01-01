class_name GestureNode extends Node2D


var points_raw : Array[Vector2]
@export var gesture_name : StringName
@export var gesture_filename : String

var gesture_resource : Gesture

const SAVE_PATH = "res://gesture_templates/"

signal gesture_classified(GestureName : StringName, position : Vector2)


#region line2d parameters
@export var line_width : float = 5
@export var joint_mode : int = 2
@export var cap_mode : int = 2
@export var line_color : Color = Color('#76428a')
#76428a
#endregion

var template_mode : bool = false
var can_draw : bool = true
var stroke : Line2D
	

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("toggle_template_mode"):
		template_mode = !template_mode
		print("template mode toggled ", template_mode)

	if can_draw:
		if event.is_action_pressed("draw"):
			stroke = Line2D.new()
			
			#adjusting how line looks
			stroke.begin_cap_mode = cap_mode
			stroke.end_cap_mode = cap_mode
			stroke.antialiased = true
			stroke.width = line_width
			stroke.default_color = line_color
			
			add_child(stroke)
		if event.is_action_released("draw"):
			for child in get_children():
				line_to_vec2_array(child)
				if template_mode:
					save_gesture_to_resource()
				else:
					recognize_gesture()
				child.queue_free()
			reset_gesture()
				
func line_to_vec2_array(line : Line2D):
	for point in line.points:
		var vec2 : Vector2 = Vector2(point.x, point.y)
		points_raw.append(vec2)

# handles line drawing
func _process(_delta: float) -> void:
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		if can_draw and stroke != null:
			stroke.add_point(get_global_mouse_position())

func recognize_gesture():
	var start_time = Time.get_unix_time_from_system() #captures the initial unix time

	#register_gesture()
	gesture_classified.emit(Recognizer.recognize(points_raw), Recognizer.centroid(points_raw))
	#reset_gesture()
	
	var end_time = Time.get_unix_time_from_system() #captures the end time in unix time
	var elapsed_time = (end_time - start_time) / 60
	print('match time: ', elapsed_time) 

func reset_gesture():
	for child in get_children():
		child.queue_free()
	points_raw.clear()
	gesture_name = ""
	gesture_filename = ""
	gesture_resource = null

func save_gesture_to_resource():
	gesture_resource = Gesture.new()
	gesture_resource.points = Recognizer.normalize(points_raw)
	
	if gesture_name != "" and template_mode:
		gesture_resource.name = gesture_name
		save_gesture_to_disk()

func save_gesture_to_disk():
	print("Saving to: ", SAVE_PATH + gesture_filename + ".tres of name ", gesture_resource.name, ' and size ', gesture_resource.points.size())
	ResourceSaver.save(gesture_resource, SAVE_PATH + gesture_filename + ".tres")
	#ResourceLoader.load(SAVE_PATH + gesture_filename + ".tres")
