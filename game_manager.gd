extends Node2D

var player_hand :Array = []
var comp_hand : Array = []
var card_on_table : Array = []

var is_player_turn : bool = true

signal comp_play
signal card_table

signal comp_pass

func grab_player_hand(hand):
	player_hand = hand

func grab_comp_hand(hand):
	comp_hand = hand
	
func player_turn(index_hand_p):
	var player_pick = player_hand[index_hand_p]
	if card_on_table.is_empty():
		print("Player played a ",player_pick.card_rank,player_pick.suit_type)
		card_on_table.append(player_pick)
		card_table.emit(player_pick)
		player_hand.remove_at(index_hand_p)
		switch_turn()
	else:
		if card_on_table[0].card_value < player_pick.card_value:
			card_on_table.clear()
			print("Player played a ",player_pick.card_rank,player_pick.suit_type)
			card_on_table.append(player_pick)
			card_table.emit(player_pick)
			player_hand.remove_at(index_hand_p)
			switch_turn()
		else:
			print("card invalid")
	
func comp_turn():
	var comp_pick = null
	if card_on_table.is_empty():
		comp_pick = comp_hand[0]
		comp_play.emit(0)
		print("Computer played a ",comp_pick.card_rank,comp_pick.suit_type)
		card_on_table.append(comp_pick)
		card_table.emit(comp_pick)
		comp_hand.remove_at(0)
		switch_turn()
		
	else:
		var card_index = 0
		var tolerence = 4
		for i in range(0,comp_hand.size(),1):
			if comp_hand[i].card_value > card_on_table[0].card_value:
				comp_pick = comp_hand[i]
				card_index = i
				var selisih_value = comp_pick.card_value - card_on_table[0].card_value
				if comp_hand.size() <=3 or tolerence >= selisih_value:
					break
				elif selisih_value > tolerence and comp_hand.size() >3:
					comp_turn_pass()
					return
			else:
				comp_pick = null
		if comp_pick != null:
			card_on_table.clear()
			print("Comp played a ",comp_pick.card_rank,comp_pick.suit_type)
			comp_play.emit(card_index)
			card_on_table.append(comp_pick)
			card_table.emit(comp_pick)
			comp_hand.remove_at(card_index)
			switch_turn()
		else:
			comp_turn_pass()
	
func switch_turn():
	if is_player_turn:
		is_player_turn = false
		await get_tree().create_timer(1.0).timeout
		comp_turn()
	else:
		is_player_turn = true

func player_turn_pass():
	card_on_table.clear()
	switch_turn()
	
func comp_turn_pass():
	comp_pass.emit()
	card_on_table.clear()
	switch_turn()
				
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$"../Basic Ui".player_play.connect(player_turn)
	$"../Basic Ui".player_pass.connect(player_turn_pass)
	


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
