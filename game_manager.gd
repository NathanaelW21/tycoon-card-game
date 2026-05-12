extends Node2D

@onready var basic_ui: CanvasLayer = $"../Basic Ui"

var player_hand :Array = []
var comp_hand : Array = []
var card_on_table : Array = []

var is_player_turn : bool = true

signal comp_play
signal cards_table

signal comp_pass

func grab_player_hand(hand):
	player_hand = hand

func grab_comp_hand(hand):
	comp_hand = hand

# fungsi khusu kalo player boleh mainin tangan pilihannya
func valid_play(player_picks:Array):
	card_on_table.clear()
	for i in range(player_picks.size()):
		card_on_table.append(player_hand[player_picks[i]])
		player_hand.remove_at(player_picks[i])
	
	player_picks.clear()
	cards_table.emit(card_on_table) # kode ini masih belom di ubah di ui
	basic_ui.display_hand()
	switch_turn()

# fungsi khusus kalo player gak boleh mainin tangan pilihannya
func invalid_play():
	basic_ui.display_hand()
	print("Card Invalid")
	
func player_turn(selected_indices:Array):
	var player_picks : Array = selected_indices
	if card_on_table.is_empty():
		valid_play(player_picks)
	else:
		if card_on_table.size() == player_picks.size():
			if card_on_table[0].card_value < player_hand[player_picks[0]].card_value:
				valid_play(player_picks)
			else: 
				invalid_play()
		else:
			invalid_play()
			
func get_card_groups() -> Array:
	var all_comb_cards : Array = [] # Buat nyimpen semua kombinasi pair, three/four of a kind yang ada
	var current_group : Array = [] # Group mini sebelum di append ke all_comb_cards
	for i in range(0, comp_hand.size()):
		var card_new = comp_hand[i]
		if current_group.size() == 0: # Kalo kosomg bakal langsung bikin grup baru
			current_group.append(i)
		# Kalo udh ada isi bakal bandingin kalo valuenya sama ato kaga
		elif comp_hand[current_group[0]].card_value == card_new.card_value:
			current_group.append(i)
		else:
			all_comb_cards.append(current_group.duplicate())
			current_group = [i]
	
	# Biar semua kartu masuk dan ga ada yang ngegantung 
	if current_group.size() > 0:
		all_comb_cards.append(current_group)
		
	return all_comb_cards

func comp_turn():
	var all_comb_cards : Array = get_card_groups()
	var comp_picks : Array  = []
	if card_on_table.is_empty():
		comp_picks = all_comb_cards[0].duplicate()
		card_on_table.clear()
		for i in range(comp_picks.size()):
			card_on_table.append(comp_hand[comp_picks[i]])
			comp_hand.remove_at(comp_picks[i])
		
		comp_picks.clear()
		cards_table.emit(card_on_table) # kode ini masih belom di ubah di ui
		switch_turn()
		
	else:
		for i in range(0,all_comb_cards.size(),1):
			var current_group : Array = all_comb_cards[i]
			if current_group.size() >= card_on_table.size():
				if comp_hand[current_group[0]].card_value > card_on_table[0].card_value:
					for j in range(card_on_table.size()):
						comp_picks = current_group[j].append()
					card_on_table.clear()
					comp_picks.sort_custom(func(a, b): return a > b)
					for j in range(comp_picks.size()):
						card_on_table.append(comp_hand[comp_picks[j]])
						comp_hand.remove_at(comp_picks[j])
						
					comp_picks.clear()
					cards_table.emit(card_on_table)  # kode ini masih belom di ubah di ui
					comp_play.emit(comp_picks) # kode ini masih belom di ubah di ui
					switch_turn()
					break
					
# ini tinggal modif kode lagi biar lebih smart dia liat gap antar kartu sama kapan dia milih pass semua kode di bawah hehe
				#comp_pick = comp_hand[i]
				#card_index = i
				#var selisih_value = comp_pick.card_value - card_on_table[0].card_value
				#if comp_hand.size() <=3 or tolerence >= selisih_value:
					#break
				#elif selisih_value > tolerence and comp_hand.size() >3:
					#comp_turn_pass()
					#return
			#else:
				#comp_pick = null
		#if comp_pick != null:
			#card_on_table.clear()
			#print("Comp played a ",comp_pick.card_rank,comp_pick.suit_type)
			#comp_play.emit(card_index)
			#card_on_table.append(comp_pick)
			#cards_table.emit(comp_pick)
			#comp_hand.remove_at(card_index)
			#switch_turn()
		#else:
			#comp_turn_pass()
	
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
