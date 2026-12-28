class_name MazeData
## The mazes as data, seen from the side. A place is [x, n]: x in pixels, n = the n-th floor above the street at this x.
## buildings [picture, x]; HOUSE holds their floors measured on the pictures [left, right, y] (picture pixels), the street
## line (base) and where their lamps burn. Bridges [x0, x1, height, picture] join floors of the same height.
## ladders [x, n] end at floor n and stand on the floor below it. Everything big is used once: the street never repeats.
const SCALE := 0.875                 # pixels of the game for one pixel of the picture
const HOUSE := {
	"batik": {"base": 810, "floors": [[45, 1222, 487], [75, 1190, 52]], "lamps": [[375, 590], [240, 330]]},
	"frame": {"base": 1228, "floors": [[45, 805, 908], [45, 805, 578], [45, 805, 246]], "lamps": [[425, 1090]]},
	"tea": {"base": 810, "floors": [[72, 560, 375], [608, 1238, 468], [582, 1246, 103]], "lamps": [[325, 560], [830, 590], [915, 330], [790, 230], [1020, 230]]},
	"tree": {"base": 1228, "floors": [[275, 800, 908], [52, 570, 576], [118, 745, 242]], "lamps": [[310, 318], [118, 483], [735, 550], [130, 695], [225, 732], [640, 1022], [728, 996]]},
	"fruit": {"base": 812, "floors": [[38, 1228, 470], [38, 1225, 133]], "lamps": [[635, 590], [700, 310]]},
	"tower": {"base": 1225, "floors": [[70, 780, 895], [90, 757, 555], [125, 725, 240]], "lamps": [[425, 1080], [325, 760], [530, 760]]}}
const MAZES := {
	"malam": {"song": "malam", "wide": 6400, "silver": 4800, "gold": 5800, "time": 260, "start": [130, 0], "gate": [6235, 0],
		"buildings": [["batik", 220], ["frame", 1370], ["tea", 2170], ["tree", 3330], ["fruit", 4130], ["tower", 5300]],
		"bridges": [[2060, 2690, 590, "bridge_rope"], [3240, 3585, 288, "bridge_bamboo"]],
		"ladders": [[335, 1, "wood"], [1180, 1, "wood"], [640, 2, "wood"], [1120, 2, "wood"], [1480, 1, "bamboo"], [1990, 1, "bamboo"], [1640, 2, "bamboo"], [1910, 2, "bamboo"], [1500, 3, "bamboo"], [2010, 3, "bamboo"], [2280, 1, "wood"], [2740, 1, "wood"], [3205, 1, "wood"], [2950, 2, "wood"],
			[3985, 1, "rope"], [3425, 2, "rope"], [3790, 2, "rope"], [3490, 3, "rope"], [3900, 2, "rope"], [4230, 1, "wood"], [5120, 1, "wood"], [4400, 2, "wood"], [4960, 2, "wood"], [5420, 1, "wood"], [5925, 1, "wood"], [5560, 2, "wood"], [5840, 2, "wood"], [5440, 3, "bamboo"], [5780, 3, "bamboo"]],
		"stalls": [["satay", 1050, 0], ["noodle", 4360, 0]],
		"crates": [[450, 0], [1700, 0], [3100, 0], [4650, 0], [890, 2], [1700, 3], [4760, 2], [5665, 1]],
		"hides": [["table", 640, 0], ["barrel", 1255, 0], ["laundry", 1570, 0], ["basket", 2150, 0], ["barrel", 2940, 0], ["basket", 3560, 0], ["table", 4880, 0], ["barrel", 5530, 0], ["laundry", 6060, 0], ["basket", 480, 1], ["barrel", 1000, 1], ["barrel", 1820, 1], ["laundry", 2520, 1], ["table", 2850, 1], ["basket", 3715, 1], ["barrel", 4575, 1], ["laundry", 5040, 1], ["basket", 5765, 1],
			["laundry", 480, 2], ["barrel", 1010, 2], ["table", 1770, 2], ["laundry", 3140, 2], ["barrel", 3680, 2], ["laundry", 4580, 2], ["table", 5090, 2], ["barrel", 5700, 2], ["barrel", 1860, 3], ["basket", 3700, 3], ["table", 5600, 3]],
		"gongs": [[2480, 0], [4475, 1], [2790, 2]], "puddles": [[800, 0], [2210, 0], [3485, 0], [5010, 0]], "tubes": [[1225, 2], [3215, 2], [5180, 1], [3630, 1]],
		"pieces": [[1590, 3], [3600, 3], [5695, 3]],
		"people": [["p_seller", 915, 0], ["p_batik_lady", 780, 1], ["p_boy", 1725, 1], ["p_grandma", 2620, 0], ["p_tea_man", 3050, 1], ["p_woman", 3408, 0], ["p_girls", 3570, 2], ["p_sleeper", 4715, 1]],
		"cats": [[560, 2], [4640, 1]],
		"goods": [["fruit", 3312, 0], ["plants", 1356, 0], ["bike", 4085, 0], ["sacks", 5230, 0], ["crates", 4870, 1], ["plants", 740, 2], ["sacks", 1560, 1], ["plants", 5640, 0]],
		"tall": [["lamp", 215, 330], ["penjor", 2135, 400], ["lamp", 2675, 330], ["palm", 6350, 330], ["lamp", 4085, 330], ["palm", 40, 300], ["penjor", 5330, 400], ["lamp", 5990, 330]],
		"lines": [[1240, 1415, 700], [5190, 5385, 592]],
		"villains": [["guard", [[2600, 0], [1300, 0]]], ["thief", [[1150, 1], [420, 1], [700, 2], [1200, 2]]], ["chaser", [[1950, 1], [1560, 1], [1760, 3], [2040, 2]]], ["guard", [[2400, 2], [3180, 2], [3160, 1], [2780, 1]]], ["thief", [[3800, 1], [3520, 2], [3800, 3], [3630, 1]]],
			["guard", [[5150, 1], [4280, 1], [4480, 2], [5150, 2]]], ["chaser", [[5880, 1], [5470, 2], [5860, 3], [5450, 3]]], ["guard", [[5850, 0], [3500, 0]]]]},
	# One giant maze on one screen. Places here are [x, row], row 0 = the deepest; "rows" are its floors [from, to], "walls"
	# [row, x] are 48 wide, a gap without a wall is a hole to fall through. The deep rows are short: there the thumbs lie.
	"candi": {"song": "malam", "wide": 3048, "one": true, "silver": 5000, "gold": 6200, "time": 260, "start": [130, 5], "gate": [2900, 5], "buildings": [], "bridges": [], "goods": [], "people": [], "tall": [], "lines": [], "stalls": [], "cats": [[655, 4]],
		"rows": [[[600, 2200]], [[600, 1226], [1274, 1926], [1974, 2500]], [[40, 756], [804, 1576], [1624, 2620]], [[40, 956], [1004, 1866], [2024, 3008]], [[40, 536], [584, 1476], [1524, 2326], [2374, 3008]], [[40, 876], [924, 1876], [2040, 3008]]],
		"walls": [[1, 1226], [1, 1926], [2, 756], [2, 1576], [3, 956], [3, 1976], [4, 536], [4, 1476], [4, 2326], [5, 876], [5, 1876]],
		"ladders": [[300, 5, "bamboo"], [760, 5, "wood"], [980, 5, "rope"], [1400, 5, "wood"], [2700, 5, "bamboo"], [150, 4, "wood"], [1200, 4, "bamboo"], [1650, 4, "rope"], [2230, 4, "wood"], [2900, 4, "rope"], [500, 3, "rope"], [1080, 3, "wood"], [2520, 3, "bamboo"],
			[680, 2, "bamboo"], [1450, 2, "rope"], [1750, 2, "wood"], [2300, 2, "rope"], [900, 1, "wood"], [1600, 1, "bamboo"], [2080, 1, "wood"]],
		"crates": [[2110, 3], [920, 2], [1450, 0]],
		"hides": [["basket", 540, 5], ["world/jar", 1200, 5], ["barrel", 1560, 5], ["world/jar", 2420, 5], ["barrel", 430, 4], ["world/bush", 870, 4], ["basket", 1300, 4], ["world/jar", 1850, 4], ["barrel", 2560, 4], ["world/bush", 330, 3], ["basket", 800, 3], ["world/jar", 1350, 3], ["world/hibiscus", 2380, 3], ["barrel", 2720, 3],
			["world/jar", 250, 2], ["basket", 1300, 2], ["barrel", 1990, 2], ["world/bush", 2410, 2], ["basket", 1080, 1], ["world/jar", 1350, 1], ["barrel", 2190, 1], ["world/jar", 1150, 0], ["barrel", 1800, 0]],
		"gongs": [[2250, 5], [1500, 3], [1300, 0]], "puddles": [[660, 5], [620, 3], [2150, 2], [1700, 0]], "tubes": [[100, 3], [2120, 4], [1860, 1], [2540, 5]], "pieces": [[1740, 5], [720, 0], [2420, 1]],
		"torches": [[400, 5], [1290, 5], [2340, 5], [230, 4], [1090, 4], [1750, 4], [2800, 4], [700, 3], [1430, 3], [2620, 3], [400, 2], [1190, 2], [2080, 2], [800, 1], [1680, 1], [2370, 1], [1000, 0], [1900, 0]],
		"deco": [["arch", 130, 5, 190], ["pillar", 620, 5, 205], ["guardian", 1640, 5, 170], ["pillar", 2790, 5, 230], ["pillar", 2985, 5, 230], ["fern", 2090, 5, 80], ["ruinpillar", 75, 4, 150], ["fern", 500, 4, 80], ["pillar", 1440, 4, 205], ["guardian", 1960, 4, 175], ["rubble", 2440, 4, 90], ["fern", 2980, 4, 85], ["arch", 600, 3, 195], ["mushroom", 230, 3, 70], ["pillar", 1150, 3, 205], ["pillar", 1580, 3, 205], ["crystals", 2960, 3, 95], ["ruinpillar", 2310, 3, 150],
			["rubble", 110, 2, 100], ["mushroom", 330, 2, 80], ["crystals", 590, 2, 90], ["ruinpillar", 1000, 2, 160], ["fern", 1530, 2, 85], ["arch", 1880, 2, 195], ["crystals", 2590, 2, 80], ["ruinpillar", 1180, 1, 150], ["fern", 1310, 1, 80], ["guardian", 2010, 1, 150], ["crystals", 640, 0, 100], ["guardian", 1500, 0, 185], ["arch", 1980, 0, 195], ["rubble", 2170, 0, 80]],
		"drips": [[480, 5], [1080, 5], [2500, 5], [820, 4], [2100, 4], [2640, 4], [260, 3], [1280, 3], [2800, 3], [860, 2], [1380, 2], [2220, 2], [1000, 1], [1850, 1], [780, 0], [1250, 0], [1700, 0]],
		"villains": [["guard", [[1430, 4], [640, 4]]], ["thief", [[900, 3], [90, 3]]], ["chaser", [[1820, 3], [1420, 3]]], ["guard", [[2950, 3], [2070, 3]]], ["thief", [[1570, 4], [2290, 4]]], ["guard", [[2580, 2], [1670, 2]]], ["chaser", [[2150, 0], [660, 0]]], ["guard", [[2200, 5], [2650, 5]]]]}}
