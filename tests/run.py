# Runs Sirr: Arabic against the fake game, with the core loaded first (Lua 5.1, like the game).
#   python3 tests/run.py                       (the core from ../Sirr)
#   SIRR_CORE=/path/to/Sirr python3 tests/run.py
# Loads the core's files in its toc order (with the core's tests/mocks.lua), fires the core's
# ADDON_LOADED as the game does, then loads this module's files in its toc order, then tests/tests.lua.
# Then again in a new fake game with a Sirr 1.x save (tests/old_save_data.lua): tests/old_save.lua.
# Prints one line per check; any line with FAILED or Error means something broke.
import os, sys
from lupa.lua51 import LuaRuntime

HERE = os.path.dirname(os.path.abspath(__file__))
ADDON = os.path.dirname(HERE)  # the repository is the addon folder
CORE = os.path.abspath(os.environ.get("SIRR_CORE") or os.path.join(ADDON, "..", "Sirr"))
if not os.path.isfile(os.path.join(CORE, "Sirr_Forever.toc")):
    sys.exit("The core isn't at %s: clone Sirr next to this folder, or set SIRR_CORE" % CORE)


def toc_files(folder, toc):
    text = open(os.path.join(folder, toc), encoding="utf-8").read()
    return [l.strip() for l in text.splitlines() if l.strip().endswith(".lua") and not l.startswith("#")]


def boot(saved=None, pictures=None):
    """A fresh fake game: the core loaded and its ADDON_LOADED fired (with SirrDB as saved, Lua
    source, or none), then this module's files. -> the runtime, its loader, the core's ns, the module's."""
    lua = LuaRuntime(unpack_returned_tuples=True)
    # Lua's print and Python's print share one output: both write whole lines at once, so on
    # GitHub's servers (other buffer sizes) a line is never split by the other's output.
    sys.stdout.reconfigure(line_buffering=True)
    lua.execute('io.stdout:setvbuf("line")')
    load = lua.eval("function(src, name) local f, e = loadstring(src, '@' .. name); if not f then error(e) end; return f end")
    load(open(os.path.join(CORE, "tests", "mocks.lua"), encoding="utf-8").read(), "mocks.lua")()
    G = lua.globals()
    G.MOCK.addonDirs.Sirr = CORE
    G.MOCK.addonDirs.Sirr_Arabic = ADDON
    core = lua.table()
    for f in toc_files(CORE, "Sirr_Forever.toc"):
        load(open(os.path.join(CORE, f), encoding="utf-8").read(), "Sirr/" + f)("Sirr", core)
    # as in the game: the core's ADDON_LOADED (and its LOADED signal: the minimap button ...) comes
    # before a module that depends on it is loaded, so the module registers into a running core
    G.SirrDB = None
    if saved:
        load(saved, "saved.lua")()
    G.MOCK.Fire("ADDON_LOADED", "Sirr")
    G.CORE_READY_FIRST = G.SirrMinimapButton is not None and (saved is not None or len(list(G.SirrDB["lang"].keys())) == 0)
    ar = lua.table()
    for f in toc_files(ADDON, "Sirr_Arabic_Forever.toc"):
        load(open(os.path.join(ADDON, f), encoding="utf-8").read(), f)("Sirr_Arabic", ar)
        if f == "Data.lua" and pictures is not None:  # a test's own picture list, as if textures existed
            ar["DATA"]["pictures"] = lua.table_from(pictures)
    return lua, load, core, ar


# The pictures (tools/pictures.py): its keys name real lessons and items (else it exits here), every
# listed texture file is a power-of-two picture of its size, and the prompts keep to the rules.
# (Data.lua's tasks and picture lists are compared with pictures.py in tests.lua: rebuilding needs
# HarfBuzz, which the tests don't.)
import re  # noqa: E402
sys.path.insert(0, os.path.join(ADDON, "tools"))
import pictures  # noqa: E402
pictures.check()
bad = []
for key in pictures.existing():
    from PIL import Image
    try:
        with Image.open(os.path.join(ADDON, "Pictures", key + ".tga")) as img:
            want = pictures.SIZE[pictures.kind(key)]
            if img.size != (want, want):
                bad.append("%s is %dx%d, not %d" % (key, img.size[0], img.size[1], want))
    except Exception as e:  # noqa: BLE001
        bad.append("%s: %s" % (key, e))
print(("ok  " if not bad else "FAILED  ") + "every listed picture is a texture of a power-of-two size " + ", ".join(bad))
counts = [w for w in pictures.WORDS if pictures.COUNT_ABOVE_3.search(pictures.meaning_of(w))]
print(("ok  " if not counts else "FAILED  ") + "no word picture of a count above 3 " + ", ".join(counts))
WRITING = (r"\b(calendars?|menus?|signs?|price tags?|screens?|computers?|monitors?|laptops?|phones?|headsets?|controllers?"
           r"|notebooks?|books?|newspapers?|posters?|labels?|boards?|keyboards?|clocks?|coins?|banknotes?|tickets?"
           r"|bottles?|packets?|number plates?|licen[cs]e plates?|meters?)\b")
SAFE = r"\b(plain|blank|unbranded|unlabelled|no|without|empty)\b"
unsafe = []
for key, _k, text in pictures.keys():
    for clause in re.split(r"[,;:.]", text):
        if re.search(WRITING, clause, re.I) and not re.search(SAFE, clause, re.I):
            unsafe.append("%s: %s" % (key, clause.strip()))
print(("ok  " if not unsafe else "FAILED  ") + "pictures say every thing that could carry writing is plain or blank " + " | ".join(unsafe))
noText = pictures.NO_TEXT.startswith("No text") and "Arabic" in pictures.NO_TEXT and all(
    pictures.prompt(k).startswith(pictures.STYLE) and pictures.prompt(k).endswith(pictures.NO_TEXT) for k, _, _ in pictures.keys())
print(("ok  " if noText else "FAILED  ") + "every prompt starts with the style and ends with its no-text line (no Arabic or any writing)")
modest = all("modest" in pictures.prompt(k) and "Cairo" in pictures.prompt(k) for k in pictures.SCENES)
print(("ok  " if modest else "FAILED  ") + "every scene is everyday Cairo, everyone in modest everyday clothes")
safeNames = all(re.fullmatch(r"(e\d+|w_[a-z0-9_]+)", k) for k, _, _ in pictures.keys())
print(("ok  " if safeNames else "FAILED  ") + "picture keys are safe file names (lesson ids, w_ + plain ASCII)")
registers = "pictures = ns.DATA.pictures" in open(os.path.join(ADDON, "Arabic.lua"), encoding="utf-8").read()
print(("ok  " if registers else "FAILED  ") + "Arabic.lua registers ns.DATA.pictures (the textures Data.lua lists)")
# scenes never show a count (a say card for 4..10 would hint the answer); a word that also has a task
# must be in pictures.MATCHED, the hand-checked pairs whose task is about what the picture shows
COUNT = r"\d|finger|holds? up|\bcount(s|ed|ing)?\b"
countSelf = bool(re.search(COUNT, "she counts coins", re.I)) and not re.search(COUNT, "at the counter", re.I)
print(("ok  " if countSelf else "FAILED  ") + "the count check matches \"she counts coins\", not \"counter\"")
countWords = [k for k, t in pictures.SCENES.items() if re.search(COUNT, t, re.I)]
print(("ok  " if not countWords else "FAILED  ") + "no scene prompt shows a count (digit, finger, holds up, count) " + ", ".join(countWords))
paired = {w for w in pictures.WORDS if w in pictures.TASKS}
matched = set(getattr(pictures, "MATCHED", None) or ())
unchecked = sorted(paired - matched)
stale = sorted(matched - paired)
print(("ok  " if not unchecked and not stale else "FAILED  ") + "every word picture with a task is in pictures.MATCHED (check the task is about the picture) " + ", ".join(unchecked + stale))
picsOk = registers and countSelf and not countWords and not unchecked and not stale and not bad and not counts and not unsafe and noText and modest and safeNames

lua, load, core, ar = boot()
G = lua.globals()
G.PIC_SCENES = lua.table_from(sorted(pictures.SCENES))
G.PIC_WORDS = lua.table_from(pictures.word_ids())
G.PIC_TASKS = lua.table_from(pictures.task_ids())
G.PIC_LISTED = lua.table_from({k: True for k in pictures.existing()})
mine = toc_files(ADDON, "Sirr_Arabic_Forever.toc")
# for the "without the core" check: the module's files, and a loader for them
G.MODULE_FILES = lua.table_from(mine)
G.MODULE_LOAD = lambda f: load(open(os.path.join(ADDON, f), encoding="utf-8").read(), f)
failed = load(open(os.path.join(HERE, "tests.lua"), encoding="utf-8").read(), "tests.lua")(core, ar)

# the registered language holds the textures Data.lua lists: boot once with a picture injected after Data.lua
PICPATH = "Interface\\AddOns\\Sirr_Arabic\\Pictures\\e1"
_l, _ld, _core, _ar = boot(pictures={"e1": PICPATH})
_def = _core["LANG"]["ar"]
regOk = _def is not None and _def["pictures"] is not None and _def["pictures"]["e1"] == PICPATH
print(("ok  " if regOk else "FAILED  ") + "the registered language holds the module's pictures")
picsOk = picsOk and regOk

# a player's save from Sirr 1.x (Arabic only, before languages), loaded by the core before the module
lua, load, core, ar = boot(open(os.path.join(HERE, "old_save_data.lua"), encoding="utf-8").read())
failed = load(open(os.path.join(HERE, "old_save.lua"), encoding="utf-8").read(), "old_save.lua")(core, ar) or failed
sys.exit(1 if failed or not picsOk else 0)
