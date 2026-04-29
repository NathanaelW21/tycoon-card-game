extends CanvasLayer

var player_hand :Array = []
var comp_hand : Array = []

# buat akses label player, computer, table
@onready var computer_label: Label = $HBoxContainer/VBoxContainer/Computer
@onready var table_label: Label = $HBoxContainer/VBoxContainer/Table
@onready var hand_container: Container = $HBoxContainer/VBoxContainer/HandContainer

@export  var card : Resource
@export var card_scene : PackedScene

var selected_index = -1 
var index_hand_c = 0

signal player_play 
signal player_pass

@onready var game_manager: Node2D = ($"../GameManager")

func display_hand():
	for i in hand_container.get_children():
		i.queue_free()
		
	for i in range(player_hand.size()):
		# nyiapin kontainer buat kartu
		var new_card = card_scene.instantiate()
		var card_button = new_card.get_node("TextureButton")
		# masukin kartu ke kontainer + ngririm no urut
		card_button.get_card_texture(player_hand[i], i)
		# nge connect signal kalo kartu dipilih ke function
		card_button.card_selected.connect(_on_card_ui_pressed.bind(i, new_card))
		# nambahin kontainer kartu ke kontainer tangan
		hand_container.add_child(new_card)

func _on_card_ui_pressed(index: int, card_node: Control):
	var card_button = card_node.get_node("TextureButton")
	
	if selected_index == index:
		card_button.position.y = 0
		selected_index = -1
		return
	
	for child in hand_container.get_children():
		child.get_node("TextureButton").position.y = 0
	
	card_button.position.y = -30
	selected_index = index
	print("Card Ready")

func grab_player_hand(hand):
	player_hand = hand
	display_hand()
	
func grab_comp_hand(hand):
	comp_hand = hand

func grab_label_comp(index_hand_c):
	var comp_card = comp_hand[index_hand_c]
	var suit_name = card.Suit.keys()[comp_card.suit_type]
	computer_label.text = "Computer Picks : " + str(comp_card.card_rank) + " of " + str(suit_name)

func grab_label_table(card_table):
	var suit_name = card.Suit.keys()[card_table.suit_type]
	table_label.text = "Card On Table : " + str(card_table.card_rank) + " of " + str(suit_name)

	
func _on_play_pressed() -> void:
	if not game_manager.is_player_turn:
		print("Not your turn, wait")
		return
		
	if selected_index == -1:
		print("Pick A Card First!")
	
	player_play.emit(selected_index)
	hand_container.get_child(selected_index).queue_free()
	selected_index = -1
	display_hand()
		

func _on_pass_pressed() -> void:
	if not game_manager.is_player_turn:
		print("Not your turn, wait")
		return
	table_label.text = "Table Cleared (Player Pass)"
	player_pass.emit()

func  _on_comp_pass():
	table_label.text = "Table Cleared (Computer Pass)"
	computer_label.text = "Computer Pass"

func _ready() -> void:
	$"../GameManager".comp_play.connect(grab_label_comp)
	$"../GameManager".card_table.connect(grab_label_table)
	$"../GameManager".comp_pass.connect(_on_comp_pass)
	
func _process(delta: float) -> void:
	pass
