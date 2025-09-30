extends Control

@onready var name_label: Label = $VBoxContainer/name_label
@onready var number_label: Label = $VBoxContainer/number_label
@onready var offering_label: Label = $VBoxContainer/offering_label

func _ready():
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	# Fetch data from Global
	var name = Global.get_data("sacrifice_info", "Unknown")
	var number = Global.get_data("sacrifice_number", "0")
	var offering_index = Global.get_data("offering_type", -1)
	
	# Convert offering index to readable string using dictionary
	var offering_map = {0: "Blood", 1: "Gold", 2: "Soul"}
	var offering_text = offering_map.get(offering_index, "Unknown")
	
	# Display info in labels
	name_label.text = "Sacrifice Name: %s" % name
	number_label.text = "Secret Number: %s" % number
	offering_label.text = "Offering Type: %s" % offering_text

func _on_button_pressed() -> void:
	get_tree().change_scene_to_file("res://Start_Screen.tscn")
