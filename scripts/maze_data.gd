class_name MazeData
## The mazes as data. blocks = [x, y, width, height] in tiles: market platforms that are the walls. They never touch each
## other, so every place has at least two ways. hides / gongs are tiles of a block. Routes are walked round and round.
const MAZES := {
	"malam": {"song": "malam", "size": Vector2i(37, 17), "silver": 5200, "gold": 6800, "time": 240, "start": Vector2i(1, 15), "gate": Vector2i(34, 1),
		"blocks": [[2, 2, 3, 2], [6, 2, 2, 4], [9, 2, 4, 2], [14, 2, 2, 5], [17, 2, 2, 2], [20, 2, 3, 2], [2, 5, 3, 2], [9, 5, 4, 2], [17, 5, 2, 5], [20, 5, 3, 2], [2, 8, 2, 3], [5, 8, 3, 2], [9, 8, 2, 4],
			[12, 8, 4, 2], [20, 8, 3, 2], [5, 11, 3, 1], [2, 12, 2, 3], [5, 13, 6, 2], [12, 11, 2, 4], [15, 11, 4, 1], [15, 13, 3, 2], [20, 11, 3, 1], [19, 13, 4, 2],
			[24, 2, 2, 3], [27, 2, 4, 2], [32, 2, 3, 4], [27, 5, 4, 2], [24, 6, 2, 4], [32, 7, 3, 2], [27, 8, 2, 4], [30, 8, 1, 1], [30, 10, 2, 2], [33, 10, 2, 5], [24, 11, 2, 4], [27, 13, 5, 2]],
		"pieces": [Vector2i(1, 1), Vector2i(19, 10), Vector2i(35, 15)],
		"hides": {Vector2i(4, 3): "table", Vector2i(9, 5): "barrel", Vector2i(14, 6): "laundry", Vector2i(5, 11): "barrel", Vector2i(13, 11): "table", Vector2i(18, 9): "laundry", Vector2i(20, 9): "table", Vector2i(15, 14): "barrel", Vector2i(18, 2): "barrel", Vector2i(3, 12): "laundry", Vector2i(24, 4): "table", Vector2i(30, 5): "laundry", Vector2i(25, 9): "barrel", Vector2i(28, 11): "table", Vector2i(33, 10): "barrel", Vector2i(24, 14): "laundry", Vector2i(32, 5): "table"},
		"gongs": [Vector2i(12, 9), Vector2i(7, 8), Vector2i(20, 5), Vector2i(30, 8), Vector2i(27, 13)], "puddles": [Vector2i(8, 7), Vector2i(16, 10), Vector2i(11, 13), Vector2i(26, 8), Vector2i(31, 4)], "tubes": [Vector2i(11, 4), Vector2i(23, 7), Vector2i(4, 11), Vector2i(29, 12)],
		"villains": [{"kind": "guard", "route": [Vector2i(12, 7), Vector2i(19, 7), Vector2i(19, 12), Vector2i(11, 12)]}, {"kind": "thief", "route": [Vector2i(13, 4), Vector2i(8, 1), Vector2i(5, 4), Vector2i(8, 6)]}, {"kind": "chaser", "route": [Vector2i(23, 12), Vector2i(18, 15), Vector2i(14, 15), Vector2i(19, 10), Vector2i(23, 4)]}, {"kind": "thief", "route": [Vector2i(29, 4), Vector2i(26, 1), Vector2i(26, 10), Vector2i(31, 7)]}, {"kind": "guard", "route": [Vector2i(32, 12), Vector2i(26, 12), Vector2i(29, 7), Vector2i(35, 9)]}]}}
