extends TextureButton

var card_data : Card
var card_index : int

signal card_selected

func get_card_texture(card: Card, index:int):
	card_data = card
	card_index = index
	texture_normal = card_data.texture


func _on_pressed() -> void:
	card_selected.emit()
