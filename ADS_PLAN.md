# Lompat Nusantara: ads plan (28 December 2026)

Status: STEPS 1 AND 2 BUILT (28 December). The rules are tested by `tests/ads_check`; Google's TEST ads are in the test APK and the owner saw them work on the phone. No real ad number is in the project; a release build has no ads until step 3. Choice of the owner: A, child-safe ads for everybody. The owner wants more income from ads, but only ads the player asks for.

## The promise
- An ad starts ONLY after the player taps a violet and gold WATCH AD button. No banners, no ads between levels, none at the start.
- The button says exactly what the player gets. The normal way on is always there, just as large, without waiting.
- Nothing needs an ad: every level, world and coin item can be reached without one.
- No ad ready or no internet = no button. Never an error or an empty window.
- Closing an ad early gives no reward and no punishment.

## Where (first version: three places)
| Place | Offer | Limit |
|---|---|---|
| Out of lives (level), out of hearts (slide, maze) | CONTINUE with 1 life from the last flag (level), 1 heart behind the gap (slide) or from the entrance with the map pieces kept (maze) | once per run |
| End of a level, slide or maze | DOUBLE the coins just earned | once per finished run, from 10 coins |
| Shop | +40 coins | 3 times a day |

- Why these: they help at the moment the player wants something. A level brings about 35 to 55 coins, clothes cost 300 to 1500, so +40 helps but does not replace playing.
- No offers before the first level has been finished, and never during play, in the settings, on the map or beside a real-money button.
- At most 12 ads a day in all.
- A continued slide or maze can still win bronze or silver, but not gold, so gold cannot be bought with an ad.
- Coins doubled by an ad do not count for the coin goals.

## Later, if players like it
- Try a premium skin for one level. It gives nothing for good and may help sell the skin. A trial must never write ownership.
- A free chest once a day; an ad opens a second one.

## Children: the most important decision
Bimo looks made for children as well as adults, and Google decides by what it sees, not only by what we say. Ads that can reach children must follow Google's Families rules.
- **A. Child-safe ads for everybody (recommended).** Every request is marked child-directed, content rating G, no personalised ads, no advertising ID. No question about age is needed in the game. These ads usually pay less.
- **B. Ask for the age first.** A neutral age question at the first start; adults get normal ads, children get child-safe ones. May pay more, but adds a screen and more ways to break a rule.
- **C. Say the game is only for 13 and older.** Not recommended: with this look Google may refuse it.
- Under Google's rules a rewarded ad for children must be closeable after 5 seconds. To check in AdMob before release.
- To check again in the current Google rules before release: that A really needs no age question, and that the ad SDK version we use is on Google's Families list.

## How it will be built
- `scripts/ads.gd` (one autoload) holds every rule, limit and daily counter. Screens only ask "is an offer allowed?" and get "reward earned" back.
- Three sources: a pretend ad on the PC and in the tests, Google TEST ads in the test APK, real ads only in the release build. The reward comes only from Google's "reward earned" message.
- Ad plugin: the same free one as in Jakarta Kacau (godot-admob 7.0, copied; that project is not changed). It already has the switches for child-directed, rating G and no personalised ads.
- The Android build changes to a Gradle build, so the APK gets larger. How much is measured in stage 2.
- Continue needs new code: back to the checkpoint with 1 life, coins and treasures kept, nothing paid twice.
- The game and its music pause during an ad and come back correctly, also when the phone is locked.
- All texts in English and Indonesian.

## Steps
1. **Rules and buttons on the PC** with a pretend ad: three places, all limits, tests. No Google yet.
2. **Google TEST ads in a test APK.** The owner tries every place on the phone: online, offline, closed early, phone locked.
3. **Real ads, only when the owner says so**, together with the Google Play release.

## What tests must prove
- No ad ever opens without a tap. No button without a loaded ad.
- The reward comes once: not for closing early, not twice for double taps, not after a failed ad.
- Daily limits survive a restart and a new day; a clock set back gives nothing extra.
- Continue: once per run, coins never paid twice, a boss fight can go on.
- Test builds never contain the real ad number.

## What the owner needs, only for step 3
- In the AdMob account: add Lompat Nusantara as a NEW app and make one rewarded ad unit. Do not reuse the Jakarta Kacau numbers.
- A privacy policy page. In Play Console: "contains ads", target age, data safety.
- Never tap real ads on your own phone; Google can block the account.

## Income
Not predictable before there are players. It depends on how many people play, how many tap WATCH AD, the country and the kind of ads. After release, look at: ads per player per day, which place is used most, and whether players come back.

## Sources
- https://support.google.com/googleplay/android-developer/answer/9893335 (Families policies)
- https://support.google.com/googleplay/android-developer/answer/9900633 (certified ad SDKs)
- https://support.google.com/admob/answer/6223431 (AdMob and Families)
- https://developers.google.com/admob/android/targeting (child-directed settings)
