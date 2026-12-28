# Lompat Nusantara 0.3.0: test report (28 December 2026)

Everything here was tested on a Windows PC by automatic checks and by looking at screenshots. **No person has playtested this version, it has not been on a phone, and nobody has listened to the new sounds yet.** It is not claimed to be ready for sale.

1. **Features.** All parts of the V0.3.0 plan are in the game except real payments (point 8).
2. **Worlds and levels.** 5 worlds, 17 levels. The automatic player finished all 17 with real key presses, each on its first try: 29 to 56 seconds of non-stop running for a normal level, 76 to 108 seconds for a boss level. How long people need is not measured. All 51 treasures can be reached; all 11 hidden passages can be entered and left.
3. **Bosses.** Giant Durian (4 hits), Coconut Crab (4), Lava Giant (5): all beaten by the automatic player.
4. **Enemies.** 10 kinds, all met in the level runs.
5. **Mechanics.** Tides, rafts, reefs under high water, geysers, falling coconuts, crumbling and sleeping platforms, springs: used in the level runs.
6. **Skins.** 8 outfits, 6 printed skins, 8 hats. Each printed skin was looked at in 12 drawings of Bimo. Buying, wearing, saving and goal rewards: checked. The 3 premium skins were looked at in 12 drawings each, in the game. Tested with a pretend shop: a skin can only be worn after a confirmed purchase, not with an edited save, and goes away after a refund.
7. **Premium access.** Locked levels refuse to open from the map, by a direct call, by opening the level scene, and with an edited save file. Only level 1 is a free try. Hand-written purchase receipts open nothing. This protection is inside the app only; a determined cheater can only be stopped by checking purchases on a server.
8. **Billing.** The code for Google Play is written, but **not switched on and never tested with Google Play**. Buying, cancelling, pending, errors, refunds, restoring and offline ownership were tested with a pretend shop in the tests. In the game the worlds and premium skins show COMING SOON and no price.
9. **Android build.** No APK or AAB was made of this version, as asked. `builds/` still holds 0.2.0. The backup setting is on in the export preset, but backup has not been tried on a device.
10. **Performance.** Measured alone on this PC: in all 17 levels a frame usually takes about 1 ms, the longest 14 ms, none over 16 ms (the limit for 60 a second); up to 58 draw calls, 71 MB of pictures. Both slides: usually 2 ms, longest 8 ms, up to 92 draw calls. Opening a level takes about 0.1 s behind the fade. Phones are not measured. The maze: usually 1.4 ms, longest 7 ms, up to 78 draw calls. Content size 15.7 MB (before 36 MB); an APK would be about 44 MB, calculated, because the engine alone is 28 MB.
    **Maze (side view):** every floor has at least two ways; every ladder, person and thing stands on a real floor and apart from the others (checked by the test). Tested with real keys: jumping, ladders, dropping through floors, cart roofs, alleys, both bridges, sight, chasing up ladders, hiding, paper balls, jumping on heads, noise, gate. A test player that hides and shoots escapes in 72 seconds with 2 hearts left; one that never looks out is caught. No person has played it yet.
    **Lost Temple (one screen):** every room is on the screen, under the top line and beside the touch buttons at 1280 x 720; no ladder ends in a wall; nobody gets stuck in a floor; walls stop sight. A careful test player escapes in 52 seconds with 2 hearts left, a careless one is caught. Usually 3.4 ms a frame, up to 331 draw calls: more than the other games, so look at it first on a weak phone. In some runs Windows held the test window at 60 pictures a second; those runs are not counted.
    **Unlock show:** opened by real clicks for clothes, a hat and a new world, skipped by a tap, closed. With a pretend shop: nothing is celebrated for a cancelled, failed or unconfirmed purchase; a pending one is celebrated once it is confirmed. Not tried with real Google Play.
    **Slides:** four test riders reach the gate on both rides: 0 to 1 hits in the tea hills, 0 to 3 hits on the sand dunes (3 only for the rider who reacts late). Doing nothing loses. Every gap, coin and treasure can be reached. No person has played them yet.
11. **Remaining issues.** Difficulty is only judged by the automatic player. In the premium levels it was hit 2 to 10 times and lost up to 2 lives, so they may be hard for children.
12. **Blockers for selling.** Billing not connected, no Play Console products, no phone test, no playtest with people.
13. **What the owner does next.** Let two or three people play; later create the six products in Play Console and decide the prices.
14. **Real device and human testing.** None for 0.3.0. (The owner tested 0.2.0.)

Save migration was checked with sample saves from version 1 and from the earlier 0.3.0 format. Texts exist in both languages for every message. The checks printed no errors or warnings.

Run them again: `bash tests/run.sh <Godot.exe>` (about 80 seconds); speed: `res://tests/speed.tscn`.
