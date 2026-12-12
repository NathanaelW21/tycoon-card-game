extends Node2D

@onready var basic_ui: CanvasLayer = $"../Basic Ui"

# slot scene win lose 
@export var win_screen : PackedScene
@export var lose_screen : PackedScene


var player_hand :Array = []
var comp_hand : Array = []
var card_on_table : Array = []

var is_player_turn : bool = true

var revolution : bool = false

signal comp_play
signal cards_table

signal comp_pass

func grab_player_hand(hand):
	player_hand = hand

func grab_comp_hand(hand):
	comp_hand = hand

func take_cards(hand: Array, picks : Array):
	var sorted_picks = picks.duplicate()
	sorted_picks.sort_custom(func(a, b): return a > b)
	var taken = []
	for i in sorted_picks:
		taken.append(hand[i])
		hand.remove_at(i)
	return taken
	

# fungsi yang akan memvalidasi tangan pilihan
func valid_play(player_picks:Array):
	card_on_table.clear()
	card_on_table = take_cards(player_hand, player_picks)
	cards_table.emit(card_on_table) 
	basic_ui.display_hand()
	switch_turn()

# fungsi yang akan menolak tangan pilihan
func invalid_play():
	basic_ui.display_hand()
	print("Card Invalid")

func strength(card):
	# kalo revolution value dijadiin negative
	if revolution:
		return - card.card_value
	return card.card_value
	
# fungsi untuk pengecekan value kartu yang akan di play
func card_value_check(hand : Array, pick : Array):
	if card_on_table.is_empty():
		return false
	
	return strength(card_on_table[0]) < strength(hand[pick[0]])
	
	
	
func player_turn(selected_indices:Array):
	var player_picks : Array = selected_indices
	if card_on_table.is_empty():
		valid_play(player_picks)
	else:
		if card_on_table.size() == player_picks.size():
			if card_value_check(player_hand, player_picks):
				valid_play(player_picks)
			else: 
				invalid_play()
		else:
			invalid_play()
			
func get_card_groups() -> Array: # untuk ngekelompikin karu jadi pair/trio/quad 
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
	all_comb_cards.sort_custom(func(a, b):
		return strength(comp_hand[a[0]]) < strength(comp_hand[b[0]]))
	var comp_picks : Array  = []
	if card_on_table.is_empty(): # kondisi jika meja kosong
		comp_picks = all_comb_cards[0].duplicate()
		card_on_table = take_cards(comp_hand, comp_picks)
		comp_play.emit(card_on_table)
		cards_table.emit(card_on_table)
		switch_turn()
		
	else: # kondisi jika meja tidak kosong
		var tolerence = 4 # batas toleransi gap antar value kartu pilihan sama kartu meja
		for i in range(0,all_comb_cards.size(),1):
			var current_group : Array = all_comb_cards[i]
			if current_group.size() >= card_on_table.size(): # ngecek apakah tangan jumlahnya sama
				if card_value_check(comp_hand, current_group): # ngecek apakah tangan valuenya diatas
					for j in range(card_on_table.size()):
						comp_picks.append(current_group[j]) 
						
					# pengecekan kondisi tangan + table 
					var selisih_value = strength(comp_hand[comp_picks[0]]) - strength(card_on_table[0])
					if comp_hand.size() <=3 or tolerence >= selisih_value:
						break
					else:
						comp_picks.clear()
						break
						
		# tangan dimainkan ke meja			
		if comp_picks.size() > 0:
			card_on_table = take_cards(comp_hand, comp_picks)
			comp_play.emit(card_on_table)
			cards_table.emit(card_on_table)
			switch_turn()
		else:
			comp_turn_pass()

func win_condition():
	if player_hand.is_empty():
		get_tree().change_scene_to_packed(win_screen)
	elif comp_hand.is_empty():
		get_tree().change_scene_to_packed(lose_screen)

func switch_turn():
	win_condition()
	
	is_player_turn = !is_player_turn
	
	if is_player_turn:
		print("Giliran Player")
	else:
		print("Giliran Komputer")
		await get_tree().create_timer(1.0).timeout
		comp_turn()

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
