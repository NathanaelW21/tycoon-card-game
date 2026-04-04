extends Node2D
# array buat load setiap kartu
var full_deck : Array = []
# array buat nyimpen deck yang bakal di play
var current_deck : Array = []

# signal yang ngirim array tangan ke ui
signal player_hand_sent(player_hand:Array)
signal comp_hand_sent(comp_hand:Array)

# array buat nimpen karu yang in play
var player_hand : Array = []
var comp_hand : Array = []
var card_on_table : Array = []

# array buat fille path setiap folder suit
var suit_path : Array = []
# string file path folder Cards
var file_path = "res://Cards/"

@onready var player_card: Label = $PlayerCard
@onready var next: Button = $controls/MarginContainer/GridContainer/Next
@onready var previous: Button = $controls/MarginContainer/GridContainer/Previous


func load_all_cards():
	# ngambil setiap path folder di folder Cards
	for suit_folder in DirAccess.get_directories_at(file_path):
		suit_path.append("res://Cards/" + str(suit_folder))
	# ngambil kartu di setiap folder suits, terus di load
	for suit_folder in suit_path:
		for card_file in DirAccess.get_files_at(suit_folder):
			if card_file.right(5) == ".tres":
				var card_path = suit_folder +"/"+ card_file
				var card = load(card_path)
				full_deck.append(card)

# fungsi buat shuffle/randomize deck kartu dan ngebagi rata antar players
func shuffle_card ():
	# ngecopy ke deck baru biar ntar reset lebih gampang
	current_deck = full_deck.duplicate()
	current_deck.shuffle()
	
	while not current_deck.is_empty():
		player_hand.append(current_deck.pop_back())
		comp_hand.append(current_deck.pop_back())
		
# fungsi buat ngasih parameter sorting custom
func sort_ascending(a,b):
	return a.card_value < b.card_value
	
# fungsi buat sorting dari value ascending
func sort_hand (hand_to_sort: Array):
	hand_to_sort.sort_custom(sort_ascending)

func player_turn():
	var player_pick = player_hand[7]
	if card_on_table.is_empty():
		print("Player played a ",player_pick.card_rank,player_pick.suit_type)
		card_on_table.append(player_pick)
		player_hand.remove_at(1)
		
	else:
		if card_on_table[0].card_value < player_pick.card_value:
			card_on_table.clear()
			print("Player played a ",player_pick.card_rank,player_pick.suit_type)
			card_on_table.append(player_pick)
			player_hand.remove_at(7)
		else:
			print("card invalid")
	
func comp_turn():
	var comp_pick = null
	if card_on_table.is_empty():
		comp_pick = comp_hand[0]
		print("Computer played a ",comp_pick.card_rank,comp_pick.suit_type)
		card_on_table.append(comp_pick)
		comp_hand.remove_at(1)
		
	else:
		for i in range(1,comp_hand.size(),1):
			if comp_hand[i].card_value > card_on_table[0].card_value:
				comp_pick = comp_hand[i]
				break
			else:
				comp_pick = null
		if comp_pick != null:
			card_on_table.clear()
			print("Comp played a ",comp_pick.card_rank,comp_pick.suit_type)
			card_on_table.append(comp_pick)
			comp_hand.remove_at(7)
		else:
			print("card invalid")
	
func game_manager():
	var is_player_turn = false
	if  not is_player_turn:
		comp_turn()
		is_player_turn = true
	else:
		player_turn()
		is_player_turn = false
	
	
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	load_all_cards()
	shuffle_card()
	player_hand_sent.connect($"Basic Ui".grab_player_hand)
	comp_hand_sent.connect($"Basic Ui".grab_comp_hand)
	sort_hand(player_hand)
	sort_hand(comp_hand)
	player_hand_sent.emit(player_hand)
	comp_hand_sent.emit(comp_hand)
	
	
	print("p hand")
	for i in player_hand:
		print("Value : ", i.suit_type, " Rank  : ", i.card_rank)
	print("c hand")
	for i in comp_hand:
		print("Value : ", i.suit_type, " Rank  : ", i.card_rank)
		
	game_manager()
	game_manager()
	game_manager()
	game_manager()



# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
