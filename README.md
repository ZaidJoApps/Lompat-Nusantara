# Lompat Nusantara

A 2D side-scrolling jump-and-run about Bimo, who follows a stolen magic gem through the worlds of Nusantara.
Godot 4.7.2, GDScript, landscape, Android and PC, playable offline.

## Open and run
1. Open Godot 4.7 or newer, **Import**, choose `project.godot` in this folder.
2. Press **F5** (main scene: `scenes/main.tscn`).

From PowerShell: `& "<path to Godot.exe>" --path "G:\Godot-Proj\LompatNusantara"`
Add `-- --touch` to see the phone buttons on a PC.

## Keyboard
| Key | Action |
|---|---|
| Left / A, Right / D | run |
| Space (also Up / W) | jump, hold for a higher jump |
| E | play the angklung: scares enemies, wakes sleeping bamboo platforms |
| Down / S | duck (slides only); in the air: dive |
| Escape | pause |

## Phone
Left and right arrows under the left thumb, JUMP and the angklung under the right thumb. Buttons can be held, several
fingers work together, and the layout follows the screen size and the camera cut-out.
In the slides the whole left half = duck, the whole right half = jump (keep holding in the air = flip).

## Slides
GAMES. `ride_data.gd` holds the tracks as pieces, `ride_track.gd` the hill, `ride_rider.gd` the movement, `ride.gd` the game,
`ride_ground.gd` and `ride_backdrop.gd` the drawing, `ride_hud.gd`, `ride_touch.gd`, `ride_menu.gd` the screens. Design of the slides and the maze: `DESIGN_RIDE_AND_RUSH.md`.

## Night market maze
GAMES > Night Market, seen from the side. Arrows or WASD run and climb ladders, Space jumps, Down hides (or drops through a thin floor), E pops the bamboo pop-gun; on a phone a thumb stick, JUMP, POP and HIDE.
`maze_data.gd` holds the map, `maze_map.gd` floors, ladders, ways and sight, `maze_villain.gd` what a villain sees and does, `maze_player.gd` climbing, `maze.gd` the game,
`maze_scene.gd` and `maze_sky.gd` the drawing, `maze_hud.gd` and `maze_touch.gd` the screen. The buildings, things and people are cut by `tools/prepare_market.py`; floors are measured on the pictures (`HOUSE` in `maze_data.gd`), so change them together.
`candi` in `maze_data.gd` is the one-screen maze: rows, walls and holes instead of buildings, drawn by `maze_temple.gd`.

## Challenges
GAMES > CHALLENGES. `arena.gd` decides who may be fought and holds the numbers, `boss_arena.gd` is a level with only the boss (rush or duel), `arena_hud.gd` its screen,
`daily.gd` the task of the day (`Daily.note()` is called where things happen), `challenge_menu.gd` the page. `tests/arena_bot.tscn` lets the automatic player fight.

## Survival Rush and Time Attack
GAMES opens `games_menu.gd`, a card for each kind of game. Both new games are `level.gd` with other rules.
Survival Rush: `survival_data.gd` holds the places, medals, pieces of road and the durian's speed; `survival.gd` lays the road while Bimo runs and moves the durian (`survival_hud.gd`, `survival_menu.gd`). A new piece must start and end on flat floor h 0; `tests/survival1..3_check` run over every piece in every place (`--long` = 8 real runs, with the metres). Picture and sound: `tools/prepare_run.py`.
Time Attack: `time_attack.gd` holds the gold times and what is open, `time_run.gd` the clock, `time_hud.gd` and `time_menu.gd` the screens. Tests: `games_check`, pictures `games_shots`.

## Ads
`ads.gd` holds every rule; `Ads.button()` is the only way to an ad and returns null when none is allowed. `pretend_ad.gd` stands in on the PC, `google_ad.gd` brings Google's test ads in a debug APK (`addons/AdmobPlugin`, `addons/family_ads` removes the advertising-ID permissions). See ADS_PLAN.md.

## Unlock show
`unlock_show.gd` celebrates what is unlocked; it never unlocks anything itself. `Save.data.seen` and `waiting` remember what was shown and which payments are still pending. In a test build the premium cards have a button to look at it.

## Project structure
| Folder | Content |
|---|---|
| `scenes/` | `main.tscn` (start), `level.tscn` (every level) |
| `scripts/` | `game.gd` pages, `level_data.gd` the seventeen levels as data, `level.gd` builds and runs one, `player.gd`, `enemy.gd`, `boss.gd`, `hud.gd`, `goals.gd` (achievements), `touch_controls.gd`, `main_menu.gd`, `world_map.gd`, `ui_kit.gd` look of the buttons, `save.gd`, `outfits.gd` and `shop.gd`, `loc.gd` Indonesian and English text, `sfx.gd` |
| `scripts/world_unlock_manager.gd` | the only place that decides which world may be entered |
| `scripts/billing/` | shop interface: `billing_provider.gd` (no shop), `google_play_provider.gd` and `tester_provider.gd` (test builds only) |
| `assets/` | finished pictures and sound |
| `art_source/`, `tools/` | the original pictures and the Python tools that cut them and make the sounds (not in the build) |
| `tests/` | automatic checks (not in the build) |

A new level is one more entry in `level_data.gd` plus its `levels` count in `world_unlock_manager.gd`.

## Checks
`bash tests/run.sh <path to Godot.exe>` plays all seventeen levels with an automatic player, climbs to all 51 treasures, walks into the 11 hidden passages,
rides the slide with five different riders, clicks every button, tries the touch buttons with two fingers and tests saving and the premium locks. The checks never
touch the player's save.

## Android export
The export uses Gradle. The folder `android/` (Godot's build template, *Project > Install Android Build Template*) is not in git.

1. Install the Android export templates of the same Godot version, a JDK 17 and the Android SDK; set both paths in *Editor Settings > Export > Android*.
2. *Project > Export > Android Debug > Export Project* makes a test APK in `builds/`.
3. Google Play needs an **AAB**: install the Android build template, turn on *Use Gradle Build*, choose AAB, and sign with your own upload key. Never put the key or its password in this folder.
   *User Data Backup > Allow* is on: Android keeps the save (coins, progress) with the player's Google backup.
4. Raise `version/code` for every upload. The package name `com.zlaystudio.lompatnusantara` can no longer change after the first upload, so decide on it before that.

## Google Play Billing
**Connected, but not yet tested with the real Google Play.** The preset *Google Play Testing* builds a release AAB with billing and Google's test ads; `tools/build_play.ps1` signs it with the owner's key. All steps: `PLAY_TESTING_STEPS.md`.
A product that does not exist in Play Console shows COMING SOON; without internet the button says SHOP OFFLINE.
The export preset *Android Debug* has the feature `premium_test`: in such a debug build both worlds are open for testing, with a
"TEST VERSION" note and no payment. Never give this feature to a release preset (a release build ignores it anyway).
Ready in the code: the shop interface, price and purchase states, restore, and the lock. A world opens only after a verified
answer from the shop; nothing about ownership is written to the save file. The shop's last confirmed answer is kept for 30 days in
`user://receipts.dat` (encrypted, bound to the device), so a buyer can start without internet; a refund clears it.
Level 1 of both premium worlds can be tried for free. The bundle is offered only while neither world is owned.

Still needed for real sales:
1. The plugin is switched on (done).
2. Create these one-time products in Play Console:

| Product ID | Opens |
|---|---|
| `lompat_pulau_legenda` | Pulau Legenda |
| `lompat_gunung_membara` | Gunung Membara |
| `lompat_nusantara_full_bundle` | both worlds (no skins, hats or mazes) |
| `lompat_skin_garuda` | Garuda Warrior |
| `lompat_skin_golden` | Golden Hero |
| `lompat_skin_guardian` | Royal Guardian |
| `lompat_skin_kawung` | Kawung Batik |
| `lompat_skin_parang` | Parang Batik |
| `lompat_skin_ombak` | Ocean Waves |
| `lompat_skin_harimau` | Tiger Stripes |
| `lompat_skin_rajadurian` | Durian King |
| `lompat_skin_pemburu` | Treasure Hunter |
| `lompat_hat_caping` | Farmer's Hat |
| `lompat_hat_blangkon` | Blangkon |
| `lompat_hat_pantai` | Sun Hat |
| `lompat_hat_koki` | Chef's Hat |
| `lompat_hat_helm` | Durian Helmet |
| `lompat_hat_mahkota` | Golden Crown |
| `lompat_maze_malam` | Night Market (maze) |
| `lompat_maze_candi` | Lost Temple (maze) |

3. Upload to internal testing and test buying, cancelling, a pending payment, restoring and a refund with a licence-test account.
4. For stronger protection, check purchase tokens on your own server.

## Features
- 3 free worlds with 3 levels each: Kampung Ceria, Pasar Misterius, Hutan Durian (level 3 ends with the Giant Durian, four hits)
- 2 premium worlds with 4 levels each, level 1 free to try: Pulau Legenda (boss: Giant Coconut Crab, four hits) and Gunung Membara (boss: Lava Giant, five hits)
- Running, high and low jumps, forgiving jump timing, stomping, hearts, lives, checkpoints
- Sambal Rush, Bamboo Jump, angklung power
- Chickens, monkeys, rolling durians and lava rocks, charging geese, pouncing cats, diving bats, crabs, flying fish, fire-spitting lizards
- Spikes, water and lava, moving and sleeping platforms, bouncy mushrooms, falling platforms, durians and coconuts dropping from trees
- Tides (rafts ride on the water, high water covers low reefs), lava geysers, hidden passages in hills
- 3 hidden treasures per level, coins kept after a game over, saved progress; no coin is paid twice, a replay pays half
- 12 goals (achievements) for coins
- Shop: 7 outfits (300 to 1500 coins) and 2 hats (400 and 600 coins) for coins; 6 batik and printed skins, 6 hats and 3 premium skins for real money only, for looks only, sold only through a real shop
- 2 slides, free; 2 mazes (Night Market, Lost Temple), sold only through a real shop
- World map with five islands (always all visible) and a details panel with the level picker, pause, settings (music, sounds, language), result and game over screens
- Original music and sounds, Indonesian and English

## Known limitations
- Worlds 4 and 5 can only be played in a test build until Google Play Billing is connected.
- Buying, restoring and starting offline after a purchase were only tested with a pretend shop, not with Google Play.
- Everything sold for real money (skins, six hats, both mazes) shows COMING SOON until Google Play Billing is connected.
- Billing is connected in the *Google Play Testing* build, not yet tried with the real Google Play.
- Difficulty was measured with an automatic player, not with people.
