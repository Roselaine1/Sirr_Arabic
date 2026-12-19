-- Sirr: Arabic with a player's save from Sirr 1.x (tests/old_save_data.lua): tests/run.py fires the
-- core's ADDON_LOADED with it before this module loads, as the game does. One line per check.
local ns = ...
local M = MOCK
local failed = false
local function ok(cond, what)
    print((cond and "ok  " or "FAILED  ") .. what)
    if not cond then failed = true end
end

local AR = ns.LANG.ar
ok(AR and ns.Lang() == AR, "old save: Arabic registers into a core that loaded the old save first")
local db, p = SirrDB, SirrDB.lang and SirrDB.lang.ar
ok(p and p.xp == 140 and p.done.e1 and p.done.s1 and p.streak.n == 4 and p.streak.d == 20425 and p.traced == 7
    and p.known["ب"] == 3 and p.known["ت"] == 1, "old save: progress lands under lang.ar")
ok(p and p.srs["L:ب"].b == 2 and p.srs["L:ت"].d == 20420 and p.srs["W:أَب"].b == 3, "old save: the review cards (Arabic ids) land under lang.ar")
ok(p and p.srs["W:بَاب"] == nil, "old save: the broken card is dropped")
ok(db.xp == nil and db.done == nil and db.srs == nil and db.known == nil and db.streak == nil and db.traced == nil and db.v == 2,
    "old save: nothing left at the top level, and the save is marked migrated")
ok(db.set.voice == nil and db.set.voices.ar == "Microsoft Naayf - Arabic (Saudi)", "old save: set.voice becomes set.voices.ar")
ok(db.set.scale == 1.2 and db.set.volume == 55 and db.set.minimap.angle == 190 and db.set.rate == -3,
    "old save: settings stay (and new ones are filled in)")
ok(ns.P() == p and ns.DeckSize() == 3, "old save: Arabic's progress is the current one (" .. ns.DeckSize() .. " cards)")

-- Home and a pop quiz render
SirrMinimapButton:Click("LeftButton")
ok(SirrBook:IsShown() and ns.Book.Current() == "home" and table.concat(M.Texts(SirrBook), "\n"):find("Quick round", 1, true),
    "old save: the book opens on Home")
SirrBook:Hide()
M.cond = { taxi = true }
M.now = M.now + 21 * 60
ns.Quiz.Tick()
ok(SirrPopQuiz and SirrPopQuiz:IsShown() and ns.Quiz.Lang() == "ar" and ns.Quiz.Count() == 3, "old save: a pop quiz shows three Arabic cards")
SirrPopQuiz:Hide()
M.cond = {}
ok(#M.errors == 0, "old save: no errors " .. table.concat(M.errors, " | "))
return failed
