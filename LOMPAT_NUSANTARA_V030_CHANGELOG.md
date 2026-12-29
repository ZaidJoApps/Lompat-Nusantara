# Lompat Nusantara 0.3.0 and 0.4.0: what changed since 0.2.0

# 0.4.0 (code 4, 29 December 2026)

## Google Play testing build
- Google Play purchases are connected (preset "Google Play Testing", `tools/build_play.ps1`, steps in `PLAY_TESTING_STEPS.md`). Not yet tried with the real Google Play.
- Fixed on the way: a product that does not exist yet blocks nothing and shows COMING SOON; a failed price list is asked for again; "already owned" can no longer leave the shop stuck; a payment finished outside the game opens when the player comes back.

- Settings: PRIVACY POLICY opens the policy page (https://sites.google.com/view/lompat-nusantara/home; the text is in `store_listing/`).

## What is paid now
- **Real money only (20 products in all):** the 6 batik and printed skins, 6 hats (caping, blangkon, sun hat, chef's hat, durian helmet, golden crown) and both mazes (Night Market, Lost Temple), besides the 2 worlds, the bundle and the 3 premium skins. They carry a PREMIUM sign. Until Google Play is connected they show COMING SOON. No coins, no goal and no edited save opens them; the maze also refuses by itself.
- **For coins:** fishing hat 400 (was 100), peci 600 (was 200). Clothes 300 / 300 / 500 / 500 / 800 / 800 / 1500 (were 80 / 80 / 150 / 150 / 250 / 250 / 500).
- The goals that gave a skin (50 stomps, Giant Durian, 27 treasures) now give 100, 100 and 200 coins.
- Who already had such a skin or hat from an earlier test version gets coins back for it, once: the old price, or for a goal skin the coins the goal gives now.
- The daily task never asks for a maze the player does not own. The +40 coins ad is only on the clothes page, never beside a real price.
- **EXIT** button in the main menu, also on the phone. All five menu buttons stand in one column.
- Test version only: one button in the shop and in the games switches between "all open" and "as players see it".

## New main menu
- Three big buttons: ADVENTURE (a new player goes straight into level 1, later the map opens there), GAMES (with the red dot of the daily task), SHOP. BACK in the games leads to where the player came from.

## Bimo stands still
- Fixed: his feet jumped sideways when he greeted (after a win, in the shop, in the unlock show, with the gem, the angklung and after a landing). All standing drawings now have the feet on the same spot, in every outfit and premium skin (`tools/plant_feet.py`).

## Challenges
- GAMES > CHALLENGES. **Boss Rush:** boss after boss with 3 hearts, each round faster, one heart back after each boss. Medals for 3, 5 and 8 bosses.
- **Boss duels:** each boss alone, three stars: beat him, lose no heart, win in time (50, 60, 70 seconds). Best time is kept.
- A boss is open once he is beaten in his own world; the two premium bosses only for owners of their world.
- **Task of the day:** one small task (nine kinds), 50 coins, a stamp; the 7th stamp pays 200 coins. Missing a day costs nothing. A red dot shows an open task.
- Two new goals: 3 bosses in one rush, 7 tasks of the day.

# 0.3.0

## New game: SELUNCUR (slides)
- First ride, Kebun Teh: Bimo surfs downhill on a palm leaf for about a minute. Jump, duck, flip, near misses, 3 treasures, three medals, best score.
- Free, from the world map. Own music and wind sound. Coins follow the same rule as the levels.
- Second ride, Gumuk Pasir (Sand Dunes): a painted wooden board, big dunes, crabs, thorn bushes, a wooden ramp up to a treasure.
- Both rides have their own painted backgrounds and objects.

## New game: Pasar Malam (night market maze)
- Bimo sneaks through a night market, finds 3 map pieces and reaches the gate. 8 villains of 3 kinds patrol with a light cone: the watchman, the thief with good ears, the fast strong man.
- They notice, run after him, search, and give up. 29 hiding places, a bamboo pop-gun with wet paper balls (makes them dizzy, but is loud), gongs to lure them away, loud puddles.
- Seen from the side (first version was from above): six different painted buildings (batik house, scaffolding, tea house, banyan tree, fruit store, drum tower), each used once. Bimo walks on their real balconies and roofs, over a rope bridge and a bamboo bridge, up painted ladders, over cart roofs and alleys. Jumping on a head makes a villain dizzy. Clothes, hats and premium skins are shown. Market people sit, cook, paint batik and sleep; lamps glow; a painted town lies behind.
- The button SLIDE on the map is now called GAMES.

## New game: Candi Hilang (Lost Temple), a giant maze on one screen
- The whole maze is always in view, nothing scrolls: a temple under the jungle, cut open, six levels, walls, 20 ladders, two holes to fall through, 8 villains, 23 hiding places, 3 map pieces. Bimo is small and has a light around him.
- The deep levels are narrower, so the thumb stick and the buttons lie on rock and never cover a room.

## Unlocking is a show
- Clothes, skins and hats: the coins fly into a chest, it shakes and bursts, a dark figure spins up and becomes Bimo in the new look (a hat falls on his head).
- Worlds: a chained golden lock rattles and breaks, the picture of the world gets its colours, Bimo jumps in.
- Real purchases also get a fanfare, fireworks and a thank-you, and only after the shop has confirmed them. A payment that was pending is celebrated when it is confirmed.
- New worlds and skins earned by playing are celebrated once, on the map or in the shop. A tap skips to the end.

## World map
- The details of a world have their own panel on the right; all five islands stay visible.

## Ads, only on request (Google's test ads)
- Violet and gold WATCH AD buttons with the prize on them: continue once when out of lives, double the coins of a finished run, +40 coins in the shop (3 a day). 12 a day in all, none before the first finished level. Closing early gives nothing. No ad ever opens by itself.
- A pretend ad on the PC, Google's test ads in the test APK: made for children, rating G, no advertising ID. No real ads yet.

## New app icon
- Bimo leaps for a coin in front of Borobudur at sunrise, with the game's name. Made for every Android icon shape; the name fits inside the round one. `python tools/make_icon.py install 6` makes it again; the other versions are in `icon_choices/`.

## Size and speed
- Pictures are stored more compactly: the game content went from 36 MB to 15.7 MB, both slides and the maze included, with no visible difference.

## Worlds and levels
- Two premium worlds with four levels each. **Pulau Legenda:** Pantai Kelapa, Desa Nelayan, Terumbu Karang, Sarang Kepiting (boss: Giant Coconut Crab). **Gunung Membara:** Kaki Gunung, Gua Lava, Punggung Abu, Kawah Membara (boss: Lava Giant). 17 levels in all, 51 hidden treasures.
- Every level has a name, in English and Indonesian.
- Level 1 of each premium world is free to try.
- 11 hidden passages: a hill wall that looks solid fades when Bimo walks into it; 5 coins inside.

## New things in the levels
- **Tides** (Pantai Kelapa, Desa Nelayan, Terumbu Karang): the water rises and falls every 15 seconds. A sound and a message come 1.6 seconds before, and a small glass at the top shows the water height. Rafts and boats ride on it; high water covers the low reef rocks, which blink first.
- **Lava geysers** (Gua Lava, Punggung Abu): bubble for 1 second, then erupt for 1 second.
- Coconuts falling from palms, each with a shadow first.
- Own pictures for the fishing village, the coral reef and the lava cave; 8 new platforms, 16 new objects, painted geysers.
- New enemies: goose, cat, bat, crab, flying fish, lava rock, fire lizard.
- Sounds for the tide and geysers; quiet sea and volcano sounds behind the music.

## Shop and goals
- 8 hats; 6 printed skins: Kawung Batik, Parang Batik, Ocean Waves (coins), Tiger Stripes, Durian King, Treasure Hunter (goals).
- 3 premium skins with their own drawings: Garuda Warrior, Golden Hero, Royal Guardian. They change only the looks and show COMING SOON until the shop is connected.
- 10 goals that pay coins or a skin, once each.

## Fair coins
- No coin is paid twice: leaving or losing pays only what is beyond the best earlier run, a finished level pays half when played again, and treasures and bosses pay their bonus only the first time. Endless boss helpers pay nothing.

## Saving and premium
- The save now holds four levels per world, goals and counters. Saves from 0.1, 0.2 and earlier 0.3.0 test versions are taken over.
- The bundle was still offered to someone who already owned the worlds: fixed. It is now offered only while neither world is owned, so nobody pays for a world twice.
- "Already owned" no longer reports success before Google Play confirms it.
- A confirmed purchase is remembered on the device (encrypted) for 30 days for playing offline; a refund clears it.
- Android backup of the save is turned on.
