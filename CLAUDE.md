# Names of Jesus: notes for Claude

- The brief is `docs/build-document.md`. Follow it. Do not invent names, meanings, Bible text or Amharic text.
  A missing screen word: write the English, mark the Amharic `TODO-AM` in `Core/Words.swift`, list it in `OWNER-TODO.md`.
- No third-party libraries, no analytics, no network calls, no account. The app is fully offline.
- `Core/` is plain Swift (Foundation only) and must keep compiling on Linux. Its tests run with `swift test`.
  `Tests/CoreTests.swift` runs on Linux and on the simulator; `Tests/AppTests.swift` only on the simulator.
- There is no Mac here. The app is compiled only by GitHub Actions (`.github/workflows/ci.yml`).
  Check syntax locally with `swiftc -frontend -parse` in the `swift:6.0-noble` Docker image.
- Mac minutes are costly (x10). Simulator tests run only when the commit message contains `[tests]`
  or the workflow is started by hand. Batch changes; do not push many small commits.
- `Core/Words.swift` and `Core/AboutText.swift` were generated from the tables in the build document.
  If the document's words change, regenerate them rather than editing by hand.
- Values the owner may change live in `Core/AppConfig.swift` (and the bundle identifier also in `project.yml`).
- Real sound clips are committed under `Resources/audio/`. Placeholders are made in CI and never committed.
- The owner is not a programmer. Write to her in plain words.
- The `owner_amharic` provider in `tools/make_audio/providers.py` calls Kinbir and spends her credits.
  Never run it without her say.
