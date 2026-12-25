extends Node
class_name Economy

signal credits_changed(new_total: int)
signal inventory_changed

const SAVE_PATH := "user://player_progress.json"
var credits: int = 0
var owned_items: Array[String] = []
var equipped_item: String = "default"

const CATALOG := {
	"urban_blue": {"name": "Urban Blue", "price": 250, "rarity": "common"},
	"copper_grid": {"name": "Copper Grid", "price": 600, "rarity": "rare"},
	"arctic_lines": {"name": "Arctic Lines", "price": 900, "rarity": "epic"},
	"neon_pulse": {"name": "Neon Pulse", "price": 1500, "rarity": "legendary"}
}

func _ready() -> void:
	load_progress()

func add_credits(amount: int) -> void:
	if amount <= 0:
		return
	credits += amount
	credits_changed.emit(credits)
	save_progress()

func purchase(item_id: String) -> bool:
	if not CATALOG.has(item_id) or owned_items.has(item_id):
		return false
	var price: int = int(CATALOG[item_id]["price"])
	if credits < price:
		return false
	credits -= price
	owned_items.append(item_id)
	credits_changed.emit(credits)
	inventory_changed.emit()
	save_progress()
	return true

func equip(item_id: String) -> bool:
	if item_id != "default" and not owned_items.has(item_id):
		return false
	equipped_item = item_id
	save_progress()
	return true

func save_progress() -> void:
	var data := {"credits": credits, "owned_items": owned_items, "equipped_item": equipped_item}
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(data))

func load_progress() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		return
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if typeof(parsed) != TYPE_DICTIONARY:
		return
	credits = maxi(0, int(parsed.get("credits", 0)))
	owned_items.assign(parsed.get("owned_items", []))
	equipped_item = str(parsed.get("equipped_item", "default"))
