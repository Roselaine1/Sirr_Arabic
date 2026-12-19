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


def boot(saved=None):
    """A fresh fake game: the core loaded and its ADDON_LOADED fired (with SirrDB as saved, Lua
    source, or none), then this module's files. -> the runtime, its loader, the core's ns, the module's."""
    lua = LuaRuntime(unpack_returned_tuples=True)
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
    return lua, load, core, ar


lua, load, core, ar = boot()
G = lua.globals()
mine = toc_files(ADDON, "Sirr_Arabic_Forever.toc")
# for the "without the core" check: the module's files, and a loader for them
G.MODULE_FILES = lua.table_from(mine)
G.MODULE_LOAD = lambda f: load(open(os.path.join(ADDON, f), encoding="utf-8").read(), f)
failed = load(open(os.path.join(HERE, "tests.lua"), encoding="utf-8").read(), "tests.lua")(core, ar)

# a player's save from Sirr 1.x (Arabic only, before languages), loaded by the core before the module
lua, load, core, ar = boot(open(os.path.join(HERE, "old_save_data.lua"), encoding="utf-8").read())
failed = load(open(os.path.join(HERE, "old_save.lua"), encoding="utf-8").read(), "old_save.lua")(core, ar) or failed
sys.exit(1 if failed else 0)
