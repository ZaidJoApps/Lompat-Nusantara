# Lompat Nusantara 0.3.0: test report (28 December 2026)

Everything here was tested on a Windows PC by automatic checks and by looking at screenshots. **No person has playtested this version, it has not been on a phone, and nobody has listened to the new sounds yet.** It is not claimed to be ready for sale.

1. **Features.** All parts of the V0.3.0 plan are in the game except premium skins and real payments (points 7, 8, 11).
2. **Worlds and levels.** 5 worlds, 17 levels. The automatic player finished all 17 with real key presses, each on its first try: 29 to 56 seconds of non-stop running for a normal level, 76 to 108 seconds for a boss level. How long people need is not measured. All 51 treasures can be reached; all 11 hidden passages can be entered and left.
3. **Bosses.** Giant Durian (4 hits), Coconut Crab (4), Lava Giant (5): all beaten by the automatic player.
4. **Enemies.** 10 kinds, all met in the level runs.
5. **Mechanics.** Tides, rafts, reefs under high water, geysers, falling coconuts, crumbling and sleeping platforms, springs: used in the level runs.
6. **Skins.** 8 outfits, 6 printed skins, 8 hats. Each printed skin was looked at in 12 drawings of Bimo. Buying, wearing, saving and goal rewards: checked.
7. **Premium access.** Locked levels refuse to open from the map, by a direct call, by opening the level scene, and with an edited save file. Only level 1 is a free try. Hand-written purchase receipts open nothing. This protection is inside the app only; a determined cheater can only be stopped by checking purchases on a server.
8. **Billing.** The code for Google Play is written, but **not switched on and never tested with Google Play**. Buying, cancelling, pending, errors, refunds, restoring and offline ownership were tested with a pretend shop in the tests. In the game the worlds show COMING SOON and no price. Premium skins (Garuda first) wait for their art and are not shown.
9. **Android build.** No APK or AAB was made of this version, as asked. `builds/` still holds 0.2.0. The backup setting is on in the export preset, but backup has not been tried on a device.
10. **Performance.** On this PC the usual frame takes about 1 ms, 99 % of frames under 4 ms, the longest 24 ms; up to 82 draw calls and 71 MB of pictures. Phones are not measured.
11. **Remaining issues.** Desa Nelayan, Terumbu Karang and Gua Lava use the general picture of their world until the new art arrives; geysers are drawn by code until then. Difficulty is only judged by the automatic player. In the premium levels it was hit 2 to 10 times and lost up to 2 lives, so they may be hard for children.
12. **Blockers for selling.** Billing not connected, no Play Console products, no phone test, no playtest with people.
13. **What the owner does next.** Make the pictures from `LOMPAT_NUSANTARA_ASSET_PROMPTS.md`; let two or three people play; later create the products in Play Console and decide the prices.
14. **Real device and human testing.** None for 0.3.0. (The owner tested 0.2.0.)

Save migration was checked with sample saves from version 1 and from the earlier 0.3.0 format. Texts exist in both languages for every message. The checks printed no errors or warnings.

Run them again: `bash tests/run.sh <Godot.exe>` (about 80 seconds); speed: `res://tests/speed.tscn`.
