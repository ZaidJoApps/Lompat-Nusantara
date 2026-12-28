# Lompat Nusantara: what has been built (for review)

> **Note, 28 December 2026:** this review describes version 0.2.0. Version 0.3.0 adds both premium worlds (6 levels, 2 bosses),
> 6 new enemies and 8 hats. `README.md` describes the current state.

Version 0.2.0, 28 December 2026. This describes the game as it is now, including what is missing or untested.

## 1. Summary

A 2D side-scrolling jump-and-run about Bimo, a village boy who follows a stolen magic gem through the worlds of Nusantara. For Android phones first, also playable on PC. Offline, landscape, Indonesian and English.

| | |
|---|---|
| Engine | Godot 4.7.2, GDScript, GL Compatibility renderer |
| Size | about 2,100 lines of game code, 23 MB of assets, 45 MB debug APK (arm64) |
| Playable now | 3 free worlds, 9 levels, 1 boss |
| Shown but not built | 2 premium worlds ("COMING SOON") |
| Real purchases | code written, not connected, nothing on sale |
| Release | not on Google Play; only a debug APK exists |

**Status of testing:** all automatic checks pass. The owner tried the first version (0.1.0, 3 levels). Nobody has played 0.2.0 yet, and it hasn't run on a phone.

## 2. Gameplay

### Bimo
Origin at the soles; collision box 40 x 92 px. One tile is 64 px.

| Value | Setting |
|---|---|
| Run speed | 340 px/s (500 with Sambal Rush) |
| Normal jump | 890 px/s, about 3.2 tiles high and 4 across |
| Bamboo Jump | 1130 px/s, about 5.2 tiles |
| Mushroom bounce | 1270 px/s, about 6.6 tiles |
| Gravity | 1900 rising, 2600 falling (px/s²) |
| Grace time after an edge | 0.10 s |
| Early jump press still counts | 0.13 s |
| Short press | cuts the jump to a small hop |
| Protection after a hit | 1.6 s |

### Lives
- 3 hearts and 3 lives. Touching an enemy, spikes or water costs one heart.
- Falling into water puts Bimo back on the last safe ground.
- No hearts left: one life is lost and he returns to the checkpoint. No lives left: game over, and the level restarts. Collected coins are kept.
- Every 50 coins collected in one level give an extra life.

### Powers (9 seconds each)
- **Sambal Rush:** faster running.
- **Bamboo Jump:** higher jumps.

### Angklung (always available, 5 s cooldown)
- Stuns enemies within 300 px for 3.2 s.
- Makes "sleeping" transparent platforms solid for 9 s. They are only needed for some hidden treasures, never to finish a level.

### Enemies
| Enemy | Behaviour |
|---|---|
| Angry chicken | walks at 75 px/s |
| Cheeky monkey | runs at 165 px/s and hops |
| Rolling durian | waits, then rolls at 190 px/s when Bimo is near |

All are beaten by jumping on them and pay one coin.

### Obstacles and helpers
Water gaps, spikes, crates, moving platforms, platforms that shake and fall 0.75 s after being stepped on, durians that drop from trees (a growing shadow warns first), bouncy mushrooms.

### Boss: Giant Durian (Hutan Durian 3)
Walks towards Bimo, crouches and leaps. Each landing sends two shockwaves along the floor. After 2 leaps he is dizzy, the only time a jump on his head hurts him. He needs 4 hits. After 2 hits he is faster, leaps 3 times, and each landing also releases a rolling durian; one heart appears in the arena. If Bimo loses a life, hits already landed still count.

## 3. Levels

Finishing a level opens the next one. Finishing all 3 levels opens the next world. Each level has 3 hidden treasures worth 10 coins each.

| Level | Length (tiles) | Loose coins | Chickens / monkeys / durians | Checkpoints | Special |
|---|---|---|---|---|---|
| Kampung Ceria 1 | 158 | 68 | 7 / 0 / 0 | 3 | teaches moving, powers and angklung with signs |
| Kampung Ceria 2 | 170 | 70 | 9 / 1 / 0 | 6 | falling platforms, first mushroom |
| Kampung Ceria 3 | 182 | 71 | 7 / 3 / 0 | 5 | falling platforms, spikes |
| Pasar Misterius 1 | 184 | 75 | 3 / 5 / 3 | 5 | market roofs |
| Pasar Misterius 2 | 178 | 63 | 3 / 6 / 3 | 6 | falling platforms, spikes |
| Pasar Misterius 3 | 190 | 70 | 2 / 6 / 6 | 6 | falling platforms, spikes |
| Hutan Durian 1 | 170 | 58 | 3 / 4 / 3 | 5 | falling durians, mushrooms, spikes |
| Hutan Durian 2 | 176 | 66 | 1 / 5 / 3 | 6 | the highest climbs, falling durians and platforms |
| Hutan Durian 3 | 172 | 67 | 2 / 5 / 3 | 4 | boss arena at the end |

An automatic player needs 29 to 49 s per level, and 81 s for the boss level. It runs straight through, so people will be slower, especially when looking for treasures. The three levels of a world share the same art; the light changes from morning to afternoon to sunset.

Completion: finishing a level counts 70 %, each treasure 10 %.

## 4. Screens

- **Main menu:** Play (goes to the first unfinished level), Worlds, Shop, Settings, Quit (PC only).
- **World map:** five painted islands. A card shows picture, story, FREE or PREMIUM, progress, and level buttons with treasures. Premium worlds show COMING SOON and Restore Purchases.
- **In a level:** hearts, lives, coins, treasures, world and level number, power bar, boss bar, pause.
- **Pause:** resume, restart, settings, map, main menu. The game pauses when the app goes to the background.
- **Result:** coins, treasures, percentage, Next Level or Continue, map, restart. **Game over:** try again, map, main menu.
- **Settings:** music, sounds, language.
- **Shop:** 8 outfits for 0, 80, 80, 150, 150, 250, 250 and 500 coins. Never real money. They change the colours of Bimo's shirt, headband and shorts, and have no effect on play.

**Controls:** arrows or A/D, Space, E and Escape on a keyboard. On a phone: left/right arrows on the left, JUMP and angklung on the right, several fingers at once, sliding between the arrows, camera cut-out respected. The Android back button goes back one page or pauses.

## 5. Art and sound

- Art: 31 pictures generated by the owner with an AI image generator. A Python tool removes the magenta background, cuts the sheets and builds the sprite atlases.
- Bimo: 24 frames. The generator could not draw alternating legs, so each run step is used twice with the other leg shaded.
- Outfits: a colour mask plus a small shader, no extra pictures.
- Sound: 23 effects and 5 music tracks generated by a Python script. **The developer (an AI) could not listen to them.**

## 6. Code structure

| File | Task |
|---|---|
| `game.gd` | page router with fade; every level start goes through `play()` |
| `world_unlock_manager.gd` | the one place that decides who may enter a world or level |
| `save.gd` | coins, progress per level, outfits, settings |
| `level_data.gd` | all 9 levels as data (positions in tiles) |
| `level.gd` | builds a level from the data; pickups, checkpoints, camera, hazards, boss arena |
| `player.gd`, `enemy.gd`, `boss.gd`, `fx.gd`, `backdrop.gd` | characters, effects, parallax background |
| `hud.gd`, `touch_controls.gd` | everything on the screen during play |
| `main_menu.gd`, `world_map.gd`, `shop.gd`, `ui_kit.gd` | pages and the shared button style |
| `outfits.gd`, `outfit.gdshader` | clothes |
| `loc.gd`, `sfx.gd` | texts in two languages, sound |
| `billing/` | shop interface, a "no shop" version and a Google Play version |

Design choices a reviewer may want to question:
- Levels are data arrays built at run time, not scenes edited in the Godot editor.
- Enemies and pickups use rectangle and distance checks, not physics areas. Patrol ranges are worked out once when the level starts.
- `level.gd` (490 lines) holds both building and rules, and is the largest file.
- The interface is built in code, not in scenes.

## 7. Saving

- One JSON file, written to a temporary file first and then swapped in.
- A damaged file is renamed and the game starts clean. Wrong value types are ignored.
- Saves from version 0.1.0 are converted.
- It is plain text without protection: coins and free-level progress can be edited by the player. Premium ownership is not stored there.

## 8. Premium worlds and billing

**Pulau Legenda** and **Gunung Membara** have no levels. They cannot be entered or bought, also not as a bundle.

Written and tested only with a pretend shop: ownership is kept in memory and comes only from the shop's list of paid products. Cancelled, failed and pending purchases unlock nothing, a refund locks the world again, and editing the save or opening the level scene directly does not help.

Not done:
- The Google Play Billing plugin files are in the project, but not enabled and not in the APK. The Google Play code has never run against real products.
- No products exist in Play Console. Planned IDs: `lompat_pulau_legenda`, `lompat_gunung_membara`, `lompat_nusantara_full_bundle`.
- Purchases would be checked on the device only, with no server.
- Because ownership is not stored, a paying player could be locked out if Google Play does not answer at start, for example offline. This needs a decision before anything is sold.

## 9. Tests

One script runs everything in under 30 seconds.

| Check | What it does | Result |
|---|---|---|
| Automatic player | plays all 9 levels with real key presses and physics | all finished on the first try |
| Treasures | climbs to all 27 treasures with real jumps | 27 of 27 |
| Rules | saving, level order, premium lock, outfits | 0 failures |
| Interface | clicks the buttons, two-finger touch, Android back | 0 failures |
| Pictures | screenshots of the screens and parts of the levels, looked at by the developer | done for the main screens |

Limits of these tests:
- The automatic player may try each level up to 4 times. The treasure check removes the enemies and starts near each treasure.
- The levels were adjusted until the automatic player passed. That proves they can be finished, not that they are fun or fair.
- They run on a PC. Speed, heat, battery, sound and touch feel on a phone are not measured.

## 10. Known limits and risks

1. No human feedback yet on the six new levels, the boss changes or the prices.
2. Only 3 enemy types and 1 boss for 9 levels, so it may feel repetitive.
3. Levels are short.
4. Coins can be farmed by replaying levels or leaving them early.
5. Outfits are only colour changes, which may be a weak reason to collect coins.
6. No cloud save: deleting the app loses the progress.
7. No ads, analytics or crash reports. The free worlds earn nothing, so income depends on the premium worlds.
8. Only a 64-bit debug APK. A Play release still needs an AAB, a signing key, a store page and a privacy policy.
9. If children are the target group, Google Play's Families rules need checking.
10. The rights to use the AI-generated art commercially depend on the generator's terms and have not been checked.

## 11. Next steps

1. Owner makes 20 new pictures; the prompts are written.
2. Add goose, cat and bat enemies to the free levels, and hats to the shop.
3. Build Pulau Legenda (Giant Coconut Crab boss) and Gunung Membara (Lava Giant boss).
4. Connect and test real purchases.
5. Google Play release, only when the owner decides.

## 12. Questions for the reviewer

1. Do the jump values, lives and checkpoints suit a casual mobile game, including younger players?
2. Is the difficulty curve over the 9 levels sensible? What would you change first?
3. Is there enough variety, and which one or two mechanics would add the most?
4. Are the coin prices and the 50-coin extra life balanced, with about 60 to 75 loose coins per level?
5. Is "3 free worlds, 2 paid worlds, no ads" a good model, and are 3 levels per premium world enough to sell?
6. Is the ownership design safe and fair, especially when a paying player is offline?
7. Which parts of the code structure would cause trouble as the game grows?
8. What is missing before a first public release?
