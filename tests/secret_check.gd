extends Node
## Every hidden passage: Bimo walks through the wall, takes its 5 coins and comes out again.
var bad := 0
func _ready() -> void:
	Save.enabled = false; Game.host = self; preload("res://tests/bot.gd").all_done()
	for key in LevelData.L:
		for q in LevelData.L[key].get("secrets", []):
			var l = Game.LEVEL.instantiate(); l.world = key.left(-1); l.number = int(key.right(1)); add_child(l)
			for e in l.enemies: e.queue_free()
			l.player.safe = 99.0; l.player.place(l.at(q[0] - 1.0, q[2]) - Vector2(0, 2))
			await get_tree().create_timer(0.2).timeout
			Input.action_press("right"); await get_tree().create_timer(0.95).timeout; Input.action_release("right"); await get_tree().create_timer(0.2).timeout
			var deep: float = l.player.position.x / 64.0; var h: float = (576.0 - l.player.position.y) / 64.0; var took: int = l.coins
			Input.action_press("left"); await get_tree().create_timer(1.25).timeout; Input.action_release("left")
			var good: bool = took >= 5 and absf(h - q[2]) < 0.1 and l.secrets[0].found and l.player.position.x / 64.0 < q[0] and l.secrets[0].cover.modulate.a > 0.9
			if not good: bad += 1
			print("  ok   " if good else "  FAIL ", key, " passage: %d coins, reached %.1f, back at %.1f" % [took, deep, l.player.position.x / 64.0]); l.free()
	print("SECRET CHECK: %d failures" % bad); Game.quit(mini(bad, 1))
