extends Node2D
# array buat load setiap kartu
var full_deck : Array = []
# array buat nyimpen deck yang bakal di play
var current_deck : Array = []

# signal yang ngirim array tangan ke ui_basic.gd
signal player_hand_ui(player_hand:Array)
signal comp_hand_ui(comp_hand:Array)

# signal yang ngirim array tangan ke game_manager.gd
signal player_hand_gm(player_hand:Array)
signal comp_hand_gm(comp_hand:Array)

# array buat nyimpen karu yang in play
var player_hand : Array = []
var comp_hand : Array = []

# array buat file path setiap folder suit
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
	
	
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	# untuk ngeload semua kartu sama ngacak kartu
	load_all_cards()
	shuffle_card()
	
	# untuk ngeload semua kartu sama ngacak kartu
	sort_hand(player_hand)
	sort_hand(comp_hand)
	
	# buat ngirim player & comp hand ke basic_ui & game_manager
	player_hand_ui.connect($"Basic Ui".grab_player_hand)
	comp_hand_ui.connect($"Basic Ui".grab_comp_hand)
	player_hand_ui.emit(player_hand)
	comp_hand_ui.emit(comp_hand)
	
	player_hand_gm.connect($"GameManager".grab_player_hand)
	comp_hand_gm.connect($"GameManager".grab_comp_hand)
	player_hand_gm.emit(player_hand)
	comp_hand_gm.emit(comp_hand)
	
	
	print("p hand")
	for i in player_hand:
		print("Value : ", i.suit_type, " Rank  : ", i.card_rank)
	print("c hand")
	for i in comp_hand:
		print("Value : ", i.suit_type, " Rank  : ", i.card_rank)
		



# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
