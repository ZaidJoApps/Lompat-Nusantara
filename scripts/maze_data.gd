class_name MazeData
## The mazes as data, seen from the side. Units are tiles (64 px); a place is [x, floor], floor 0 = the street, the last
## floor = the rooftops. floors = the pieces of every floor (gaps between them can be jumped), ladders [x, floor] go one
## floor up. A stall has a roof to jump on. Villains walk round their route and use ladders, but cannot jump gaps.
const MAZES := {
	"malam": {"song": "malam", "wide": 62, "silver": 4800, "gold": 5600, "time": 240, "start": [2, 0], "gate": [59.8, 0],
		"floors": [[[0, 62]], [[5, 19], [23, 37], [41, 58]], [[0, 12], [16, 30], [34, 47], [51, 62]], [[6, 21], [25, 39], [43, 56]], [[1, 10], [14, 26], [30, 42], [46, 61]]],
		"ladders": [[8, 0], [17, 0], [26, 0], [35, 0], [44, 0], [55, 0], [10, 1], [18, 1], [28, 1], [36, 1], [43, 1], [54, 1], [7, 2], [20, 2], [27, 2], [37, 2], [45, 2], [53, 2], [9, 3], [15, 3], [36, 3], [48, 3], [55, 3]],
		"stalls": [["fruit", 12, 0], ["satay", 23, 0], ["noodle", 40, 0], ["batik", 50, 0], ["batik", 14, 1], ["fruit", 31, 1], ["satay", 49.6, 1], ["noodle", 4, 2], ["satay", 23, 2], ["fruit", 41, 2], ["batik", 57, 2], ["fruit", 11.8, 3], ["noodle", 33, 3], ["satay", 50.6, 3]],
		"crates": [[5, 0], [20, 0], [32, 0], [47.6, 0], [24.4, 1], [39, 2], [18.2, 3], [20, 4], [52, 4]],
		"hides": [["barrel", 14.8, 0], ["table", 29.4, 0], ["laundry", 37.4, 0], ["barrel", 53, 0], ["laundry", 11.6, 1], ["barrel", 33.6, 1], ["table", 52.2, 1], ["barrel", 1.4, 2], ["table", 25.3, 2], ["barrel", 34.8, 2], ["laundry", 59.9, 2], ["barrel", 13.8, 3], ["laundry", 30.4, 3], ["table", 46.8, 3], ["laundry", 5, 4], ["barrel", 22.6, 4], ["table", 39.2, 4], ["laundry", 57.4, 4]],
		"gongs": [[45.7, 0], [46.6, 1], [29.3, 2], [24.8, 4]], "puddles": [[10, 0], [28, 0], [42.2, 0], [44.4, 2]], "tubes": [[56.8, 1], [38.4, 3], [17.4, 4]],
		"pieces": [[2.6, 4], [33, 3, 2.7], [59.8, 4]],
		"villains": [["guard", [[48, 0], [21, 0]]], ["thief", [[36, 1], [25, 1], [18.5, 2], [29, 2]]], ["chaser", [[44, 3], [55, 3], [59.6, 4], [47, 4]]], ["thief", [[7, 3], [20, 3], [15.5, 4], [24, 4]]], ["guard", [[52, 1], [42, 1], [36, 2], [46, 2]]], ["guard", [[26, 3], [38, 3], [41, 4], [31, 4]]]]}}
