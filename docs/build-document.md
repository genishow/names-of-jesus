# Names of Jesus prayer app: full build document

Version 6 of this document, 11 December 2026. Hand this file and the data file `names-of-jesus-v10.csv` to your coder. The two files together hold everything needed to build the app from start to finish.

## 0. For the coder: how to use this document

- Build a finished iPhone app from this document and the data file. Follow the build order in section 19.
- Everything the app shows is given here: the names, the screen words in two languages, the About page, the design and the rules. Do not invent names, meanings, Bible text or Amharic text.
- If a screen needs a word that is missing here, write the English, mark the Amharic as `TODO-AM`, and list it in a file named `OWNER-TODO.md` in the project.
- Where this document says "the owner provides", build the app so that it runs without that item, and list the item in `OWNER-TODO.md`.
- Use the current stable Xcode and Swift. Before using a system feature or sending the app to Apple, read Apple's current documentation and the current App Review Guidelines. Do not rely on memory for platform rules.
- No third-party code libraries, no analytics kit, no advertising, no account system and no server. The app is fully offline.
- When a rule here is unclear, choose the calmer and simpler option and note the choice in `OWNER-TODO.md`.

## 1. The product

An audio prayer app for meditation and prayer. A person presses Play and hears the names of Jesus Christ one after another, each in the language of the old book it comes from. After each name there is time to repeat it. Then the meaning is spoken in the person's own language, English or Amharic.

Six principles guide every choice:

1. **One tap to pray.** The first screen has one large Play button. Nothing else is required.
2. **The name is the focus.** One name fills the screen. Everything else is small and quiet.
3. **Calm and beautiful.** The app feels like a quiet chapel at dawn. See section 7.
4. **Every name shows its book.** Every name is in the app, and each one carries its source and a badge inside its own page: "Verified source" for names confirmed in old public books, "Old book source" for the rest.
5. **Private and offline.** Everything works without internet and stays on the phone.
6. **A warm, positive voice.** The screens carry no warnings and no disclaimers. The app makes no promises of its own about results. When it speaks about what his name does, it points to the Bible with the verse, using the fixed text in section 12. Use the words "for meditation and prayer" for the app's purpose.

## 2. What the owner provides

Build so that the app runs before any of these arrive.

| Item | Until it arrives |
| --- | --- |
| App name and bundle identifier | Use the working name "Names of Jesus" and a placeholder identifier. Keep both in one settings file. |
| Sound clips for the names and meanings (section 9) | Use the placeholder clips made by the audio tool. |
| Background music tracks (section 8) | The "App music" choice is hidden and the default is Silence. |
| Price of the full version | Set by the owner in App Store Connect. The app only shows the price that the store returns. |
| Support email and the web address of the privacy policy | Show `[support email]` and keep the in-app privacy page. |
| App icon approval | Use the icon described in section 7. |
| Apple developer account and signing | Use automatic signing with the owner's team when she adds it. |

## 3. The data file

Bundle `names-of-jesus-v10.csv` inside the app. It is UTF-8 with a byte order mark, 632 rows and 26 columns. No cell is empty. Load it exactly as it is. Parse it with a real CSV reader, because many cells contain commas and quotation marks.

| Column | Meaning |
| --- | --- |
| `id` | Stable number, 1 to 632. The key for sound files, favorites and progress. It never changes between versions of the data. |
| `tier` | `confirmed` (188), `early-church` (105), `church-prayer` (42) or `claimed` (297). For filters only. |
| `part`, `part_title` | The part of the research list the entry comes from. |
| `original` | The name in its original letters. The main thing on screen. |
| `language` | The language of the original word, in plain English. |
| `script` | The writing system: Latin, Greek, Ethiopic, Hebrew, Syriac, Arabic, Coptic, Armenian, Georgian, Gothic, Cyrillic, Han or Symbol. Use it to pick the font (section 10). |
| `direction` | `rtl` for Hebrew, Syriac and Arabic (49 rows), `ltr` for the rest. |
| `latin_letters` | The name in Latin letters. |
| `say_it` | A simple reading guide. Shown under the name. |
| `english`, `amharic` | The full meaning, or what the book says about the name. Shown on the name's page. |
| `short_en`, `short_am` | One short line. Shown under the name on the player, and spoken after the name. When the book gives no meaning, the line says that the meaning is unknown and names the book. |
| `speak_meaning` | `yes` when the short line is spoken after the name. `no` only for signs. |
| `meaning_known` | `no` for the 167 names whose book gives no meaning. `yes` for the rest. |
| `source` | Book and verse, or book and date. |
| `kind` | `personal-name`, `title`, `secret-name` or `sign`. For filters only. |
| `theme`, `theme_am` | The entry's one category, in English and Amharic. |
| `theme_order` | The order of the category, 1 to 15. |
| `play_order` | The place of the entry in the full play order, 1 to 632. It runs category by category, and inside a category the verified names come first. |
| `history_en`, `history_am` | A short history note for the name's page. |
| `verified` | `yes` for the 335 names confirmed to be written in a real, dated book that anyone can check: the Bible and its ancient translations (184), the Qur'an (4), early church writings (105) and public church prayers (42). `no` for the 297 names from other old books. It decides which badge the name's page shows. |
| `voice` | Which voice or reader the name needs (section 9). `none` marks a sign that is never spoken. |

The categories. Read them from the data. Do not hard-code them.

| Order | Category | አማርኛ | Entries | Verified |
| --- | --- | --- | --- | --- |
| 1 | His own name | የግል ስሙ | 27 | 23 |
| 2 | Messiah and Son of God | መሲሕና የእግዚአብሔር ልጅ | 100 | 74 |
| 3 | Saviour | መድኃኒት | 21 | 16 |
| 4 | King and Lord | ንጉሥና ጌታ | 34 | 33 |
| 5 | Protection and strength | ጥበቃና ኃይል | 40 | 34 |
| 6 | Healing, mercy and love | ፈውስ፥ ምሕረትና ፍቅር | 22 | 17 |
| 7 | Peace, hope and joy | ሰላም፥ ተስፋና ደስታ | 10 | 10 |
| 8 | Provision | መግቦት | 8 | 7 |
| 9 | Light | ብርሃን | 30 | 24 |
| 10 | Life | ሕይወት | 19 | 11 |
| 11 | Word, truth and wisdom | ቃል፥ እውነትና ጥበብ | 46 | 42 |
| 12 | Lamb, priest and sacrifice | በግ፥ ካህንና መሥዋዕት | 24 | 22 |
| 13 | Pictures and parables | ምሳሌያዊ ስሞች | 15 | 13 |
| 14 | Signs of his name | የስሙ ምልክቶች | 17 | 9 |
| 15 | Hidden names from the secret books | ከስውር መጻሕፍት የተገኙ ስውር ስሞች | 219 | 0 |

## 4. Which names play

Every play queue is a filter over the rows, sorted by `play_order`.

- **Every name is on.** All 632 rows are in the app from the first day. In each category the 335 verified names come first and the 297 names from other old books follow, which `play_order` already arranges. Category 15 comes last.
- **Verified sources only.** One switch in the settings, off at first. When it is on, rows with `verified` = `no` are left out of play, the Names tab, search and favorites.
- **Signs.** Rows with `voice` = `none` (17 rows) are shown in the Names tab and are never spoken. Leave them out of every play queue.
- **Names without sound yet.** A row whose needed clip is missing is left out of play queues and stays in the Names tab. Its page shows the line `sound_soon` in place of the play button. Never show an error.
- **Same word twice.** When two rows in one queue have the same `original` text, ignoring capital letters, play the first and leave out the second. There are 14 such pairs.
- **My language only.** When the person chooses to hear only their own language (section 5), a row with `meaning_known` = `yes` plays from its meaning clip alone, and its original clip is not needed. In this mode, leave out such a row when its short line was already spoken in the same category. Many rows are the same name in different old languages, so each meaning is heard once. A row with `meaning_known` = `no` has nothing to translate, so it plays as in the normal mode.
- **Nothing else is left out.** Apart from the rules above, every name plays.
- **Sizes to expect.** With every clip present, Play all holds 601 names. With "Verified sources only" it holds 326. In "My language only", Play all holds 522 names in English and 516 in Amharic.

## 5. How one name plays

The setting "What you hear" (`hear`) has three choices:

- `hear_both`: the original, then the meaning. This is the first setting.
- `hear_original`: the original only. Step 4 below is skipped.
- `hear_mine`: my language only. The original clip is not played. The short line in the chosen language is spoken in its place, the repeat slots are timed from that clip, and step 4 is skipped. This serves a person who wants to pray in Amharic or English alone. For a name with `meaning_known` = `no`, the name clip plays as usual and the short line follows.

The steps:

1. When the category changes, the category title is spoken and shown first (section 6.4).
2. The name plays in its original language.
3. Repeat time. A soft bell marks the start of each repeat, and the person says the name.
   - Counts: Listen only, 1, 3, 7, 12, 33, 41, 64, 100, or another number from 1 to 999. The first setting is 3.
   - "The app keeps time" is the normal mode. Each repeat gets a silent slot. The slot is as long as the name's clip times a pace number: Slow 2.0, Normal 1.5, Fast 1.2. No slot is shorter than 2 seconds. Keep these numbers in one settings file.
   - "I tap for each repeat" is the other mode. The app waits, and each tap on the screen counts one repeat. If the screen locks, the app keeps time by itself until the screen is open again.
   - "Listen only" has no repeat time and no bell.
   - The screen shows the phase word (`phase_listen`, `phase_repeat`, `phase_meaning`) and the counter, for example "2 of 3".
4. The short line plays in the chosen language when `speak_meaning` is `yes`. When the book gives no meaning, the line says so and names the book, for example "Meaning unknown. From the Prayer of Peter." Skip the line when it is the same text as the name itself, which happens for English names with the English language chosen.
5. A pause of one second, then the next name.

At the end of a queue, or when the timer ends: a closing bell, the spoken word "Amen" when its clip exists, the music fades out over ten seconds, and the end card appears (section 6.9).

## 6. Screens

The app has three tabs: Pray, Names and More. The player opens over them as a full screen and shrinks to a small bar above the tabs.

### 6.1 First launch

1. Language: two large buttons, English and አማርኛ.
2. One calm screen with the line `intro_line` and the button `begin`.

Then the Pray tab opens. Ask for nothing else. Do not ask for notification permission here.

### 6.2 Pray tab

- The greeting `greeting` and the line `tagline`.
- One large round Play button. It starts Play all, or continues where the person stopped, and then its label is `continue`.
- A card for the Name of the day with its own small play button (section 14).
- The categories as soft cards in `theme_order`, each with its name and its number of names. A tap plays that category.
- The card "Signs of his name" has no sound. A tap opens its list in the Names tab.
- A small quiet line with the days of prayer (`days_of_prayer`). A day counts when at least one name was finished that day. Show only the count. Never show a broken streak or a missed day.

### 6.3 Player

- Top: the category name in small letters, and the place in the queue, for example "12 of 74".
- Center: a soft halo of light with the `original` word inside it, very large. The word scales down to fit on one or two lines and is never cut.
- Under it: `latin_letters`, then `say_it`.
- Then the phase word with the counter during repeats, and the short line (`short_en` or `short_am`).
- Then the `source` in small letters.
- Controls: previous, a large play or pause, next. Under them a row of small buttons: heart, repeat count, music, timer, share.
- With "My language only", the large word in the halo is the short line in the chosen language, and the original word moves to the small line under it.
- No badge and no icon on this screen. Every name looks the same here.
- A tap on the name opens the name's page (section 6.6). A swipe down shrinks the player to the small bar.
- The screen stays awake while a prayer plays and the player is open.

### 6.4 Category title

When a queue moves into a new category, the app shows a title card with the category name, plays the soft bell, and speaks the title in the chosen language. Then the names begin. When a person starts one category alone, the title is spoken once at the start.

### 6.5 Names tab

- All names grouped by category, with a segment for Favorites.
- Search over `original`, `latin_letters`, `english`, `amharic`, `short_en` and `short_am`. Ignore capital letters and accent marks.
- Filters: Verified source, Old book source, category, language.
- Each row: the original word, the Latin letters and the short line. A small heart on favorites. No badge in the list.
- Favorites can be played as a queue.
- Every name is listed for everyone. What opens on a name's page is set in section 13.

### 6.6 The name's page ("About this name")

In this order:

1. The `original` word, large, with `latin_letters`.
2. `label_say`: `say_it`. `label_language`: `language`. `label_category`: the category.
3. `label_meaning`: the short line.
4. `label_book_says`: the full `english` or `amharic` text. Show this row only when it differs from the short line.
5. The source badge. Every name has one. When `verified` is `yes`: a small gold check mark and the words `filter_verified`, followed by the `source`. Example: "Verified source: John 6:35". When `verified` is `no`: a small book outline and the words `badge_old_book`, followed by the `source`. Example: "Old book source: Arde'et, chapter 2". The two badges must look different. Never put the check mark on a name with `verified` = `no`.
6. `label_history`: `history_en` or `history_am`.
7. Buttons: play this name, heart, share. Playing follows the "What you hear" setting.

Rows 1, 2, 3, 5 and 7 are open to everyone. Rows 4 and 6 belong to the full version, except for the names of the free categories. Where they are locked, show the quiet line `history_locked` with a button to the full version page.

This text is stored in the app. There is no AI and no network call.

### 6.7 More tab

Groups, in this order:

- **Prayer:** what you hear, repeat count, counting mode, pace, soft bell on or off.
- **Sound:** music choice and music volume (section 8), timer.
- **Names:** the switch `verified_only`.
- **Daily:** daily reminder on or off, and its time (section 14).
- **Look:** language, and appearance (Night, Dawn, or the same as the phone).
- **Full version:** open all the names, restore purchase.
- **About:** About this app, Privacy, Rate the app, Write to us, version number.

### 6.8 About page

The full text is in section 12. Show it as one calm scrolling page with the section headings, in the chosen language, followed by the font license notice.

### 6.9 End of a prayer

A quiet card with the word `amen`, the line `session_summary`, and one button to close. For a person on the free version, add one quiet button with `unlock_title`. On the third day of prayer, after this card closes, ask the system once for an App Store rating using Apple's standard request.

### 6.10 Share

Sharing a name makes one image: the gradient background, the original word, the Latin letters, the short line, the source and the app name. Use the system share sheet.

## 7. Look and feel

The feeling is a quiet chapel at dawn: calm, warm, reverent and uncluttered. A person should feel their breathing slow down when the app opens. It must look modern and finely made, never busy.

**Two themes.** Night is the first choice for prayer. Dawn is the light theme. The app follows the phone's setting, and the person can choose.

| Use | Night | Dawn |
| --- | --- | --- |
| Background, top to bottom gradient | `#0E1424` to `#1A2238` | `#FBF6EC` to `#F3E7D6` |
| Cards and sheets | `#232C47` at 70 percent | `#FFFFFF` at 75 percent |
| Main text | `#F5EFE0` | `#2B2118` |
| Second text | `#B4BAD0` | `#6E6152` |
| Gold accent | `#E2B866` | `#A9772B` |
| Halo glow | `#F3D9A0` at 25 percent | `#F1D49A` at 45 percent |
| Thin lines | white at 10 percent | `#2B2118` at 10 percent |

Check every text and background pair for a contrast of at least 4.5 to 1 and adjust a shade if one falls short.

**Type.**
- The name: the serif font of its own script (section 10), 44 to 64 points, centered.
- Meanings and headings: Apple's system serif design.
- Buttons and small labels: the system font.
- Amharic text: Noto Serif Ethiopic for headings and the system font for body text.
- Category labels: small capitals with wide letter spacing.

**Space and shape.** One column. Side margins of 24 points. Wide, even spacing. Cards with a 20 point corner radius and a very soft shadow. One main action on each screen. Thin gold lines in place of boxes.

**Motion.** Slow and gentle.
- The halo behind the name breathes: it grows a little and returns once in each repeat slot, so the eye can follow the rhythm.
- Names change with a cross-fade of about 0.6 seconds.
- No bouncing, no confetti, no fast movement.
- When the phone's Reduce Motion setting is on, use fades only.

**Pictures.** No faces and no pictures of Jesus. The name is the picture. Use light, gradients, a fine grain and at most a thin line cross. No stock photos.

**Sound.** The bell is short, soft and warm, like a small hand bell heard from far away. Make it in code or record it. Voices start and stop with a tiny fade so that there are no clicks.

**Touch.** A light tap of feedback on Play and Pause only.

**Icon.** A soft gold ring of light with a small thin cross inside it, on the deep blue of the Night theme. The owner approves the final icon.

**For everyone.** Support large text sizes. Give every control a spoken label for VoiceOver. For a name, VoiceOver reads `latin_letters` and then the short line. Touch targets are at least 44 points.

## 8. Sound engine

The sound must be as reliable as a music player.

- Sound continues with the screen locked and when the app is in the background. Turn on the audio background mode.
- The lock screen and Control Center show the name, the short line and the category, with play, pause, next and previous. In "My language only" the short line takes the place of the name.
- A phone call or an alarm pauses the prayer. It continues afterward when the system says it may.
- Pulling out headphones pauses the prayer.
- Build each name as one unbroken stretch of audio time: the name, then a bell and a silence for each repeat, then the meaning, then the pause. Run it on the audio clock, never on a screen timer, so that it keeps time with the screen locked. Pause must work in the middle of a silence.
- Load the next name ahead of time so that there are no gaps or stutters.
- Three layers with their own volume: voice, bell and music.
- Save the place after every name: the queue and the current `id`. Continue starts that name again from its beginning.
- The timer offers 5, 10, 15, 30 and 60 minutes, and "until this category ends". When the time is up, finish the current name and end the prayer as in section 5.

**Music.** Three choices, named `music_app`, `music_mine` and `music_none`.

- **App music.** The owner provides the tracks. Put them in `audio/music/` with a small list file `music.json` that gives each track an id, an English title, an Amharic title and a file name. When tracks are present, App music with the first track is the setting a new user starts with. The person can pick another track or Silence at any time.
- **My own music.** The person picks a sound file with the system file picker. The app copies it into its own storage and plays it. The person can replace or remove it. This is open to everyone.
- **Silence.** Prayer with no music.
- Music starts with Play and runs under the names, the repeat time and the meanings. It loops without a break, using a short cross-fade at the loop point.
- Music volume starts at 25 percent and has its own slider. While a voice speaks, lower the music to half of its set level and bring it back gently.
- Music fades in over two seconds at the start and fades out at the end.

## 9. Sound files and how to make them

The app never makes speech by itself. Every sound is a file inside the app.

**Layout.**

- `audio/original/{id}.m4a`: the name in its original language.
- `audio/meaning_en/{id}.m4a` and `audio/meaning_am/{id}.m4a`: the short line, for rows with `speak_meaning` = `yes`.
- `audio/category_en/{theme_order}.m4a` and `audio/category_am/{theme_order}.m4a`: the category titles.
- `audio/common/amen_en.m4a` and `audio/common/amen_am.m4a`: the closing word.
- `audio/music/`: the owner's music.

Format: AAC in an .m4a file, one channel. Bring all voice clips to the same loudness and trim silence at both ends to about a tenth of a second. Read the folders at launch to learn which clips exist.

**How many clips.** All names together need 1875 clips: 615 names, 615 short lines in each of the two languages, 14 category titles in each language, and the closing word in each language. Many short lines share the same words, so the tool makes each distinct text once and copies it: there are 363 distinct English lines and 353 distinct Amharic lines. The verified names alone need 1006 clips.

**The audio tool.** Write a small command-line tool in the project, in `tools/make_audio/`. It reads the data file and does four jobs:

1. `plan`: writes `audio_jobs.csv`, one line for each clip, with the file path, the kind, the `id`, the text to speak, the `voice` value, the `say_it` guide as a hint, and whether a person is needed.
2. `make`: sends each job to a voice provider and saves the clip. Each provider is a small adapter with one job: text and voice in, sound file out. Ship one adapter named `placeholder` that makes plain test clips, so that the whole app can be tested before real sound exists. Leave an empty adapter named `owner_amharic` for the owner's own Amharic voice tool, and one named `general` for other languages. The owner or her coder fills these in privately. Read all keys from environment variables and never write a key into the project.
3. `import`: takes a folder of recordings made by people, named by `id`, and converts them to the right format and place.
4. `check`: reports missing clips by voice, clips that are too long or silent, and clips that differ in loudness.

**The text to speak.**

- Original clip: the `original` text, read by the voice in the table below.
- **No name waits for a recording.** Six `voice` values need a person: Syriac, Coptic, Gothic, Church Slavonic and the two that end in "in Latin letters". Until a person has recorded such a name, an English voice reads its `latin_letters` text, with the `say_it` guide as the hint for the sound. Remove the mark "(?)", and when the entry lists two spellings with a comma or the word "or", read the first one. Mark these clips in `audio_jobs.csv` as stand-ins so that they can be replaced later.
- Meaning clips: `short_en` and `short_am`.
- Category titles: `theme` and `theme_am`.

**Which voice each name needs.** The `voice` column decides.

| `voice` | All rows | Verified rows | How to make the sound |
| --- | --- | --- | --- |
| `Greek` | 122 | 119 | A Greek voice. It reads the modern Greek way, which is how the Greek church reads these words. |
| `Latin` | 149 | 109 | A voice that reads Latin the church way. An Italian voice is the usual choice. |
| `Hebrew` | 22 | 21 | A Hebrew voice. |
| `Arabic` | 12 | 12 | An Arabic voice. |
| `Ge'ez` | 50 | 15 | The owner's own Amharic voice tool, which reads Ge'ez letters. A deacon or priest should listen to the result. |
| `English` | 41 | 17 | An English voice. These names are given in English because only an English edition of the old book was read. |
| `Armenian` | 2 | 2 | An Armenian voice. |
| `Georgian` | 2 | 2 | A Georgian voice. |
| `Chinese` | 2 | 2 | A Mandarin Chinese voice. |
| `Church Slavonic` | 2 | 2 | A person who reads Church Slavonic. Until then, an English voice reads the Latin letters. |
| `Syriac` | 15 | 15 | A person who reads Syriac. Until then, an English voice reads the Latin letters. |
| `Coptic` | 10 | 8 | A person who reads Coptic. Until then, an English voice reads the Latin letters. |
| `Gothic` | 2 | 2 | A person who reads Gothic. Until then, an English voice reads the Latin letters. |
| `Old name in Latin letters` | 9 | 0 | An English voice reads the Latin letters, guided by `say_it`. A person checks the result. |
| `Ge'ez name in Latin letters` | 175 | 0 | An English voice reads the Latin letters, the way an English reader would say them. Later a person who reads Ge'ez can record the name, or write it in Ge'ez letters for the Amharic voice. |
| `none` | 17 | 9 | A sign. It is shown and never spoken. |

A launch can start with one language. With only the Amharic meaning clips present, the app already works for Amharic speakers who choose "My language only".

213 names start with an English stand-in reading. Replace each one when a person has recorded it. The app needs no change for that.

## 10. Letters and fonts

Bundle these fonts and choose by the `script` column. All of them are Noto fonts under the SIL Open Font License. Put the license text on the About page.

| `script` | Font |
| --- | --- |
| Latin, Greek, Cyrillic | Noto Serif |
| Ethiopic | Noto Serif Ethiopic |
| Hebrew | Noto Serif Hebrew |
| Syriac | Noto Sans Syriac |
| Arabic | Noto Naskh Arabic |
| Coptic | Noto Sans Coptic |
| Gothic | Noto Sans Gothic |
| Armenian | Noto Serif Armenian |
| Georgian | Noto Serif Georgian |
| Han | Noto Serif SC |
| Symbol | The system font |

- Show a word with `direction` = `rtl` in its own text view set to right to left.
- Never show an empty box in place of a letter. Write a test that draws every `original` value with its font and fails when a glyph is missing. If a glyph is missing, add a fallback font for that script.
- The language layer must allow more languages later as extra columns (`short_xx`, `history_xx`) and extra word lists, with no change to the screens.

## 11. Screen words

Use these words exactly. Text inside `{ }` is filled in by the app. The app has its own language setting, English or Amharic, which does not depend on the phone's language. Changing it changes every label, the spoken meanings, the category titles and the history notes at once. The original names never change.

| Key | English | አማርኛ | Where |
| --- | --- | --- | --- |
| `tab_pray` | Pray | ጸሎት | Tab bar |
| `tab_names` | Names | ስሞች | Tab bar |
| `tab_more` | More | ተጨማሪ | Tab bar |
| `greeting` | Peace be with you | ሰላም ለእርስዎ ይሁን | Home |
| `tagline` | Pray the names of Jesus | በኢየሱስ ስሞች ይጸልዩ | Home, onboarding |
| `play_all` | Play all | ሁሉንም አጫውት | Home |
| `continue` | Continue | ቀጥል | Home |
| `categories` | Categories | ምድቦች | Home, Names |
| `all` | All | ሁሉም | Home, Names |
| `name_of_day` | Name of the day | የዕለቱ ስም | Home, notification |
| `days_of_prayer` | Days of prayer: {days} | የጸሎት ቀናት፦ {days} | Home |
| `play` | Play | አጫውት | Player |
| `pause` | Pause | ለአፍታ አቁም | Player |
| `next` | Next | ቀጣይ | Player |
| `previous` | Previous | የቀደመው | Player |
| `phase_listen` | Listen | ያድምጡ | Player, while the name plays |
| `phase_repeat` | Repeat | ይድገሙ | Player, during the repeat time |
| `phase_meaning` | Meaning | ትርጉም | Player, while the meaning plays |
| `counter` | {n} of {total} | {n} ከ{total} | Player |
| `tap_to_count` | Tap after each repeat | ከእያንዳንዱ ድግግሞሽ በኋላ ይንኩ | Player, tap mode |
| `sign_note` | A sign to look at | የሚታይ ምልክት | Names, signs |
| `amen` | Amen | አሜን | End of a prayer |
| `session_summary` | You prayed {names} names in {minutes} minutes | በ{minutes} ደቂቃ {names} ስሞችን ጸለዩ | End of a prayer |
| `favorites` | Favorites | የምወዳቸው | Names |
| `favorites_empty` | Tap the heart on a name to keep it here | አንድን ስም እዚህ ለማስቀመጥ የልብ ምልክቱን ይንኩ | Names |
| `search` | Search names | ስም ይፈልጉ | Names |
| `filter_verified` | Verified source | የተረጋገጠ ምንጭ | Names filter, badge |
| `badge_old_book` | Old book source | የጥንት መጽሐፍ ምንጭ | Names filter, badge |
| `about_name` | About this name | ስለዚህ ስም | Name page |
| `history_locked` | The history of this name opens with the full version | የዚህ ስም ታሪክ በሙሉው እትም ይከፈታል | Name page |
| `label_meaning` | Meaning | ትርጉም | Name page |
| `label_book_says` | What the book says | መጽሐፉ የሚለው | Name page |
| `label_say` | How to say it | አነባበብ | Name page |
| `label_language` | Language | ቋንቋ | Name page, settings |
| `label_source` | Source | ምንጭ | Name page |
| `label_category` | Category | ምድብ | Name page |
| `label_history` | History | ታሪክ | Name page |
| `share` | Share | አጋራ | Name page, player |
| `settings` | Settings | ቅንብሮች | More |
| `lang_english` | English | English | Language choice |
| `lang_amharic` | አማርኛ | አማርኛ | Language choice |
| `hear` | What you hear | የሚሰሙት | Settings |
| `hear_both` | The original, then the meaning | የመጀመሪያው ቋንቋ፥ ከዚያ ትርጉሙ | Settings |
| `hear_original` | The original only | የመጀመሪያው ቋንቋ ብቻ | Settings |
| `hear_mine` | My language only | በቋንቋዬ ብቻ | Settings |
| `repeat` | Repeat each name | እያንዳንዱን ስም መድገም | Settings |
| `listen_only` | Listen only | ማዳመጥ ብቻ | Settings |
| `times` | {n} times | {n} ጊዜ | Settings |
| `custom_number` | Other number | ሌላ ቍጥር | Settings |
| `count_timed` | The app keeps time | መተግበሪያው ጊዜውን ይቆጥራል | Settings, repeat mode |
| `count_tap` | I tap for each repeat | ለእያንዳንዱ ድግግሞሽ እነካለሁ | Settings, repeat mode |
| `pace` | Pace | ፍጥነት | Settings |
| `pace_slow` | Slow | ዝግ ያለ | Settings |
| `pace_normal` | Normal | መካከለኛ | Settings |
| `pace_fast` | Fast | ፈጣን | Settings |
| `bell` | Soft bell | ለስላሳ ደወል | Settings |
| `music` | Music | ሙዚቃ | Settings, player |
| `music_app` | App music | የመተግበሪያው ሙዚቃ | Settings |
| `music_mine` | My own music | የራሴ ሙዚቃ | Settings |
| `music_none` | Silence | ያለ ሙዚቃ | Settings |
| `music_choose` | Choose a music file | የሙዚቃ ፋይል ይምረጡ | Settings |
| `music_volume` | Music volume | የሙዚቃ ድምፅ መጠን | Settings |
| `timer` | Timer | የሰዓት ቆጣሪ | Player, settings |
| `timer_minutes` | {n} minutes | {n} ደቂቃ | Timer |
| `timer_category` | Until this category ends | ይህ ምድብ እስኪያልቅ | Timer |
| `timer_off` | Keep playing | መጫወቱን ቀጥል | Timer |
| `verified_only` | Verified sources only | የተረጋገጡ ምንጮች ብቻ | Settings switch |
| `daily_reminder` | Daily reminder | ዕለታዊ ማስታወሻ | Settings |
| `reminder_time` | Time | ሰዓት | Settings |
| `notify_title` | Name of the day | የዕለቱ ስም | Notification |
| `notify_body` | {name}: {meaning} | {name}፦ {meaning} | Notification |
| `appearance` | Appearance | ገጽታ | Settings |
| `theme_night` | Night | ሌሊት | Settings |
| `theme_dawn` | Dawn | ንጋት | Settings |
| `theme_auto` | Same as phone | እንደ ስልኩ | Settings |
| `unlock_title` | Open all the names | ሁሉንም ስሞች ይክፈቱ | Full version page |
| `unlock_body` | One purchase opens every category, Play all and the history of every name. It is yours for good. | አንድ ግዢ ሁሉንም ምድቦች፥ «ሁሉንም አጫውት»ን እና የእያንዳንዱን ስም ታሪክ ይከፍታል። ለዘለቄታው የእርስዎ ነው። | Full version page |
| `unlock_button` | Open all for {price} | ሁሉንም በ{price} ይክፈቱ | Full version page |
| `restore` | Restore purchase | ግዢን መልስ | Full version page, More |
| `unlock_thanks` | Thank you. All the names are open. | እናመሰግናለን። ሁሉም ስሞች ተከፍተዋል። | After purchase |
| `about_app` | About this app | ስለዚህ መተግበሪያ | More |
| `privacy` | Privacy | ግላዊነት | More |
| `rate` | Rate the app | መተግበሪያውን ይመዝኑ | More |
| `feedback` | Write to us | ይጻፉልን | More |
| `version` | Version | እትም | More |
| `choose_language` | Choose your language | ቋንቋዎን ይምረጡ | Onboarding |
| `intro_line` | Press Play. Listen. Repeat. Hear the meaning. | «አጫውት»ን ይጫኑ። ያድምጡ። ይድገሙ። ትርጉሙን ይስሙ። | Onboarding |
| `begin` | Begin | ይጀምሩ | Onboarding |
| `done` | Done | ጨርስ | Buttons |
| `close` | Close | ዝጋ | Buttons |
| `sound_soon` | The sound for this name is on its way | የዚህ ስም ድምፅ በቅርቡ ይመጣል | Name page, when a name has no sound yet |

## 12. The About page

Use this text word for word. The Bible lines are short summaries with their verse numbers, not direct quotations, so show them without quotation marks. Do not add to them and do not shorten them.

### English

**Welcome**

This app helps you pray and meditate on the names of Jesus Christ. Press Play, hear each name in the language of the old book it comes from, say it slowly, then hear what it means.

The app holds 632 names, titles and signs, gathered from the Bible, the early church, the prayers of the church and other old books.


**What the Bible says about his name**

For two thousand years Christians have prayed the name of Jesus. Each line below is a short summary of a verse. Open your Bible at the verse to read the full words.

- Matthew 1:21. He is given the name Jesus because he will save his people from their sins.
- Philippians 2:9-11. God gave him the name that is above every name, and at the name of Jesus every knee will bow.
- Acts 4:12. There is no other name under heaven by which we are saved.
- John 14:13-14. Jesus says that whatever we ask in his name he will do, so that the Father is glorified in the Son.
- John 16:24. He tells his followers to ask in his name and receive, so that their joy may be full.
- Mark 16:17-18. Jesus says these signs will go with those who believe: in his name they will cast out demons, and they will lay hands on the sick, and the sick will recover.
- Luke 10:17. The disciples he sent out return with joy and say that even the demons obey them in his name.
- Acts 3:6 and 3:16. Peter tells a man who cannot walk to rise in the name of Jesus Christ of Nazareth, and says that faith in his name made the man strong.
- Acts 16:18. Paul commands a spirit to leave in the name of Jesus Christ, and it leaves.
- Proverbs 18:10. The name of the LORD is a strong tower. The righteous run to it and are safe.
- Romans 10:13. Everyone who calls on the name of the Lord will be saved.
- Matthew 18:20. Where two or three gather in his name, he is there among them.
- Colossians 3:17. Whatever we do, in word or in deed, we are to do in the name of the Lord Jesus, giving thanks.
- John 20:31. By believing, we have life in his name.

**How this prayer helps you**

- You have a quiet time with God every day, even when you only have five minutes.
- You learn the names of Jesus by heart, each with its meaning and the book where it is written.
- Saying a name slowly, again and again, helps the mind grow still and stay with God.
- You hear the names in the languages the first Christians wrote them in: Hebrew, Greek, Ge'ez and more.
- You can pray anywhere: at home, on a walk, on the road, or before you sleep.

**How to pray with this app**

1. Press Play to hear all the names in order, or choose one category.
2. Listen to the name. Each time the soft bell sounds, say the name softly or in your heart.
3. Listen to the meaning. Then the next name begins.
4. Choose how many times to repeat each name. Choose Listen only to hear the names without repeating.
5. If you like, choose to hear the names in your own language only.
6. Tap a name to read its history and the book where it is written.
7. Add soft music if it helps you pray, or pray in silence. Set the timer when you pray before sleep.

**Where the names come from**

Every name shows the book it comes from.

- The Bible and its ancient translations: 184 entries. Four more Arabic names come from the Qur'an.
- Early church writers, AD 100 to 630: 105 entries.
- Prayers and hymns of the church: 42 entries.
- Other old books, such as Arde'et, Lefafa Sedeq and the Prayer of Peter: 297 entries.

**The two badges**

When you open a name, a badge shows where it is written. A check mark with the words Verified source means the name is confirmed to be written in the old book shown beside it, such as the Bible, the early church writers and the prayers of the church. 335 names carry this badge.

A small book with the words Old book source means the name was found in an old book outside the Bible and the public prayers of the church. The book is named beside it. 297 names carry this badge.


**Names from other old books**

These names were gathered from old books such as Arde'et, Lefafa Sedeq and the Prayer of Peter. Most of them are in their own category at the end, and each one names its book. When a book gives no meaning for a name, the app says that the meaning is unknown and tells you where the name was found.

If you wish to pray only the names with a verified source, choose that in the settings.


**Languages and reading**

The names are written in the letters of their own language. The line under each name shows how to read it, using plain letters for the nearest sound.

Some old names are read from their Latin letters, the way an English reader would say them.


**Your privacy**

The app works offline. Your settings and your favorite names stay on your phone. You can use the app without an account, and it is free of ads.


**Thanks**

The names were gathered from the Bible and from old books written in Hebrew, Greek, Ge'ez, Coptic, Syriac, Latin and Arabic. The letters are drawn with the Noto fonts. We are glad to hear from you: [support email]

### አማርኛ

**እንኳን ደህና መጡ**

ይህ መተግበሪያ በኢየሱስ ክርስቶስ ስሞች ለመጸለይና ለማሰላሰል ይረዳዎታል። «አጫውት»ን ይጫኑ፤ እያንዳንዱን ስም በተጻፈበት ጥንታዊ መጽሐፍ ቋንቋ ያድምጡ፤ ቀስ ብለው ይድገሙት፤ ከዚያም ትርጉሙን ይስሙ።

መተግበሪያው ከመጽሐፍ ቅዱስ፥ ከጥንት ቤተ ክርስቲያን፥ ከቤተ ክርስቲያን ጸሎቶችና ከሌሎች ጥንታዊ መጻሕፍት የተሰበሰቡ 632 ስሞች፥ መጠሪያዎችና ምልክቶች ይዟል።


**መጽሐፍ ቅዱስ ስለ ስሙ የሚለው**

ክርስቲያኖች ለሁለት ሺህ ዓመታት የኢየሱስን ስም ሲጠሩ ኖረዋል። ከታች ያለው እያንዳንዱ መስመር የአንድ ጥቅስ አጭር ማጠቃለያ ነው፤ ሙሉ ቃሉን ለማንበብ መጽሐፍ ቅዱስዎን በተጠቀሰው ጥቅስ ይክፈቱ።

- ማቴዎስ 1፥21። ሕዝቡን ከኃጢአታቸው ስለሚያድናቸው ኢየሱስ የሚል ስም ተሰጠው።
- ፊልጵስዩስ 2፥9-11። እግዚአብሔር ከስም ሁሉ በላይ የሆነውን ስም ሰጠው፤ በኢየሱስ ስም ጉልበት ሁሉ ይንበረከካል።
- የሐዋርያት ሥራ 4፥12። የምንድንበት ሌላ ስም ከሰማይ በታች አልተሰጠም።
- ዮሐንስ 14፥13-14። ኢየሱስ በስሙ የምንለምነውን ሁሉ እንደሚያደርግ ይናገራል፤ ይህም አብ በወልድ እንዲከበር ነው።
- ዮሐንስ 16፥24። ደስታቸው ፍጹም እንዲሆን ተከታዮቹ በስሙ እንዲለምኑና እንዲቀበሉ ይነግራቸዋል።
- ማርቆስ 16፥17-18። ኢየሱስ የሚያምኑትን እነዚህ ምልክቶች እንደሚከተሏቸው ይናገራል፦ በስሙ አጋንንትን ያወጣሉ፤ እጃቸውን በድውዮች ላይ ይጭናሉ፥ ድውዮቹም ይድናሉ።
- ሉቃስ 10፥17። የላካቸው ደቀ መዛሙርት በደስታ ተመልሰው አጋንንት እንኳ በስሙ እንደሚገዙላቸው ይናገራሉ።
- የሐዋርያት ሥራ 3፥6 እና 3፥16። ጴጥሮስ መራመድ የማይችለውን ሰው በናዝሬቱ በኢየሱስ ክርስቶስ ስም እንዲነሣ ይነግረዋል፤ በስሙ ማመን ሰውየውን እንዳጸናውም ይናገራል።
- የሐዋርያት ሥራ 16፥18። ጳውሎስ መንፈሱ በኢየሱስ ክርስቶስ ስም እንዲወጣ ያዝዘዋል፤ መንፈሱም ይወጣል።
- ምሳሌ 18፥10። የእግዚአብሔር ስም ጠንካራ ግንብ ነው፤ ጻድቃን ወደ እርሱ ሮጠው በሰላም ይጠበቃሉ።
- ሮሜ 10፥13። የጌታን ስም የሚጠራ ሁሉ ይድናል።
- ማቴዎስ 18፥20። ሁለት ወይም ሦስት በስሙ በሚሰበሰቡበት እርሱ በመካከላቸው አለ።
- ቆላስይስ 3፥17። በቃልም ሆነ በሥራ የምናደርገውን ሁሉ እያመሰገንን በጌታ በኢየሱስ ስም እንድናደርግ ይነግረናል።
- ዮሐንስ 20፥31። በማመን በስሙ ሕይወት ይኖረናል።

**ይህ ጸሎት እንዴት ይረዳዎታል**

- በየቀኑ ከእግዚአብሔር ጋር ጸጥ ያለ ጊዜ ያገኛሉ፤ አምስት ደቂቃ ብቻ ቢኖርዎትም።
- የኢየሱስን ስሞች ከትርጉማቸውና ከተጻፉበት መጽሐፍ ጋር በቃልዎ ይይዛሉ።
- አንድን ስም ቀስ ብሎ ደጋግሞ መጥራት አእምሮ እንዲረጋጋና ከእግዚአብሔር ጋር እንዲቆይ ይረዳል።
- ስሞቹን የመጀመሪያዎቹ ክርስቲያኖች በጻፉባቸው ቋንቋዎች ይሰማሉ፦ በዕብራይስጥ፥ በግሪክ፥ በግዕዝና በሌሎችም።
- በየትኛውም ቦታ መጸለይ ይችላሉ፦ በቤት፥ በእግር ጉዞ፥ በመንገድ ላይ ወይም ከመተኛትዎ በፊት።

**በዚህ መተግበሪያ እንዴት እንደሚጸልዩ**

1. ሁሉንም ስሞች በቅደም ተከተል ለመስማት «አጫውት»ን ይጫኑ፤ ወይም አንድ ምድብ ይምረጡ።
2. ስሙን ያድምጡ። ለስላሳው ደወል በተሰማ ቍጥር ስሙን በቀስታ ወይም በልብዎ ይድገሙት።
3. ትርጉሙን ያድምጡ። ከዚያ ቀጣዩ ስም ይጀምራል።
4. እያንዳንዱን ስም ስንት ጊዜ እንደሚደግሙ ይምረጡ። ሳይደግሙ ለመስማት «ማዳመጥ ብቻ»ን ይምረጡ።
5. ከፈለጉ ስሞቹን በራስዎ ቋንቋ ብቻ ለመስማት ይምረጡ።
6. ታሪኩንና የተጻፈበትን መጽሐፍ ለማንበብ ስሙን ይንኩ።
7. ለጸሎትዎ የሚረዳ ከሆነ ለስላሳ ሙዚቃ ይጨምሩ፤ ወይም በጸጥታ ይጸልዩ። ከእንቅልፍ በፊት ሲጸልዩ የሰዓት ቆጣሪውን ያስተካክሉ።

**ስሞቹ ከየት መጡ**

እያንዳንዱ ስም የተገኘበትን መጽሐፍ ያሳያል።

- መጽሐፍ ቅዱስና ጥንታዊ ትርጉሞቹ፦ 184 መዝገቦች። ተጨማሪ አራት የዐረብኛ ስሞች ከቁርኣን የተገኙ ናቸው።
- የጥንት ቤተ ክርስቲያን ጸሐፊዎች፥ ከ100 እስከ 630 እ.ኤ.አ.፦ 105 መዝገቦች።
- የቤተ ክርስቲያን ጸሎቶችና መዝሙሮች፦ 42 መዝገቦች።
- ሌሎች ጥንታዊ መጻሕፍት፥ ለምሳሌ አርድእት፥ ልፋፈ ጽድቅና ጸሎተ ጴጥሮስ፦ 297 መዝገቦች።

**ሁለቱ ምልክቶች**

አንድን ስም ሲከፍቱ የተጻፈበትን ቦታ የሚያሳይ ምልክት ያያሉ። «የተረጋገጠ ምንጭ» የሚለው ምልክት ስሙ ከጎኑ በተጠቀሰው ጥንታዊ መጽሐፍ ውስጥ መጻፉ ተረጋግጧል ማለት ነው፤ ለምሳሌ በመጽሐፍ ቅዱስ፥ በጥንት ቤተ ክርስቲያን ጸሐፊዎች ወይም በቤተ ክርስቲያን ጸሎቶች። 335 ስሞች ይህ ምልክት አላቸው።

«የጥንት መጽሐፍ ምንጭ» የሚለው ምልክት ስሙ ከመጽሐፍ ቅዱስና ከቤተ ክርስቲያን ግልጽ ጸሎቶች ውጭ ባለ ጥንታዊ መጽሐፍ ውስጥ መገኘቱን ያሳያል፤ መጽሐፉ ከጎኑ ተጠቅሷል። 297 ስሞች ይህ ምልክት አላቸው።


**የሌሎች ጥንታዊ መጻሕፍት ስሞች**

እነዚህ ስሞች እንደ አርድእት፥ ልፋፈ ጽድቅና ጸሎተ ጴጥሮስ ካሉ ጥንታዊ መጻሕፍት የተሰበሰቡ ናቸው። አብዛኞቹ በመጨረሻ ባለው የራሳቸው ምድብ ውስጥ ይገኛሉ፤ እያንዳንዱም መጽሐፉን ይጠቅሳል። መጽሐፉ ለአንድ ስም ትርጉም ካልሰጠ መተግበሪያው ትርጉሙ እንደማይታወቅ ይናገራል፥ ስሙ የተገኘበትንም ቦታ ይነግርዎታል።

የተረጋገጠ ምንጭ ያላቸውን ስሞች ብቻ መጸለይ ከፈለጉ በቅንብሮች ውስጥ ይምረጡ።


**ቋንቋዎችና አነባበብ**

ስሞቹ በየራሳቸው ቋንቋ ፊደል ተጽፈዋል። ከስሙ በታች ያለው መስመር እንዴት እንደሚነበብ ያሳያል፤ ለድምፁ የቀረበውን አነባበብ በቀላል ፊደላት ይሰጣል።

አንዳንድ ጥንታዊ ስሞች ከላቲን ፊደላቸው፥ የእንግሊዝኛ አንባቢ በሚያነብበት መንገድ ይነበባሉ።


**ግላዊነትዎ**

መተግበሪያው ያለ ኢንተርኔት ይሠራል። ቅንብሮችዎና የሚወዷቸው ስሞች በስልክዎ ላይ ብቻ ይቀመጣሉ። ያለ መለያ መጠቀም ይችላሉ፤ ከማስታወቂያም ነጻ ነው።


**ምስጋና**

ስሞቹ ከመጽሐፍ ቅዱስና በዕብራይስጥ፥ በግሪክ፥ በግዕዝ፥ በቅብጥ፥ በሱርስት፥ በላቲንና በዐረብኛ ከተጻፉ ጥንታዊ መጻሕፍት ተሰብስበዋል። ፊደላቱ በNoto ቅርጸ ቁምፊዎች ተጽፈዋል። ሐሳብዎን ብንሰማ ደስ ይለናል፦ [support email]

## 13. Free and full version

One purchase, paid once, that never expires. Keep the store code in one place so that a yearly plan can be added later (section 18).

**Free.**
- Three categories in full, with the history of their names: "His own name", "Saviour", "Peace, hope and joy". That is 58 names.
- The large Play button plays these three categories in order.
- Every prayer mode, the timer, app music, my own music, favorites and Name of the day.
- The list of all names in the Names tab. On every name's page: the name, its reading, its short meaning and its source badge.

**Full version.**
- Every category and Play all.
- The history of every name, and what its book says about it.

**Rules.**
- Use Apple's in-app purchase with one non-consumable product. Keep the product identifier in the settings file. Show the price that the store returns and never write a price in the app.
- The full version page is calm: the title `unlock_title`, the paragraph `unlock_body`, one button `unlock_button`, and `restore`. No countdowns, no pop-ups during prayer, no pressure.
- A tap on a locked category opens the full version page. Never interrupt a prayer that is playing.
- "Restore purchase" also sits in the More tab.
- His own name is never locked.

## 14. Name of the day and the daily reminder

- Everyone sees the same name on the same day. Take the verified names that have sound, order them by the value of (`id` times 37) modulo 101 and then by `id`, and pick the one at position (days since 1 January 2027) modulo the number of names.
- The Pray tab shows the name of the day as a card.
- The daily reminder is off at first. When the person turns it on, ask for notification permission then, and let them choose the time. The first time shown is 7:00 AM.
- The notification uses `notify_title` and `notify_body` with the name in Latin letters and its short line. Because each day has a different name, schedule the next 30 days one by one each time the app opens.

## 15. Privacy

- The app collects nothing. No account, no tracking, no advertising, no analytics kit, no network calls.
- Settings, favorites, days of prayer, the chosen music file and the place in the prayer are saved only on the phone.
- The purchase is handled by Apple.
- Show a Privacy page in the app with the text below, and link to the same text at the owner's web address. Apple asks for both.
- In App Store Connect the privacy answers are "Data Not Collected".

Privacy text, English:

> [App name] does not collect, store or share any personal information. The app works offline. Your settings, your favorite names and your days of prayer are saved only on your device. The app has no account, no advertising and no tracking. Purchases are handled by Apple, and we never see your payment details. A music file you choose stays on your device. Questions: [support email].

Privacy text, Amharic:

> [የመተግበሪያው ስም] ማንኛውንም የግል መረጃ አይሰበስብም፥ አያስቀምጥም፥ ለሌላም አያጋራም። መተግበሪያው ያለ ኢንተርኔት ይሠራል። ቅንብሮችዎ፥ የሚወዷቸው ስሞችና የጸሎት ቀናትዎ በስልክዎ ላይ ብቻ ይቀመጣሉ። መለያ፥ ማስታወቂያም ሆነ ክትትል የለውም። ግዢዎች በApple በኩል ይከናወናሉ፤ የክፍያ መረጃዎን አናይም። የመረጡት የሙዚቃ ፋይል በስልክዎ ላይ ይቆያል። ጥያቄ ካለዎት፦ [support email]።

## 16. Quality bar

- **Platform.** iPhone only, portrait only, built with SwiftUI. Support the current version of iOS and the one before it. Every screen must fit the smallest and the largest current iPhone.
- **Structure.** Keep five clear parts: data (loading and filtering the names), player (the sound engine and the queue), store (the purchase), settings (everything saved on the phone) and screens. The player must be testable without any screen.
- **Speed.** The Pray tab is ready to use quickly after a cold start, and Play responds at once. Load the data file one time and keep it in memory.
- **Calm failure.** A missing clip, a missing font glyph or a failed purchase never shows a system error. The app carries on and stays quiet.
- **Words.** Keep every screen word in one place, keyed as in section 11, in both languages.
- **Tests.** Unit tests for the data loader, the queue rules of section 4, the slot timing of section 5, the Name of the day rule and the purchase state. Screen tests for first launch, play and pause, language change and the full version page.

## 17. Store release

Prepare these for the owner. She sends the app to Apple herself.

- **Name:** the owner's final app name. **Subtitle:** Pray the names of Jesus.
- **Description:**

> Pray and meditate on the names of Jesus Christ.
>
> Press Play. Hear each name in the language of the old book it comes from. Say it slowly with the soft bell. Then hear what it means, in English or Amharic.
>
> - 632 names, titles and signs, each with its meaning and its source
> - Names in Hebrew, Greek, Ge'ez, Coptic, Syriac, Latin, Arabic and more
> - Categories such as Saviour, Light, Peace, and Protection and strength
> - Hear the original language, your own language, or both
> - Choose how many times to repeat each name, or simply listen
> - Soft music, your own music, or silence
> - A timer for prayer before sleep
> - The history of every name and the book where it is written
> - A badge on every name that shows the book it comes from
> - A name of the day
> - Works offline, free of ads, with no account
>
> "The name of the LORD is a strong tower: the righteous runneth into it, and is safe." Proverbs 18:10, King James Version.
>
> For meditation and prayer.

- **Screenshots:** the Pray tab, the player with a Hebrew name, the player with a Ge'ez name and the Amharic language, the categories, a name's page with the Verified source badge, and the music and repeat settings. Show real screens of the app in use.
- **Notes for Apple's reviewer:** the app plays bundled prayer audio in the background, which is why the audio background mode is on. The full version is one non-consumable purchase, and Restore is on the full version page and in the More tab. The app has no account and collects no data. The Bible lines on the About page are summaries with verse numbers.
- **Check against the current App Review Guidelines before sending**, above all these: 1.1 on religious text, which asks for accurate quotations, 2.3 on accurate descriptions and screenshots, 3.1.1 on in-app purchase and restore, and 5.1.1 on the privacy policy link in the app and in the store.
- Apple's standard licence agreement applies to the app unless the owner adds her own terms. Confirm this in App Store Connect.
- Keep every store text true to what the app does. Add no claims about results. Use only real reviews and real stories from real users, with their permission.

## 18. Later versions

Not in version 1. Build version 1 so that these can be added:

- A home screen and lock screen widget for the Name of the day.
- More meaning languages.
- Recordings by people to replace the English stand-in readings.
- An iPad layout, Apple Watch controls and CarPlay.
- An Android version.
- A yearly plan beside the one-time purchase, once the app gains new names, recordings or languages on a regular schedule. Apple asks that a subscription give ongoing value.
- Keeping favorites in step across a person's devices.

## 19. Build order

Finish and check each step before the next.

1. **Data and letters.** Load the data file, bundle the fonts, build the Names tab and the name's page. Check: all 632 rows show, and the glyph test passes.
2. **Sound engine.** Build the player with placeholder clips: one name, the repeat slots, the meaning, the queue, background play and the lock screen. Check: the timing tests pass with the screen locked.
3. **Pray tab and settings.** Play all, categories, continue, repeat settings, timer, music, the end card.
4. **Look and feel.** Apply section 7 to every screen. Add first launch and the About page.
5. **Full version and daily name.** The purchase with a local store test file, restore, the locked categories, Name of the day and the reminder.
6. **Audio tool.** Build `tools/make_audio`, make the placeholder set, and write down for the owner how to add real clips.
7. **Finish.** All tests, large text, VoiceOver, both themes, both languages, the smallest and largest iPhone, the store texts and `OWNER-TODO.md`.

## 20. Tests to pass before release

1. All 632 rows load. The tier counts are 188, 105, 42 and 297. Exactly 335 rows have `verified` = `yes`, and no `claimed` row is among them.
2. Every `original` value draws with no empty boxes.
3. Right-to-left names read correctly: check id 1 (Hebrew), id 5 (Syriac) and id 8 (Arabic).
4. With every clip present, Play all has 601 names in `play_order`, and each category title is spoken once at each change of category. With "Verified sources only" it has 326.
5. With "Verified sources only" on, no row with `verified` = `no` appears in play, the Names tab, search or favorites. Name of the day is always a verified name.
6. In Play all, the second "Leo" and the second "Petra" in "Protection and strength" are left out.
7. Signs never play: id 283 and id 568 are in the Names tab and in no queue.
8. With count 3 and Normal pace, the meaning starts after three slots, each 1.5 times the clip length and at least 2 seconds. With Listen only, the meaning starts right after the name.
9. id 600 has `meaning_known` = `no`: after its repeats the app speaks its short line, which says that the meaning is unknown and names the Prayer of Peter.
10. With "My language only" and Amharic, a name with `meaning_known` = `yes` plays no original clip: the Amharic short line is spoken in its place and is the large word on the player. With "Verified sources only" also on, Play all has 256 names and works with the `audio/original` folder empty.
11. Sound continues with the screen locked for a full category, and the place is kept after the app is closed and opened again.
12. A phone call pauses the prayer and it continues afterward. Pulling out headphones pauses it.
13. A missing clip is left out of play with no error, and the name's page shows `sound_soon`.
14. Changing the language changes every label, the spoken meaning, the category titles and the history note.
15. The name's page shows the Verified source badge for id 1, id 62, id 186 and id 511, and the Old book source badge, with no check mark, for id 300 and id 600. The player shows no badge for any name.
16. Music: App music loops without a break and lowers under the voice. My own music plays a chosen file. Silence plays no music. The choice is remembered.
17. The free version plays its three categories in full and opens the history of their names. For id 62, which is outside them, it shows the name, the reading, the short meaning and the source badge, and the line `history_locked`. The purchase opens everything, and Restore brings it back on a fresh install.
18. The daily reminder arrives at the chosen time with that day's name, and permission is asked only when the reminder is turned on.
19. The app passes with the largest text size, with VoiceOver, and in both themes.

## 21. Numbers to measure and report to the owner

Do not guess these. Measure them on the finished app and write them in `OWNER-TODO.md`.

1. How large is the app download with all present clips and the music?
2. How long does Play all last for the verified names at count 3 and Normal pace? And with Listen only?
3. How long does a cold start take on the oldest supported iPhone?
4. How much battery does one hour of prayer with the screen locked use?
5. How many names have sound, and how many are still waiting, for each `voice` value?

## 22. Before the app goes public

These need people. List them in `OWNER-TODO.md`.

- A specialist proofreads the original spellings. Some names from Arde'et and the Prayer of Peter carry a "(?)".
- A native speaker checks the `say_it` guides. About 390 were made by rule and carry no stress marks.
- A deacon or priest listens to the Ge'ez clips.
- Greek: the `say_it` guides follow the pronunciation taught in schools, and a modern Greek voice sounds a little different. The owner chooses one, and the guides or the recordings are brought into line.
- The owner proofreads the Amharic screen words, the About page and the privacy text.
- The Bible summaries in section 12 are read against a Bible, verse by verse.
- The music is owned or licensed by the owner.
- A name from another old book can receive the Verified source badge later, after its spelling has been checked against the original book. Change `verified` to `yes` for that row in the data file. The app needs no other change.
