# Owner to-do

What the app still needs from you, what I chose where the build document left a choice, and
what is not measured yet.

## You provide

| Item | Where it goes | Until then |
|------|---------------|------------|
| Final app name | `Core/AppConfig.swift` (`appName`) and `project.yml` (`CFBundleDisplayName`) | "Names of Jesus" |
| Bundle identifier | `Core/AppConfig.swift` and `project.yml` | `com.geni.namesofjesus` |
| Product identifier and price of the full version | Identifier in `Core/AppConfig.swift`; price in App Store Connect | `com.geni.namesofjesus.full`; the app shows only the price the store returns |
| Support email | `Core/AppConfig.swift` (`supportEmail`) | The pages show `[support email]`; "Write to us" does nothing |
| Web address of the privacy policy | `Core/AppConfig.swift` (`privacyPolicyURL`) | Only the in-app Privacy page |
| Real sound clips | `Resources/audio/`, with `tools/make_audio` | Placeholder clips made at build time |
| Music tracks | `Resources/audio/music/` with `music.json` | "App music" is hidden and a new user starts with Silence |
| App icon approval | `scripts/make_icon.py` draws it | The icon of section 7 |
| Apple developer account and signing | GitHub secrets for a TestFlight workflow (not set up yet) | Unsigned builds, installed with SideStore |

## Words with no Amharic yet (TODO-AM)

| Key | English | Where |
|-----|---------|-------|
| `remove` | Remove | The spoken label (VoiceOver) of the button that removes your own music file |

## Choices I made where the document was open

- **A richer look, chosen by you from the previews.** The build document asks for a plain, still look. You found it boring and chose this one instead: a deep blue night with soft moving lights (blue, sky blue, violet), ribbons of light across the top, twinkling stars, rising gold sparks and a shooting star; a gold ball in a glass ring as the Play button; cards like thick glass with a thin edge of light that travels round them; and a player whose light answers the sound (the name glows and swells with the voice, a ring of light opens and stars fly out when a name or its meaning is spoken, a softer ring opens on each repeat). The Night colours are no longer the document's (`#0E1424` to `#1A2238`, gold `#E2B866`). Night is the theme a new install starts with (the document said: follow the phone); Dawn and "Same as phone" are still in Settings. With the phone's Reduce Motion setting on, the light stands still and nothing flies.
- **Dawn gold.** `#A9772B` reaches only 3.2 to 1 as text on the Dawn background. I use `#8A5F1E`, which keeps 4.5 to 1. Every other colour pair passes as written.
- **"Same" comparisons ignore capital letters.** In "My language only", a short line counts as already spoken when it matches an earlier one ignoring capitals. This is the reading that gives the document's 522 English names.
- **A name needs all its clips.** With "The original, then the meaning", a name whose meaning clip is missing is left out of play, the same as one whose name clip is missing.
- **Favorites in the free version** play only the names of the three free categories. Any single name can still be played from its own page.
- **Category title.** The bell sounds first and the spoken title follows about a second later.
- **Tap counting.** The bell sounds, the app waits for your tap, then the next bell sounds. If the app leaves the screen, it times the remaining repeats itself.
- **Timer.** The minutes count prayer time, not time spent paused.
- **Name of the day.** "Names that have sound" means the name's original clip is in the app.
- **Headings in the More tab** reuse existing words (Pray, Music, Names, Daily reminder, Appearance, Open all the names, About this app), so no new Amharic was needed.
- **Supported iOS.** iOS 26 and later (the current version and the one before it, as of December 2026).
- **Chinese font.** Noto Serif SC is cut down to the letters the names use, to keep the app small.

## Checked, and not yet checked

Checked on GitHub's iPhone simulator: the app builds; the logic, sound engine and letter tests pass;
the screen tests pass (first launch, play and pause, language change, the full version page).

Not yet checked, because they need a real iPhone or Apple's store:

- Sound with the screen locked for a full category, phone calls, and pulling out headphones (tests 11 and 12).
- The daily reminder arriving at the chosen time (test 18).
- Buying and restoring the full version (test 17). The product must first exist in App Store Connect, so the full version cannot be bought in a SideStore build.
- VoiceOver, by a person listening (test 19). Every control has a spoken label; nobody has listened to them yet.
- The TestFlight workflow. It is adapted from Kinbir's and needs your paid Apple developer account and its secrets.
- The `general` voice provider is empty, as the document asks. The Kinbir provider for Amharic and Ge'ez is written but has not been run, because it uses your Kinbir credits.

## Numbers to measure (section 21)

1. Download size: the build with placeholder sound is 34 MB (unsigned .ipa). The real size depends on the real clips and the music.
2. Length of Play all for the verified names at count 3 and Normal pace, and with Listen only: needs the real clips, because each repeat slot is timed from its clip.
3. Cold start on the oldest supported iPhone: needs a real iPhone.
4. Battery used by one hour of prayer with the screen locked: needs a real iPhone.
5. Names with sound and names still waiting, for each voice: no real clips yet, so all 615 names are waiting. Run `python3 tools/make_audio/make_audio.py check --fast` after adding clips.

## Before the app goes public (section 22)

These need people.

- A specialist proofreads the original spellings. Some names from Arde'et and the Prayer of Peter carry a "(?)".
- A native speaker checks the `say_it` guides. About 390 were made by rule and carry no stress marks.
- A deacon or priest listens to the Ge'ez clips.
- Greek: choose school pronunciation or modern Greek, then bring the guides or the recordings into line.
- You proofread the Amharic screen words, the About page and the privacy text.
- The Bible summaries on the About page are read against a Bible, verse by verse.
- The music is owned or licensed by you.
- 213 names start with an English stand-in reading. Replace each when a person has recorded it (`make_audio.py import`).
- Check the app against the current App Review Guidelines before sending: 1.1, 2.3, 3.1.1 and 5.1.1.
