# make_audio

Plans, makes, imports and checks the app's sound files. Python 3 only, plus `ffmpeg`
(or `afconvert` on a Mac). Run every command from the project folder.

```bash
python3 tools/make_audio/make_audio.py plan
```

Writes `audio_jobs.csv`: one line for each of the 1875 clips, with its path, kind, id, the text to
speak, the voice, the provider, the `say_it` hint, whether a person is needed, and whether the clip
is an English stand-in.

```bash
python3 tools/make_audio/make_audio.py make --provider placeholder
```

Makes every clip that is missing. Each distinct text is made once and copied. Add `--kind meaning_am`,
`--only Greek`, `--limit 10` or `--dry-run` to narrow it.

```bash
python3 tools/make_audio/make_audio.py import recordings/ --kind original
```

Takes a folder of recordings made by people, named by id (`12.wav`, `12.mp3`), and puts them in the
right format and place.

```bash
python3 tools/make_audio/make_audio.py check
```

Reports missing clips by voice, and clips that are too long, silent or uneven in loudness.

## Providers

| Name | What it is |
|------|------------|
| `placeholder` | Test clips. Robot speech when `espeak-ng` is installed, soft tones without it. Used by the build on GitHub for every clip that has no real sound yet. Never commit these. |
| `owner_amharic` | Your own Amharic voice: Kinbir. Makes the Ge'ez names, the Amharic short lines, the Amharic category titles and "አሜን". |
| `general` | The other languages. Empty: fill in `speak` in `providers.py` for the voice service you choose. |

### Using your Kinbir voice

Each clip is one Kinbir voiceover and uses Kinbir credits. Count first:

```bash
python3 tools/make_audio/make_audio.py make --provider owner_amharic --dry-run
```

Then set your access code in the terminal (never in a file) and try a few:

```bash
export KINBIR_ACCESS_CODE=your-code
```

```bash
python3 tools/make_audio/make_audio.py make --provider owner_amharic --kind category_am
```

This provider was written from the Kinbir app's own requests and has not been run against the
live server yet. Try the 14 category titles first and listen to them.

Real clips go in `Resources/audio/` and are committed. The app reads the folders at launch, so
adding or replacing a clip needs no change to the app.

## Music

Put the tracks in `Resources/audio/music/` with a file `music.json`:

```json
[
  { "id": "dawn", "title_en": "Dawn", "title_am": "ንጋት", "file": "dawn.m4a" }
]
```
