extends Node

signal item_bought(item_id: int)

enum {
	ID, FOR_SALE, NAME, COST, IMAGE_PATH, ITEM_EFFECT
}

# Note on cost: Its stored as a int so 100 means $1.00 and 4199 means 41.99 and so on

var all_items: Array[Array] = [
	# ID: int, for_sale: bool, Name: String, cost: int, sprite: String, item effect: String
	[0, true, "Egg", 500, "res://assets/terra_assets/sprites/level/Egg.webp", "slowness"],
	[1, true, "Clover", 200, "res://assets/terra_assets/sprites/level/PlantClover2.webp", "less tax"],
	[2, true, "Mushroom", 300, "res://assets/terra_assets/sprites/level/Mushroom1.webp", "nothing"],
	[3, true, "Shiny Tablet", 900, "res://assets/custom/ButtonBattery.png", "super speed"],
	[4, true, "Puffball Mushroom", 650, "res://assets/terra_assets/sprites/level/Mushroom7.webp", "inverted controls"],
	[5, true, "Bluebell", 850, "res://assets/terra_assets/sprites/level/Bluebell.webp", "increase max mana"],
	[6, false,"Grimoire", 1500, "res://assets/custom/grimoire_temp.png", "give random spell"]
]

## Returns a list of just the items that are for sale
func items_for_sale() -> Array:
	return all_items.filter(func(a): return a[FOR_SALE])

var bought_items: Array[int]

## Attempt to buy an item. True is successful, False otherwise
func buy(item_id: int, free: bool = false) -> bool:
	print(item_id)
	var item: Array = all_items[item_id]
	if item[COST] <= Global.coins or free:
		if not free: Global.coins -= item[COST]
		bought_items.push_back(item_id)
		item_bought.emit(item_id)
		Global.save_game()
		return true
	return false

## DEPRECATED: Old stringify cost function but uses camelCase like in Javascript instead of GDScript conventions
func stringifyCost(cost: int) -> String:
	return stringify_price(cost)

## Returns the price as a nicely formatted string
func stringify_price(price: int, include_measure_word: bool = true) -> String:
	return stringify_coins(price, true, include_measure_word)

func stringify_coins(price: int, is_price: bool = false, include_measure_word: bool = false) -> String:
	if (not is_price) and Global.infinite_coins: return "∞%s" % ("coins" if include_measure_word else "")
	@warning_ignore("integer_division")
	return "%d.%s%s" % [price / 100, str(price % 100).pad_zeros(2), (" coin" if abs(price) == 1.0 else " coins") if include_measure_word else ""]
