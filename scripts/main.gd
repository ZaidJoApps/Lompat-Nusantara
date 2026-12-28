extends Node
## Main scene: only holds the current page (menu, world map or level). Game (autoload) swaps the pages.
func _ready() -> void:
	Game.host = self
	Game.show_menu(false)
