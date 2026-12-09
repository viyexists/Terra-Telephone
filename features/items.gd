extends Node

signal item_bought(item_id: int)

enum {
	ID, NAME, COST, IMAGE_PATH, ITEM_EFFECT
}

# Note on cost: Its stored as a int so 100 means $1.00 and 4199 means 41.99 and so on

var all_items: Array[Array] = [
	# ID: int, Name: String, cost: int, sprite: String, item effect: String
	[0, "Egg", 5.0, "res://assets/terra_assets/sprites/level/Egg.webp", "slowness"],
	[1, "Clover", 2.0, "res://assets/terra_assets/sprites/level/PlantClover2.webp", "less tax"],
	[2, "Mushroom", 3.0, "res://assets/terra_assets/sprites/level/Mushroom1.webp", "nothing"],
	[3, "Shiny Tablet", 9.0, "res://assets/custom/ButtonBattery.png", "super speed"],
	[4, "Puffball Mushroom", 6.5, "res://assets/terra_assets/sprites/level/Mushroom7.webp", "inverted controls"]
]

var bought_items: Array[int] = []

## Attempt to buy an item. True is successful, False otherwise
func buy(item_id: int, free: bool = false) -> bool:
	var item = all_items[item_id]
	if item[COST] <= Global.coins or free:
		if not free: Global.coins -= item[COST]
		bought_items.push_back(item_id)
		item_bought.emit(item_id)
		return true
	return false

func stringifyCost(cost: int) -> String:
	return "$%d.%d" % [cost / 100, cost % 100]
