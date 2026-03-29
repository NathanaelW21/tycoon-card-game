class_name Card extends Resource

enum Suit {
	Clubs,
	Diamonds,
	Hearts,
	Spades,
}
@export var suit_type : Suit
@export var card_rank : String 
@export_range(0,14) var card_value :  int 
@export var texture : Texture2D 
