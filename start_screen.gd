extends Control

@onready var name_input: LineEdit = $VBoxContainer/name_input
@onready var number_input: LineEdit = $VBoxContainer/number_input
@onready var offering_selector: OptionButton = $VBoxContainer/offering_selector
@onready var start_button: Button = $VBoxContainer/Button
@onready var label_error: Label = $Label

func _ready():
	# Fill the offering dropdown
	offering_selector.add_item("Money")
	offering_selector.add_item("Blood")
	offering_selector.add_item("Soul")
	
	# Connect button signal
	start_button.pressed.connect(self._on_start_pressed)

func _on_start_pressed():
	var credinfo = name_input.text.trim_prefix(" ").trim_suffix(" ")
	var phonenum = number_input.text.trim_prefix(" ").trim_suffix(" ")
	var offering_index = offering_selector.get_selected_id()
	
	# Validate inputs
	if credinfo == "":
		show_error("You must provide your credit info!")
		return
	if phonenum == "":
		show_error("You must provide your phone number!")
		return
	
	# Store data in global dictionary
	Global.set_data("sacrifice_info", credinfo)
	Global.set_data("sacrifice_number", phonenum)
	Global.set_data("offering_type", offering_index)
	
	# Change to main game scene
	label_error.text = ""
	get_tree().change_scene_to_file("res://scenes/airport_fight.tscn")

func show_error(msg: String):
	label_error.text = msg
