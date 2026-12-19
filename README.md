# Sirr: Arabic  ·  سِرّ

Learn to read, write and say Arabic inside **World of Warcraft: Forever**. *Sirr* means "secret":
the script is a secret you crack one contract at a time.

This is Sirr's Arabic module. It needs the **Sirr** addon ([Sirr](https://github.com/Roselaine1/Sirr)),
which has the book, the contracts, practice, the review deck and the settings.

## What it does

- **Two halves, side by side.** The course is 33 contracts from Zahra, a fence who trades in
  secrets. Speaking and reading contracts alternate, so you talk from day one:
  - **Speak: Egyptian Arabic** (14 contracts): what people actually say, in Egypt and in films and
    TV across the Arab world. Greetings, the phrases that rescue you ("I don't understand", "slowly,
    please"), the café, directions, time, verbs, feelings and guild chat. Each phrase shows its
    **formal written twin**, so you learn how it's spoken and how it's written.
  - **Read and write** (19 contracts): the script, then how standard written Arabic works.
- **Built on how languages are learned fastest.** Speaking is taught as whole phrases you can use
  straight away. Most practice is recall, not recognition: you see the English, **say the Arabic out
  loud**, then check and grade yourself. You **shadow** the voice (say it along with it, then
  alone), **role-play** conversations by picking your replies, and older phrases are mixed into
  every new test.
- **A quick round** on Sirr's Home page (8 cards, about 2 minutes): your due reviews first, mixed
  from every lesson, then the next contract's new phrases. There's a **speaking drill** too.
- **Pronunciation.** Phrases show how they're said, and **Say it with me (3x)** plays one three
  times for you to say along. The game's voices read Arabic the formal way, so where Egyptian
  differs, trust the transliteration (ج is said g; ق is a catch, and the voice is given a spelling
  that says it that way). Every letter has a tip on how to say it (with Spanish sounds where they help),
  every word shows how it's read, and **Letter by letter** breaks a word into its sounds.
- **The voice.** The game reads Arabic aloud with its own text-to-speech (the same one accessibility
  addons use), through an Arabic voice installed in Windows. Volume, speed, mute and the voice are in
  Settings. No Arabic voice yet? Settings shows how to add one: Windows Settings > Time & language >
  Speech > Manage voices > Add voices > Arabic, then restart the game. Without a voice the course still
  works; listening questions just don't come up.
- **Pictures and tasks.** Each speaking contract is getting a scene picture (a 1950s cartoon of you in
  Cairo: at a coffee house, in a market, asking the way, at your computer with the guild), and single
  words such as door, moon and dragon are getting their own; the pictures are on the way. When you
  practise saying a phrase, the card sets the scene in English ("The waiter reaches for the sugar
  bowl. Tell him you want your drink with none of it.") instead of just giving the meaning, and shows
  the meaning after you press Check. A card whose picture isn't there yet simply shows none.
- **Review deck.** Every fulfilled contract's letters and words go into a deck. Cards you get right
  come back later and later (1, 1, 2, 4, 8, 16, 32 days); cards you miss come back the next day.
- **Letters.** All 28 letters right to left, with their shapes, sounds and an example word.
- **Trace.** A tracing pad: hold the left mouse button and draw over a faint letter, in any of its
  four shapes. Undo, clear, and a guide you can turn off.
- **Dictionary.** Every word in the course; search by meaning or by how it's read ("kitab").
- XP, levels from Initiate to Master of the secret script, and a daily streak.

Everything is on the **minimap button** (click: the book; right-click: settings; drag it around
the minimap) or the game's AddOns menu by the minimap. The book fits any screen, a 4K TV
included, and **Window size** in Settings makes it bigger or smaller.

## How the Arabic shows up in WoW

WoW draws text with no Arabic support: letters don't join, vowel marks don't sit on their
letters, and everything runs left to right. So every Arabic word in the course is typeset before
release (with HarfBuzz and the Amiri font) and stored in the addon's font as one ready-made
symbol. The game only has to draw it. `tools/build_data.py` does this, from `tools/course.py`.

## Install and update (GitHub Desktop)

1. In GitHub Desktop, clone [Sirr](https://github.com/Roselaine1/Sirr) straight into
   `World of Warcraft\_forever_\Interface\AddOns\Sirr`.
2. Clone this repository straight into `AddOns\Sirr_Arabic` (the repository *is* the addon folder).
3. Restart the game. New files need a full restart, not just `/reload`.

Your old progress moves over by itself: it appears under Arabic and nothing is lost. Everything
is reachable with buttons (the minimap button, the book's tabs, Settings).

To update: **Fetch origin**, then **Pull origin** (in each repository), then restart the game (or
`/reload` if only `.lua` files changed).

## Changing the course

Edit `tools/course.py`, then run `python3 tools/build_data.py` (needs `pip install uharfbuzz fonttools`)
and `python3 tests/run.py` (needs `pip install lupa`, and Sirr cloned next to this folder, or
`SIRR_CORE=/path/to/Sirr`). `python3 tools/preview.py` draws every page as a picture in
`/tmp/sirr_preview`, without the game. `python3 tools/export_phrases.py` writes
every Egyptian phrase to a spreadsheet for a native speaker to check.

Pictures: `tools/pictures.py` holds the prompts (one style, the same heroine in every scene, no
writing in any picture), which words get a picture and every phrase's English task;
`python3 tools/pictures.py --missing` lists the pictures with no texture yet. Their 1024 px PNGs go in
`art-src/` (not committed), and `python3 $SIRR_CORE/tools/make_textures.py art-src Pictures --scenes e1,e2,...,e14`
makes `Pictures/*.tga`; then run `python3 tools/build_data.py`, which lists only the pictures whose file exists.

## Credits

- The font is made from **Amiri** (Copyright 2010-2022 The Amiri Project Authors), under the SIL
  Open Font License 1.1, renamed "Sirr Naskh": see `Fonts/OFL.txt`.
- Course written for Rose with Claude.

Author: Rose Laine. Licence: GPL-3.0 (the font: OFL 1.1).
