The app's sound files live here, in the layout of section 9 of docs/build-document.md:

  original/{id}.m4a        the name in its original language
  meaning_en/{id}.m4a      the short line in English
  meaning_am/{id}.m4a      the short line in Amharic
  category_en/{n}.m4a      the category titles
  category_am/{n}.m4a
  common/amen_en.m4a, common/amen_am.m4a
  music/                   the owner's music and music.json

Real clips are committed here. Any clip that is missing is filled with a placeholder
when the app is built on GitHub; placeholders are never committed.
See tools/make_audio/README.md.
