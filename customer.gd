extends CanvasLayer
signal failed
signal succeeded
var done = false
var recipes = {"Pizza" : ["Pizza Base", "Sauce", "Cheese"], "Ham Burger": ["Bun", "Sauce", "Patty", "Bun"], "Cheese Burger": ["Bun", "Sauce", "Patty", "Cheese", "Bun"]}
var plate = []
var order = []
@export var patience = 8.0
const PLATES = [preload("res://audio/customer/plate_place_1.ogg"), preload("res://audio/customer/plate_place_2.ogg"), preload("res://audio/customer/plate_place_3.ogg")]

func show_plate():
	$Counter/Box/Plate.text = " ".join(plate)

func finish(won):
	if done:
		return
	done = true
	if won:
		Game.play_sfx(preload("res://audio/customer/order_done.ogg"))
		succeeded.emit()
	else:
		Game.play_sfx(preload("res://audio/customer/order_wrong.ogg"))
		failed.emit()
	queue_free()

func _ready() -> void:
	var customers = get_tree().get_nodes_in_group("customer")
	if customers.size() > 1:
		queue_free()
		return
	var dish = recipes.keys().pick_random()
	order = recipes[dish]
	$Counter/Box/Order.text = dish + ": " + " ".join(order)
	$Counter/Box/Patience.max_value = patience
	for button in $Counter/Box/Buttons.get_children():
		button.pressed.connect(add.bind(button.text))
	

func _process(delta: float) -> void:
	if done:
		return
	patience -= delta
	$Counter/Box/Patience.value = patience
	if patience <= 0:
		finish(false)

func add(ingredient):
	if done:
		return
	if ingredient == order[plate.size()]:
		Game.play_sfx(PLATES.pick_random(), randf_range(0.95, 1.05))
		plate.append(ingredient)
		show_plate()
		if plate.size() == order.size():
			finish(true)
	else:
		Game.play_sfx(preload("res://audio/customer/plate_throw.ogg"))
		plate.clear()
		show_plate()
