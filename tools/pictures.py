#!/usr/bin/env python3
"""Sirr: Arabic's pictures: the prompts for every picture, which words get one, and the English task
each phrase card asks. Plain data: tools/build_data.py merges it into Data.lua.

- SCENES: one scene picture per Egyptian speaking contract (lesson id -> what the picture shows);
  every one of them (e1-e14) is a situation. Every phrase card of that contract shows it. Reading and
  script contracts (s*, g*, v9) get none.
- WORDS: single words of the course that can be drawn plainly (how the word is said, the course's
  transliteration -> what the picture shows), each drawn alone on a plain cream background. A word's
  own picture replaces its contract's scene.
- TASKS: for every phrase of a scene contract (how it's said -> the English task): the situation and
  what to say, without copying the meaning word for word. A say card asks with it instead of the meaning.

WORDS and TASKS are keyed by the course's transliteration ("ʿayza ʾahwa, law samaḥt"), not the item
id, because the ids are vowelled Arabic script, too easy to mistype; check() maps each to exactly one
item and stops on any that doesn't.

Rules for the content:
  - Rose is a woman: in every scene she is HEROINE, the same learner each time (the same woman as in
    Sirr: Spanish's pictures, dressed modestly for Cairo).
  - Scenes are everyday Cairo (a coffee house, a market, a taxi, a home), everyone in modest everyday
    clothes. The guild scene shows her at a computer at home: never WoW's art, characters or logos.
  - No text in any picture, Arabic or any other (STYLE says so at the start of every prompt, NO_TEXT
    again at its end).
  - A task is English, one or two short sentences, and keeps the course's rule: what Rose says is a
    woman's form, so a task for a phrase said to a man or a woman names who she's talking to. Within
    a contract no two tasks may fit the same phrase: set clearly different situations and name what
    sets each apart (to a man or a woman, the quick or the warmer form). Never "answer in one word"
    alone: say which word ("Say you went, in one word").
  - An item with its own word picture shows THAT picture on its card instead of the scene, so its task
    must be about what the picture shows (wāḥid/itnēn/talāta: oranges). Every WORDS key that also has a
    TASK must be in MATCHED, checked by hand (tests/run.py fails otherwise). Scenes never show a count
    (no digit, "finger", "holds up", "count"): one scene serves every phrase of its contract.
  - No word picture for a count above 3: image models miscount, and the picture would contradict the card.
  - A picture never names a thing that usually carries writing (calendar, menu, sign, price tag, clock,
    coin, screen, computer, phone, headset, controller, book, bottle, number plate ...) without saying
    it's plain, blank, unlabelled or unbranded.

Picture keys (the texture's file name, Pictures/<key>.tga): a scene's key is its lesson id ("e6");
a word's is "w_" and its transliteration in plain ASCII ("w_qala" for qalʿa: a file name every system takes).
Only pictures whose texture file exists are listed in Data.lua: until then, cards show no picture.

    python3 tools/pictures.py --missing     JSON list of the pictures with no texture yet:
                                            [{"key", "kind": "scene" | "word", "prompt"}]

Textures are made from 1024 px PNGs in art-src/ (not committed; these prompts remake them) with the
core's script:  python3 $SIRR_CORE/tools/make_textures.py art-src Pictures --scenes e1,e2,...
"""
import json, os, re, sys, unicodedata

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
sys.path.insert(0, HERE)
from course import LESSONS  # noqa: E402

PICTURES_DIR = os.path.join(ROOT, "Pictures")
TEXTURE_PATH = "Interface\\AddOns\\Sirr_Arabic\\Pictures\\"
SIZE = {"scene": 512, "word": 256}

STYLE = ("1950s retro American cartoon illustration, mid-century magazine-ad look, bold clean ink outlines, "
         "flat colours with light halftone texture, limited palette of mustard yellow, teal, cream and tomato red. "
         "No text, no letters, no Arabic or any other writing, no numbers, no signs with writing, no logos, no watermark.")

# the style's last sentence, said again at the end of every prompt (the last words weigh most)
NO_TEXT = STYLE[STYLE.index("No text"):]

# the same learner as Sirr: Spanish's (short dark curls, red blouse, mustard skirt), dressed modestly
HEROINE = ("a friendly woman in her thirties with short dark curled hair, a red blouse with elbow-length "
           "sleeves and a long mustard-yellow skirt")

# said after every scene
SETTING = "Everyday life in Cairo, Egypt; everyone wears modest everyday clothes."

# lesson id -> the situation. HEROINE is put in where the sentence says HEROINE.
SCENES = {
    "e1": "HEROINE waves hello to a smiling woman friend in a long dress and headscarf on a sunny Cairo street of sand-coloured buildings with wooden balconies and plain shutters, with no shop signs.",
    "e2": "HEROINE shakes hands with a smiling young woman at a friendly family gathering on a Cairo rooftop strung with plain paper lanterns, the Nile glinting in the distance.",
    "e3": "HEROINE, puzzled but cheerful, cups a hand to her ear while a fast-talking woman friend gestures across a small table in a Cairo coffee house, little swirl lines in the air between them.",
    "e4": "HEROINE holds open a carved wooden door for a smiling older man in a grey galabeya on a shady Cairo side street, her other hand on her heart in a polite greeting.",
    "e5": "HEROINE hands a coin with a plain face to a smiling seller at a fruit stall piled with mangoes and oranges, with no price tags, in a busy Cairo market, her other hand open and ready to take the fruit.",
    "e6": "HEROINE sits at a small round metal table in a traditional Cairo coffee house with no signs or menus, while a cheerful waiter in a white shirt sets down a small coffee cup and a glass of tea, men chatting at other tables behind her.",
    "e7": "HEROINE sits at a cosy kitchen table in a Cairo flat, yawning, a plain game controller with blank buttons and a plate of flatbread in front of her, pushing a coffee cup away with a little grimace.",
    "e8": "HEROINE stands in a sunny Cairo square with a fountain and palm trees, one hand raised as she asks a friendly older woman in a long dress and headscarf something, looking curious.",
    "e9": "HEROINE asks a friendly passer-by in a shirt and trousers for directions on a Cairo street corner; he points down the road toward a distant metro entrance shown only as a plain archway with no sign.",
    "e10": "HEROINE glances at a big round wall clock with plain tick marks only and no numbers, in a sunny Cairo kitchen with a window onto distant minarets, a small glass of tea in her hand.",
    "e11": "HEROINE sits on a sofa in a Cairo living room with a plain video game controller with blank buttons, smiling at a woman friend beside her, a sunny balcony door behind them.",
    "e12": "HEROINE tells a laughing woman friend a story at a coffee-house table in the evening, gesturing back over her shoulder, a crescent moon over the minarets outside the window.",
    "e13": "HEROINE stretches and yawns happily on a sofa in a Cairo flat after a long day as a woman friend arrives at the open door with a bunch of flowers.",
    "e14": "HEROINE sits at a plain unbranded home computer in her Cairo flat wearing a plain headset with no logos, cheering with a raised fist; its plain screen shows an original storybook-style fantasy picture of a knight and a dragon at a castle gate.",
}

# how the word is said -> the subject, drawn alone on a plain cream background
WORDS = {
    "bāb": "a tall carved wooden front door with a round brass knocker",
    "bint": "a smiling little girl with two braids in a yellow dress",
    "bayt": "a small cosy house with a flat roof, a wooden door and two windows",
    "tīn": "a few ripe purple figs, one of them cut open",
    "tāj": "a golden crown set with red jewels",
    "khubz": "a round, puffy loaf of flatbread",
    "baḥr": "blue sea waves under a sunny sky, a small sailing boat with a plain sail far off",
    "dajāj": "a plump hen standing proudly",
    "zayt": "a plain unlabelled glass bottle of golden olive oil",
    "shāy": "a small clear glass of hot tea on a saucer, with a sprig of mint",
    "shams": "a big smiling sun with bright rays",
    "qamar": "a round full moon in a night sky with a few small stars",
    "sayf": "a single curved sword",
    "qalb": "a bright red heart shape",
    "fīl": "a friendly grey elephant with its trunk raised",
    "ʿayn": "a single wide-open eye with long lashes",
    "ṭabīb": "a smiling man doctor in a white coat with a stethoscope",
    "warda": "a single red rose with green leaves",
    "māʾ": "a clear glass of water",
    "khanjar": "a single curved dagger with a jewelled handle",
    "tinnīn": "a friendly green dragon with small wings",
    "qalʿa": "a stone castle with towers on a hill",
    "dhahab": "a small heap of shiny gold coins with plain faces",
    "wāḥid": "exactly one orange, nothing else",
    "itnēn": "exactly two oranges in a row, nothing else",
    "talāta": "exactly three oranges in a row, nothing else",
}

# Words that also have a task, each checked by a person: the task is about what the picture shows.
# An item with its own word picture shows THAT picture on its card instead of the contract's scene, so a
# new word + task pair must be added here only after confirming the two agree (tests/run.py enforces it).
# wāḥid / itnēn / talāta: pictures of 1 / 2 / 3 oranges; tasks: 1 / 2 / 3 oranges from the fruit seller.
MATCHED = {"wāḥid", "itnēn", "talāta"}

# how the phrase is said -> the English task on its say card
TASKS = {
    # e1: hello, how are you?
    "ahlan": "Your friend Mona walks into the café. Greet her with the short, warm everyday word.",
    "izzayyik?": "You run into your friend Mona in the street. Ask her how she's doing.",
    "izzayyak?": "Your neighbour Karim waves from his balcony. Ask him how he's doing.",
    "kwayyisa, il-ḥamdu lillāh": "Mona asks how you are. Tell her you're well, and give the credit to God.",
    "w-inti?": "You've told Mona how you are. Now turn the question back to her.",
    "is-salāmu ʿalēkum": "You step into a shop full of older neighbours. Greet them all with the respectful greeting that works at any hour.",
    "ṣabāḥ il-khēr": "It's eight in the morning and you walk into the bakery. Greet the baker first.",
    "ṣabāḥ in-nūr": "The doorman greets you first with a morning greeting. Give the reply that answers it.",
    "maʿa s-salāma": "The visit is over and you're at Mona's door. Take your leave.",
    # e2: who you are
    "ismi Rōz": "A woman at the party asks who you are. Tell her what you're called.",
    "ismik ʾēh?": "You've been chatting with a woman at a wedding. Find out what she's called.",
    "ismak ʾēh?": "A young man sits next to you on the bus and starts talking. Find out what he's called.",
    "inti minēn?": "Your new friend has an accent you can't place. Ask her what country she comes from.",
    "ana batʿallim ʿarabi": "Mona speaks to you very fast. Explain that you're still a student of the language.",
    "ʿandi wilād": "Mona asks about your family at home. Say you have little ones, using the 'I have' phrase.",
    "furṣa saʿīda": "Mona introduces you to her sister. Say the polite line you use on meeting someone new.",
    "ana kamān": "Someone tells you they're glad to have met you. Say the feeling is mutual, in two words.",
    # e3: keep the talk going
    "mish fahma": "A man at the market says something you can't follow at all. Tell him it's lost on you.",
    "mumkin tiʿīd?": "The taxi driver says something you didn't catch. Ask him to repeat it.",
    "bir-rāḥa, law samaḥt": "The shopkeeper is talking a mile a minute. Ask him nicely to slow down.",
    "yaʿni ʾēh?": "Mona uses a word you've never heard. Ask her to explain it.",
    "izzāy aʾūl da bil-ʿarabi?": "You point at something and don't know its name. Ask Mona for the Arabic word for it.",
    "mish ʿarfa": "A tourist asks you the way to a museum and you have no idea. Admit it.",
    "aywa": "Mona asks if you want to come along. Say a plain one-word yes.",
    "laʾ": "Mona asks if you're tired. You aren't: say a plain one-word no.",
    "māshi": "Mona suggests meeting at six. Agree to the plan with the relaxed 'okay, fine'.",
    "shwayya shwayya": "You apologise for your Arabic and Mona encourages you. Say you're getting there gradually.",
    # e4: please, thanks, sorry
    "law samaḥt": "You need the waiter, a man, to come over. Get his attention politely.",
    "law samaḥti": "A woman is blocking the narrow shop aisle. Ask her politely to let you by.",
    "shukran": "A stranger holds the door for you. Give the quick, everyday thanks.",
    "mutshakkira": "Your neighbour carried your heavy shopping upstairs. Thank her more warmly, in your own woman's form.",
    "ʿafwan": "Mona thanks you for the ride. Tell her it was nothing.",
    "ʾasfa": "You bump into someone on a crowded pavement. Apologise, in your own woman's form.",
    "maʿlesh": "A friend spills a little tea on your table and apologises. Tell her not to worry about it.",
    "itfaḍḍal": "You're holding the door and an older man is waiting. Wave him through first.",
    "itfaḍḍali": "Mona asked for her cup and you're holding it out to her. Offer it to her.",
    # e5: numbers
    "wāḥid": "You want 1 orange from the fruit seller. Tell him how many.",
    "itnēn": "You want 2 oranges for you and a friend. Tell the seller how many.",
    "talāta": "You want 3 oranges for the trip home. Tell the seller how many.",
    "arbaʿa": "Your table at the restaurant is for 4 people. Tell the waiter how many.",
    "khamsa": "The mangoes cost 5 pounds a kilo. Tell your friend the price.",
    "sitta": "The party starts at 6. Tell Mona the hour.",
    "sabʿa": "Your flat is on floor 7. Tell the visitor which floor.",
    "tamanya": "You need 8 oranges. Tell the fruit seller how many.",
    "tisʿa": "Your raid group has 9 players. Tell the guild how many.",
    "ʿashara": "The falafel sandwiches cost 10 pounds each. Tell your friend the price.",
    # e6: at the café
    "ʿayza ʾahwa, law samaḥt": "You sit down at the coffee house and the waiter comes over. Order a coffee politely, in your own woman's form.",
    "shāy bi-laban": "You'd rather have tea today, and you like it milky. Order it.",
    "min ghēr sukkar": "The waiter reaches for the sugar bowl. Tell him you want your drink with none of it.",
    "mayya": "It's hot and you're parched. Ask the waiter for the plainest drink of all, in one word.",
    "ʿēsh": "Your plate of beans needs something to scoop with. Ask for the flatbread, in one word.",
    "bikām?": "You point at a pastry in the café's glass case. Ask its price.",
    "il-ḥisāb, law samaḥt": "You've finished your coffee at your table. Ask the waiter politely to bring the check.",
    # e7: want, like, have
    "ana ʿayza anām": "It's past midnight and your friends want one more game. Say what you'd like to do instead: sleep.",
    "baḥibb il-alʿāb": "A new friend asks about your hobbies. Tell her gaming is your thing.",
    "mabaḥibbish il-ʾahwa": "Mona offers you a cup of coffee. Tell her it's a drink you don't enjoy.",
    "ʿandi suʾāl": "The teacher finishes explaining. Raise your hand: there's something you want to ask.",
    "maʿandīsh waʾt": "A friend wants to chat, but you're about to miss your bus. Say you're short on time.",
    "fī mayya?": "You're parched after the walk and your host is in the kitchen. Ask whether the house has something to drink from the tap.",
    "mish mushkila": "Mona asks if she can bring her cousin to game night. Say it's absolutely fine with you.",
    # e8: asking questions
    "ʾēh?": "Mona says she has a surprise for you. Ask what it is, with one word.",
    "mīn?": "Someone knocks at the door. Ask who it is, with one word.",
    "fēn?": "Mona says she lost her keys. Ask where, with one word.",
    "imta?": "Mona says there's a party. Ask when, with one word.",
    "izzāy?": "Mona fixed your bike in a minute. Ask how, with one word.",
    "lēh?": "Mona says she's leaving early. Ask the reason, with one word.",
    "kām?": "Mona says she has cats at home. Ask how many, with one word.",
    "fēn il-ḥammām?": "You're at a restaurant and need the restroom. Ask where to find it.",
    "inti rayḥa fēn?": "Mona is putting on her shoes in a hurry. Ask where she's off to.",
    # e9: finding your way
    "ʿala ṭūl": "A tourist asks the way to the metro. It's ahead, with no turns: tell her to keep going.",
    "yimīn": "Your taxi driver must turn right at the next corner. Tell him which way, in one word.",
    "shimāl": "Your taxi driver must turn left at the next corner. Tell him which way, in one word.",
    "ʾurayyib": "A tourist asks if the hotel is a long walk. It's just around the corner: say so.",
    "biʿīd": "Someone asks if they can walk to the airport. It's miles away: say so.",
    "hina": "Mona is looking for you in the crowd. Wave and call out where you're standing.",
    "hināk": "Someone asks where the bus stop is. Point across the square and tell her.",
    "il-mitro fēn?": "You're lost and need the underground train. Ask a passer-by where the station is.",
    # e10: today, tomorrow, now
    "innahārda": "Mona asks when the party is. It's this very day: answer.",
    "bukra": "Mona asks when you'll play together. It's the day after this one: answer.",
    "imbāriḥ": "Someone asks when you went to the market. It was the day before this one: answer.",
    "dilwaʾti": "Mona asks when you want to leave. Answer: this very moment.",
    "baʿdēn": "A friend wants to chat while you're busy. Tell her you'll talk afterwards.",
    "is-sāʿa kām?": "Your watch has stopped and you need to know the hour. Ask a friend.",
    "in shāʾ allāh": "Mona hopes to see you at the wedding next week. Answer the Egyptian way, leaving it in God's hands.",
    # e11: I play, I'll play
    "balʿab kull yōm": "A friend asks how often you game. Tell her it's daily.",
    "bitilʿabi ʾēh?": "A new friend says she's a gamer. Ask which games she plays.",
    "batkallim ʿarabi shwayya": "Someone asks if you speak Arabic. Say yes, but only a bit.",
    "bashtaghal": "Someone asks what you do during the day. Answer with the one-word verb: you work.",
    "halʿab bukra": "Your guild asks if you'll join tonight. You can't, but say you're planning to play the next day.",
    "mabalʿabsh": "Someone invites you to a game of football. Tell them it's not something you play.",
    # e12: what did you do?
    "ruḥt": "Mona asks if you made it to the concert. Say you went, in one word.",
    "shuft": "Mona asks if you caught the new film. Say you saw it, in one word.",
    "kalt": "Mona asks if you've had lunch. Say you ate, in one word.",
    "liʿibt": "Someone asks what you did last night. Say you played, in one word.",
    "ʿamalti ʾēh innahārda?": "Mona just got home. Ask how she spent her day.",
    "maruḥtish": "Mona asks how the party was. You skipped it: say so.",
    # e13: how you feel
    "ana taʿbāna": "You yawn after a long day at work. Say how you feel.",
    "ana mabsūṭa": "Mona asks how you are on your birthday. You're beaming: tell her.",
    "ana gaʿāna": "Your stomach is growling. Tell Mona.",
    "ana zahʾāna": "The queue has gone on forever with nothing to do. Tell your friend how you feel.",
    "ḥilw ʾawi": "Mona shows you a beautiful embroidered dress. Admire it.",
    "waḥashtīni": "Mona is back after a month away. Tell her how empty the days felt without her.",
    # e14: playing together
    "yalla": "The whole group is ready at the dungeon door. Rally them to move.",
    "istanna": "Ahmed is running ahead while you're still selling loot. Ask him to hold on.",
    "khalāṣ": "You've finished repairing your gear. Tell Ahmed you're all done.",
    "ana gayya": "Ahmed calls you over to the dungeon door. Tell him you're on your way.",
    "gāmid!": "Ahmed shows off a rare mount. Tell him it's really cool, in one word.",
    "mumkin nilʿab sawa?": "You meet a friendly player in town. Ask if the two of you can team up.",
    "buṣṣ!": "A rare monster appears behind Ahmed. Get him to turn and see it, in one word.",
}

# a meaning that counts above 3 (no word picture for those)
COUNT_ABOVE_3 = re.compile(r"\b(four|five|six|seven|eight|nine|ten|[4-9]|\d\d+)\b", re.I)


def _items(kinds):
    """how it's said -> [(item id, meaning)] for the course's items of these kinds (a phrase: p rows;
    a word: w rows), in course order."""
    out = {}
    for L in LESSONS:
        rows = (L.get("p", []) if "P" in kinds else []) + (L.get("w", []) if "W" in kinds else [])
        for row in rows:
            out.setdefault(row[1], []).append(("W:" + row[0], row[2], L["id"]))
    return out


def _one(table, said):
    """The single item id for a transliteration, or None (none, or two different items)."""
    ids = {iid for iid, _m, _l in table.get(said, [])}
    return ids.pop() if len(ids) == 1 else None


def task_ids():
    """item id -> task (only for transliterations that name one phrase)."""
    phrases = _items("P")
    return {_one(phrases, said): task for said, task in TASKS.items() if _one(phrases, said)}


def word_ids():
    """item id -> picture key for every word picture."""
    both = _items("PW")
    return {_one(both, said): word_key(said) for said in WORDS if _one(both, said)}


def meaning_of(said):
    rows = _items("PW").get(said)
    return rows[0][1] if rows else ""


def word_key(said):
    """A word's picture key: "w_" and its transliteration in plain ASCII (qalʿa -> w_qala)."""
    s = unicodedata.normalize("NFKD", said.lower().replace("ʿ", "").replace("ʾ", ""))
    s = "".join(c for c in s if not unicodedata.combining(c))
    return "w_" + re.sub(r"[^a-z0-9]+", "_", s).strip("_")


def kind(key):
    """"scene" or "word" for a picture key."""
    return "word" if key.startswith("w_") else "scene"


def keys():
    """Every picture key, scenes first: [(key, kind, subject)]."""
    out = [(lesson, "scene", text) for lesson, text in SCENES.items()]
    out += [(word_key(said), "word", text) for said, text in WORDS.items()]
    return out


def check():
    """Every SCENES key a speaking lesson, every TASKS key one phrase of a scene lesson, every WORDS
    key one single-word item, keys unique; else exits naming the bad key."""
    speak = {L["id"] for L in LESSONS if L["u"] == 0}
    bad = ["SCENES %s: no such speaking lesson" % k for k in SCENES if k not in speak]
    phrases, both = _items("P"), _items("PW")
    for said in TASKS:
        rows = phrases.get(said, [])
        if not _one(phrases, said):
            bad.append("TASKS %s: names %s" % (said, "no phrase" if not rows else "two phrases"))
        elif not any(lesson in SCENES for _i, _m, lesson in rows):
            bad.append("TASKS %s: its contract has no scene" % said)
    for said in WORDS:
        iid = _one(both, said)
        if not iid:
            bad.append("WORDS %s: names %s" % (said, "no item" if not both.get(said) else "two items"))
        elif " " in iid:
            bad.append("WORDS %s: not a single word" % said)
    ks = [k for k, _, _ in keys()]
    bad += ["picture key %s is used twice" % k for k in sorted(set(ks)) if ks.count(k) > 1]
    if bad:
        sys.exit("tools/pictures.py: " + "; ".join(bad))


def prompt(key):
    """The full prompt for a picture key: STYLE, then the scene (with HEROINE and the Cairo setting)
    or the word on cream, ending with the style's no-text line again."""
    if key in SCENES:
        return "%s %s %s %s" % (STYLE, SCENES[key].replace("HEROINE", HEROINE[0].upper() + HEROINE[1:]), SETTING, NO_TEXT)
    for said, text in WORDS.items():
        if word_key(said) == key:
            return "%s %s, drawn in the centre on a plain cream background, nothing else in the picture. %s" % (
                STYLE, text[0].upper() + text[1:], NO_TEXT)
    raise KeyError(key)


def has_texture(key):
    return os.path.isfile(os.path.join(PICTURES_DIR, key + ".tga"))


def existing():
    """The picture keys whose texture file exists, in keys() order."""
    return [k for k, _, _ in keys() if has_texture(k)]


def missing():
    return [{"key": key, "kind": k, "prompt": prompt(key)} for key, k, _ in keys() if not has_texture(key)]


if __name__ == "__main__":
    if sys.argv[1:] == ["--missing"]:
        print(json.dumps(missing(), ensure_ascii=False, indent=1))
    else:
        sys.exit(__doc__)
