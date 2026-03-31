extends Node2D
# array buat load setiap kartu
var full_deck : Array = []
# array buat nyimpen deck yang bakal di play
var current_deck : Array = []

var player_hand : Array = []
var comp_hand : Array = []
var card_on_table : Array = []

# array buat fille path setiap folder suit
var suit_path : Array = []
# string file path folder Cards
var file_path = "res://Cards/"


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

func game_manager():
	if card_on_table.is_empty():
		print("Computer played a ",comp_hand[1].card_rank,comp_hand[1].suit_type)
		card_on_table.append(comp_hand.pop_front())
	else:
		if card_on_table[0].card_value < player_hand[7].card_value:
			print("Player played a ",player_hand[7].card_rank,player_hand[7].suit_type)
			card_on_table.append(player_hand.pop_back())
		else:
			print("card invalid")
	
	
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	load_all_cards()
	shuffle_card()
	sort_hand(player_hand)
	sort_hand(comp_hand)
	
	print("p hand")
	for i in player_hand:
		print("Value : ", i.suit_type, " Rank  : ", i.card_rank)
	print("c hand")
	for i in comp_hand:
		print("Value : ", i.suit_type, " Rank  : ", i.card_rank)
	
	game_manager()
	game_manager()
	
	
	
		
	
	
	



# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
