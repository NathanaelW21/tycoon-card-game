extends CanvasLayer

var player_hand :Array = []
var comp_hand : Array = []


@onready var player_label: Label = $HBoxContainer/VBoxContainer/Player
@export  var card : Resource
var index_hand = 1


func grab_player_hand(hand):
	player_hand = hand

func grab_comp_hand(hand):
	comp_hand = hand
	
func grab_label_player(index_hand):
	var player_card = player_hand[index_hand]
	var suit_name = card.Suit.keys()[player_card.suit_type]
	player_label.text = "Player Card : " + str(player_card.card_rank) + " of " + str(suit_name)

func _on_back_pressed() -> void:
	index_hand = (index_hand - 1 + player_hand.size()) % player_hand.size()
	grab_label_player(index_hand)

func _on_next_pressed() -> void:
	index_hand = (index_hand + 1) % player_hand.size()
	grab_label_player(index_hand)
	
func _ready() -> void:
	pass
func _process(delta: float) -> void:
	pass
