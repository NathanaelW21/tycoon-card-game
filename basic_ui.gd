extends CanvasLayer

var player_hand :Array = []
var comp_hand : Array = []

# buat akses label player, computer, table
@onready var player_label: Label = $HBoxContainer/VBoxContainer/Player
@onready var computer_label: Label = $HBoxContainer/VBoxContainer/Computer
@onready var table_label: Label = $HBoxContainer/VBoxContainer/Table

@export  var card : Resource

var index_hand_p = 0
var index_hand_c = 0

signal player_play 
signal player_pass

@onready var game_manager: Node2D = ($"../GameManager")

func grab_player_hand(hand):
	player_hand = hand
	grab_label_player(index_hand_p)
	
func grab_comp_hand(hand):
	comp_hand = hand
	
func grab_label_player(index_hand_p):
	var player_card = player_hand[index_hand_p]
	var suit_name = card.Suit.keys()[player_card.suit_type]
	player_label.text = "Player Card : " + str(player_card.card_rank) + " of " + str(suit_name)
	
func grab_label_comp(index_hand_c):
	var comp_card = comp_hand[index_hand_c]
	var suit_name = card.Suit.keys()[comp_card.suit_type]
	computer_label.text = "Computer Picks : " + str(comp_card.card_rank) + " of " + str(suit_name)

func grab_label_table(card_table):
	var suit_name = card.Suit.keys()[card_table.suit_type]
	table_label.text = "Card On Table : " + str(card_table.card_rank) + " of " + str(suit_name)

func _on_back_pressed() -> void:
	index_hand_p = (index_hand_p - 1 + player_hand.size()) % player_hand.size()
	grab_label_player(index_hand_p)

func _on_next_pressed() -> void:
	index_hand_p = (index_hand_p + 1) % player_hand.size()
	grab_label_player(index_hand_p)
	
func _on_play_pressed() -> void:
	if not game_manager.is_player_turn:
		print("Not your turn, wait")
		return
		
	player_play.emit(index_hand_p)

func _on_pass_pressed() -> void:
	if not game_manager.is_player_turn:
		print("Not your turn, wait")
		return
	player_label.text = "Player Pass"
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
