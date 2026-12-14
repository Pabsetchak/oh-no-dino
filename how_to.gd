extends Control

# One page per entry: [title, text]. These words were written with AI help:
# rewrite them in your own words if the jam's no-AI-writing rule covers them.
const PAGES = [
	["How to play", "Survive while the dial cranks from 1 to 11. Every level is faster and brings new events.\n\nFail an event and you lose a heart. Lose all 3 and the run is over.\n\nJump: Space, W or Up\nCrouch: S or Down\nParry: F, D or Right\nPause: Esc or P"],
	["Cactus", "A cactus slides in along the ground.\n\nJump over it. Hold jump to keep hopping."],
	["Dirt clods", "Clods of dirt fly in at two heights.\n\nJump over the low ones. Crouch under the high ones."],
	["Swords", "A sword flies straight at you.\n\nPress Parry just as it reaches you to knock it away. Too early or too late and it hits you.\n\nSome parries are critical: they launch you into the air and speed the whole world up."],
	["Meteors", "Meteors fall from the sky. A marker on the ground shows where each one will land.\n\nClick the meteor before it hits the ground."],
	["Lava", "The ground glows, then turns to lava.\n\nThe heat bar fills while you stand on it and cools while you are in the air. Keep jumping until the lava is gone."],
	["Quick-time letters", "Time slows down and three letters appear.\n\nPress them in order before the bar runs out."],
	["Dance floor", "Green circles appear, each with a red ring shrinking towards it.\n\nClick each circle when its ring meets it. Two misses and you fail."],
	["Customer", "A hungry customer wants a dish.\n\nClick the ingredients in the order shown before their patience runs out. A wrong ingredient throws the plate and you start again."],
]
var page = 0

func _ready() -> void:
	visible = false
	show_page()

func open():
	page = 0
	show_page()
	visible = true

func show_page():
	$Panel/Box/Title.text = PAGES[page][0]
	$Panel/Box/Body.text = PAGES[page][1]
	$Panel/Box/Nav/Count.text = str(page + 1) + " / " + str(PAGES.size())
	$Panel/Box/Nav/Back.disabled = page == 0
	$Panel/Box/Nav/Next.disabled = page == PAGES.size() - 1

func _on_back_pressed() -> void:
	page = max(page - 1, 0)
	show_page()

func _on_next_pressed() -> void:
	page = min(page + 1, PAGES.size() - 1)
	show_page()

func _on_close_pressed() -> void:
	visible = false

func _unhandled_input(event: InputEvent) -> void:
	# Arrow keys turn pages, Escape closes.
	if not visible:
		return
	if event.is_action_pressed("ui_left"):
		_on_back_pressed()
	elif event.is_action_pressed("ui_right"):
		_on_next_pressed()
	elif event.is_action_pressed("ui_cancel"):
		_on_close_pressed()
	else:
		return
	get_viewport().set_input_as_handled()
