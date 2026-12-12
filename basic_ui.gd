extends CanvasLayer

var player_hand :Array = []

# buat akses label player, computer, table
@onready var computer_label: Label = $HBoxContainer/VBoxContainer/Computer
@onready var table_label: Label = $HBoxContainer/VBoxContainer/Table
@onready var hand_container: Container = $HBoxContainer/VBoxContainer/HandContainer

@export  var card : Resource
@export var card_scene : PackedScene

var selected_indices : Array = []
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
	
	if index in selected_indices:
		card_button.position.y = 0
		selected_indices.erase(index)
		return
	elif selected_indices.is_empty() or player_hand[index].card_value == player_hand[selected_indices[0]].card_value:
		selected_indices.append(index)
		card_button.position.y = -30
	else:
		for i in range(0, selected_indices.size()):
			hand_container.get_child(selected_indices[i]).get_node("TextureButton").position.y = 0
		selected_indices.clear()
		selected_indices.append(index)
		card_button.position.y = -30


func grab_player_hand(hand):
	player_hand = hand
	display_hand()
	
func cards_to_text(cards : Array):
	var names : Array= []
	for c in cards:
		names.append(str(c.card_rank) + " of " + card.Suit.keys()[c.suit_type])
	return ", ".join(names)

func grab_label_comp(comp_picks : Array):
	computer_label.text = "Computer picks : " + cards_to_text(comp_picks)
	#var label_c = "Computer picks : "
	#for i in range (0, comp_picks.size(),1):
		#var comp_card = comp_hand[comp_picks[i]]
		#var suit_name = card.Suit.keys()[comp_card.suit_type]
		#label_c += str(comp_card.card_rank) + " of " + suit_name 
		#if i < comp_picks.size()-1:
			#label_c += ", "
	#computer_label.text = label_c

func grab_label_table(cards_played:Array):
	table_label.text = "Card On Table : " + cards_to_text(cards_played)
	
func _on_play_pressed() -> void:
	if not game_manager.is_player_turn:
		print("Not your turn, wait")
		return

	if selected_indices.is_empty():
		print("Pick A Card First!")
		return
		
	selected_indices.sort_custom(func(a, b): return a > b)
	
	player_play.emit(selected_indices.duplicate())
	selected_indices.clear()
		

func _on_pass_pressed() -> void:
	if not game_manager.is_player_turn:
		print("Not your turn, wait")
		return
	
	if game_manager.card_on_table.is_empty():
		print("UI : table is empty")
		return

	table_label.text = "Table Cleared (Player Pass)"
	player_pass.emit()
	

func  _on_comp_pass():
	table_label.text = "Table Cleared (Computer Pass)"
	computer_label.text = "Computer Pass"

func _ready() -> void:
	$"../GameManager".comp_play.connect(grab_label_comp)
	$"../GameManager".cards_table.connect(grab_label_table)
	$"../GameManager".comp_pass.connect(_on_comp_pass)
	
func _process(delta: float) -> void:
	pass
