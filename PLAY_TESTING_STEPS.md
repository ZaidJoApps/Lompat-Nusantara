# Lompat Nusantara: internal testing on Google Play

Package name: `com.zlaystudio.lompatnusantara` (can never change after the first upload).

## 1. Build the file (your key, your password)
Open PowerShell and run:

    powershell -ExecutionPolicy Bypass -File G:\Godot-Proj\LompatNusantara\tools\build_play.ps1

- The first time it makes your upload key: `G:\Godot-Proj\keys\lompat-nusantara-upload.keystore`. You choose the password.
- **Keep a copy of the key file and the password in a safe place.** Never put them in the project or send them to anyone.
- The finished file is in `builds\`, its name ends with `-play.aab`.

## 2. Create the app in Play Console
Create app: name Lompat Nusantara, type Game, Free. (Free = the game costs nothing; things inside can still be sold.)

## 3. Upload to internal testing
Testing > Internal testing: create a release, upload the `.aab`, save and publish. Add your testers' Google addresses to an email list and send them the link.
The products in step 4 can only be made after this first upload, because the file tells Google that the game sells things.

## 4. Create the 20 products
You need a payments profile (merchant account) in Play Console first. Then: Monetize > one-time products. Copy the ID exactly. You decide the prices. Set each product to **active**.
You can start with a few: a product that does not exist yet shows COMING SOON in the game, the others can already be bought.

| | Product ID | Name | Description |
|---|---|---|---|
| 1 | `lompat_pulau_legenda` | Pulau Legenda | World 4 with 4 levels |
| 2 | `lompat_gunung_membara` | Gunung Membara | World 5 with 4 levels |
| 3 | `lompat_nusantara_full_bundle` | All Worlds | World 4 and world 5 together |
| 4 | `lompat_maze_malam` | Night Market | Maze game |
| 5 | `lompat_maze_candi` | Lost Temple | Maze game |
| 6 | `lompat_skin_garuda` | Garuda Warrior | Skin for Bimo |
| 7 | `lompat_skin_golden` | Golden Hero | Skin for Bimo |
| 8 | `lompat_skin_guardian` | Royal Guardian | Skin for Bimo |
| 9 | `lompat_skin_kawung` | Kawung Batik | Skin for Bimo |
| 10 | `lompat_skin_parang` | Parang Batik | Skin for Bimo |
| 11 | `lompat_skin_ombak` | Ocean Waves | Skin for Bimo |
| 12 | `lompat_skin_harimau` | Tiger Stripes | Skin for Bimo |
| 13 | `lompat_skin_rajadurian` | Durian King | Skin for Bimo |
| 14 | `lompat_skin_pemburu` | Treasure Hunter | Skin for Bimo |
| 15 | `lompat_hat_caping` | Farmer's Hat | Hat for Bimo |
| 16 | `lompat_hat_blangkon` | Blangkon | Hat for Bimo |
| 17 | `lompat_hat_pantai` | Sun Hat | Hat for Bimo |
| 18 | `lompat_hat_koki` | Chef's Hat | Hat for Bimo |
| 19 | `lompat_hat_helm` | Durian Helmet | Hat for Bimo |
| 20 | `lompat_hat_mahkota` | Golden Crown | Hat for Bimo |

A product ID can never be used again after it was deleted.

## 5. Test without paying
- Play Console > Settings > **License testing**: add the same Google addresses. These people see "test card" and pay nothing.
- **Testers who are not on that list pay real money.**
- First remove the old test APK from the phone (it has another signature), then install through the link of the internal test.

Please try:
1. Fresh start: 3 worlds and 2 slides free; both mazes, world 4 and 5 (from level 2), the batik skins and 6 hats show a price.
2. Buy one hat with the test card that always approves: it opens with the animation.
3. Buy with the card that always declines, and cancel once: nothing opens.
4. Close the game, switch the internet off, start again: the hat is still there.
5. Remove the game, install again: it comes back by itself (or with RESTORE PURCHASES in the shop, PREMIUM page).
6. Refund an order in Play Console (Orders) with "remove entitlement": after the next start with internet it is closed again.

If prices do not show right after creating the products, wait a few hours and start the game again: new products can take some time to appear.

## Later, for closed testing
Privacy policy: https://sites.google.com/view/lompat-nusantara/home (online; also in the game's settings). Still open: store texts and pictures, and the questions about age, ads and data. Every new upload needs a higher version code.
