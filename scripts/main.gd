extends Node
## Main scene: only holds the current page (menu, world map or level). Game (autoload) swaps the pages.
func _ready() -> void:
	Game.host = self
	Game.page = Splash.new(); add_child(Game.page)      # the opening; it goes on to the menu by itself
