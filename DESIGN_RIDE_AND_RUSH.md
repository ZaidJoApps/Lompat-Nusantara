# Two new games: SELUNCUR and MAZE RUSH

## A. SELUNCUR NUSANTARA (being built)
**One sentence:** Bimo surfs downhill on a palm-leaf sled: jump, duck, flip, dodge.

**View:** from the side, not steering left and right. The owner asked for hills up and down, jumps and things to avoid;
from the side the hills can be seen and felt, and all of Bimo's clothes, hats and skins already work.

**Controls (two thumbs, no more buttons):**
| | on the ground | in the air |
|---|---|---|
| right half of the screen / Space | jump | keep holding = flip |
| left half of the screen / Down | duck, faster downhill | dive down faster |

**Loop:** pick a ride, 60-80 seconds downhill, points for coins, flips, near misses, clean landings, 3 treasures, medal, coins, better score next time.

**Fair:** always the same track (nothing random), every obstacle visible at least a second before, 3 hearts, a fall into a gap costs one heart and goes on behind it, flips are never needed.

**Medals:** bronze = arrive, silver and gold = points. **Coins** follow the same rule as the levels: no coin is paid twice, a replay pays half.

**Rides:** 1 Kebun Teh (tea hills, first), 2 Gumuk Pasir (sand dunes, wooden board), 3 Lereng Abu (volcano, belongs to Gunung Membara).
GPT's rice terraces, coast and bamboo trail fit later; each needs one background and about 8 objects.

**Building blocks:** rock, tea basket, goose, low bamboo bar (duck), log, stream or gap, ramp, mushroom, sambal boost, heart, coin rows and arcs, treasure on a high line.

**Performance risks:** long track (ground is cut in pieces, only visible ones are drawn), many coins (only those near are touched), no physics bodies at all.

## B. MAZE RUSH (Pasar Malam is built as a side view with floors and ladders: 6,400 pixels wide, six buildings used once each, 8 villains, 29 hiding places)
**One sentence:** Bimo sneaks through a night market, finds 3 things and reaches the gate while villains patrol.

**The "gun":** a *pletokan*, the bamboo pop-gun Indonesian children make, that shoots wet paper balls. It makes a villain dizzy for 3 seconds, holds 5 shots, and is loud: others come to look. No real weapons: the game stays suitable for children.

**View:** from the side (the first version from above was dropped). Thumb stick left; JUMP, POP and HIDE right.

**Villains:** night guard (fixed round), curious one (follows noise), chaser (runs after Bimo, then searches where he saw him last).
**States, shown over the head and by colour of the light cone:** calm (white) -> what was that? (yellow, ?) -> alarm (red, !) -> searching (yellow, ...) -> calm.
Seeing: a cone of 5 tiles, blocked by walls; it takes 0.6 s to be noticed (a ring fills), so a mistake can be corrected.

**Hiding:** under a stall cloth, in a barrel, behind laundry. Works only if no villain sees Bimo go in.

**Fair:** nobody starts within 8 tiles of Bimo, always two ways to every goal, villains never stand on the gate, light stays bright enough.

**Maps:** Pasar Malam (built), Candi Hilang (built: a giant maze on one screen without scrolling), Kampung Labirin, Museum Rahasia. The harbour store house can come later.
**First version, as built:** Pasar Malam, 3 map pieces, 8 villains, 29 hiding places, time limit 4:20.
**Performance risks:** at most 8 villains, path search over the ladders only when the goal changes, sight checked 10 times a second.

## Left out of GPT's proposal for now
Steering left and right, trails for sale, switches in an order, carrying a fragile thing. More rules, not more fun in a first version.
