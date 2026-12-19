-- Sirr: Arabic's offline tests. tests/run.py loads the core (from $SIRR_CORE, default ../Sirr)
-- with the core's fake game (its tests/mocks.lua), then this module's files in toc order, then this:
-- the course and its baked font, every page, a whole contract, the review deck, the voice, the
-- tracing pad, the dictionary and Arabic's hooks. One line per check.
-- ns: the core's addon table; ar: this module's own.
local ns, ar = ...
local M = MOCK
local failed = false
local function ok(cond, what)
    print((cond and "ok  " or "FAILED  ") .. what)
    if not cond then failed = true end
end
local function Texts() return table.concat(M.Texts(SirrBook), "\n") end

local AR, A, DATA = ns.LANG.ar, ar.Arabic, ar.DATA
ok(ns.LANG.ar and ns.LANG.ar.name == "Arabic" and #ns.LANG.ar.lessons == 33, "the Arabic module registers its 33 contracts")
ok(ns.Langs[1] == AR and #ns.Langs == 1 and #ns.Failed == 0, "it is the only language, and nothing was refused")
ok(CORE_READY_FIRST, "the core had loaded (ADDON_LOADED, the minimap button made) before the module registered, as in the game")

-- === the module's own parts =================================================================
ok(type(DATA) == "table" and DATA.units and DATA.letters and DATA.lessons and DATA.alone and DATA.extra and DATA.uiAr,
    "Data.lua puts the course on the module's own ns.DATA (units, letters, lessons, alone, extra, uiAr)")
ok(AR.lessons == DATA.lessons and AR.units == DATA.units, "the registered course is ns.DATA's")
ok(ns.Arabic == nil and ns.LETTERS == nil and ns.DATA == nil and ar.Book == nil, "the module keeps to its own ns: nothing of it in the core's, nothing of the core's in it")
ok(AR.font == "Interface\\AddOns\\Sirr_Arabic\\Fonts\\SirrNaskh.ttf" and M.FontExists(AR.font), "Arabic's font is the module's own file, and it's there")
ok(table.concat(AR.voice, ",", 1, 4) == "Arabic,Hoda,Naayf,Hamed", "Windows' Arabic voices are found by name (" .. table.concat(AR.voice, ",") .. ")")
local clash = {}
for name in pairs(AR.kinds) do if ns.CORE_KINDS[name] then clash[#clash + 1] = name end end
ok(next(AR.kinds) and #clash == 0, "Arabic's own kinds don't take a core kind's name " .. table.concat(clash, ","))
if SirrBook then SirrBook:Hide() end
-- === a fresh start ========================================================================
SirrDB = nil
M.Fire("ADDON_LOADED", "Sirr")
ok(type(SirrDB) == "table" and ns.P().xp == 0 and SirrDB.v == 2 and SirrDB.set.volume == 80, "saved progress starts empty, with default settings")
ok(SirrMinimapButton and SirrMinimapButton:IsShown(), "the minimap button is there")

-- === the course and the font ==========================================================
ok(#DATA.letters == 28 and #AR.lessons == 33 and #AR.units == 3, "28 letters, 33 contracts in 3 units")
local speak, read = 0, 0
for i, L in ipairs(AR.lessons) do
    if L.speak then speak = speak + 1 else read = read + 1 end
end
ok(speak == 14 and read == 19 and AR.lessons[1].speak and not AR.lessons[2].speak,
    "14 speaking contracts and 19 reading ones, alternating from the start")
local twins, voiced = 0, 0
for _, it in ipairs(AR.words) do
    if it.fa then twins = twins + 1 end
    if it.v then voiced = voiced + 1 end
end
ok(twins > 60 and voiced >= 5, "phrases carry their formal written twin (" .. twins .. "), and ق words a spelling for the voice (" .. voiced .. ")")
ok(ns.Voice(AR.items["W:دِلْوَقْتِي"]) == "دِلْوَءْتِي", "the voice says dilwaʾti with a catch, the Egyptian way")
local function arabicLeft(s) return s:find("[\216-\219][\128-\191]") ~= nil end -- raw Arabic letters (U+0600-06FF)
local function baked(s) return s:find("\238[\128-\191][\128-\191]") ~= nil or s:find("\239[\128-\163][\128-\191]") ~= nil end
local bad = {}
for _, L in ipairs(DATA.letters) do
    for _, s in ipairs({ L.cs, L.ns, L.ws, L.tip, L.forms[1], L.forms[2], L.forms[3], L.forms[4] }) do
        if arabicLeft(s) then bad[#bad + 1] = L.name end
    end
    if not baked(L.cs) then bad[#bad + 1] = L.name .. " not baked" end
end
for _, lesson in ipairs(AR.lessons) do
    for _, p in ipairs(lesson.intro) do if arabicLeft(p) then bad[#bad + 1] = lesson.id .. " intro" end end
    if arabicLeft(lesson.sub) then bad[#bad + 1] = lesson.id .. " sub" end
    for _, it in ipairs(lesson.items) do
        if it.s and (arabicLeft(it.s) or not baked(it.s)) then bad[#bad + 1] = it.id end
        if it.a and not arabicLeft(it.a) then bad[#bad + 1] = it.id .. " lost its real spelling" end
    end
end
ok(#bad == 0, "every Arabic text shown is baked into the font, and keeps its real spelling for speech " .. table.concat(bad, ", "))
-- outside the book (the minimap button's tooltip, in the game's own font) a title has no Arabic
local plainBad = {}
for _, lesson in ipairs(AR.lessons) do
    if not lesson.plain or lesson.plain == "" or baked(lesson.plain) or arabicLeft(lesson.plain) then plainBad[#plainBad + 1] = lesson.id end
end
ok(#plainBad == 0 and AR.lesson.s8.plain == "Mīm, hāʾ, wāw, plus tāʾ marbūṭa and hamza",
    "every lesson has a plain title for outside the book (" .. tostring(AR.lesson.s8.plain) .. ") " .. table.concat(plainBad, ", "))
do
    local lines, p = {}, Sirr.P()
    local oldSet, oldAdd = GameTooltip.SetText, GameTooltip.AddLine
    GameTooltip.SetText = function(_, t) lines[#lines + 1] = t end
    GameTooltip.AddLine = function(_, t) lines[#lines + 1] = t end
    local keep = p.done
    p.done = {}
    for _, lesson in ipairs(AR.lessons) do
        if lesson.id == "s8" then break end
        p.done[lesson.id] = true
    end
    SirrMinimapButton:GetScript("OnEnter")(SirrMinimapButton)
    p.done = keep
    GameTooltip.SetText, GameTooltip.AddLine = oldSet, oldAdd
    local all = table.concat(lines, "\n")
    ok(all:find("Next contract: Mīm, hāʾ, wāw, plus tāʾ marbūṭa and hamza", 1, true) and not baked(all) and not arabicLeft(all),
        "the minimap tooltip names the next contract without baked words (no boxes)")
end
ok(A.Bare("خَنْجَر") == "خنجر" and A.Bare("الشَّمْس") == "الشمس", "vowel marks come off for comparing and spelling")
ok(#A.Chars("خنجر") == 4, "a word splits into its letters")
ok(ns.Key("لَأ، مِنْ غِير سُكَّر.") == ns.Key("لأ من غير سكر"), "answers compare without marks or punctuation, so no choice shows up twice")
local dagger = AR.items["W:خَنْجَر"]
ok(dagger and A.Sounds(dagger):find("kh") and A.Sounds(dagger):find(" j"), "letter by letter: khanjar reads kh · n · j · r")

-- === the voice ===========================================================================
ok(not ns.Speech.CanSpeak() and ns.Speech.Say("بَاب") == false and #M.spoken == 0, "no voice: nothing is spoken, nothing breaks")
local kinds = table.concat(ns.Practice.Kinds(dagger), ",")
ok(not kinds:find("listen"), "no voice: no listening questions (" .. kinds .. ")")
M.voices = { { voiceID = 1, name = "Microsoft Zira Desktop - English (United States)" }, { voiceID = 7, name = "Microsoft Naayf - Arabic (Saudi)" } }
ok(ns.Speech.Voice() and ns.Speech.Voice().voiceID == 7, "the Arabic voice is picked by itself")
ns.Speech.Say("بَاب")
local last = M.spoken[#M.spoken]
ok(last and last.id == 7 and last.text == "بَاب" and last.volume == 80 and last.rate == -3, "it speaks the real spelling, at the set volume and speed")
ok(table.concat(ns.Practice.Kinds(dagger), ","):find("listen"), "with a voice: listening questions come up")
SirrDB.set.mute = true
ok(ns.Speech.Say("بَاب") == false, "muted: silent")
SirrDB.set.mute = false

-- === the book ============================================================================
SirrMinimapButton:Click("LeftButton")
ok(SirrBook and SirrBook:IsShown() and ns.Book.Current() == "home", "the minimap button opens the book at Home")
ok(M.Button(SirrBook, "Arabic") and M.Button(SirrBook, "Go") and Texts():find("Quick round", 1, true), "Home: the header's switch shows Arabic, and a quick round is ready")
local firstNew = ('%d new phrases from "%s"'):format(math.min(8, #AR.lessons[1].items), AR.lessons[1].t)
ok(Texts():find(firstNew, 1, true), "the round's new phrases come from the first contract (" .. firstNew .. ")")
ns.Book.Show("contracts")
ok(M.fontsSet[ns.TextFont()] and M.fontsSet[AR.font], "the book writes with the addon's own font")
local texts = table.concat(M.Texts(SirrBook), "\n")
ok(texts:find("Contract 1 of 33", 1, true) and texts:find("Hello, how are you?", 1, true), "the next contract is the first one: speaking")
ok(SirrBook:GetScale() > 0 and SirrBook:GetScale() <= 1080 * 0.96 / 720 + 0.001, "the book fits the screen")

-- === a whole contract ===================================================================
local function answerRight()
    local ex = ns.Practice.Current()
    if ex.self then
        if ex.reveal then ns.Practice.Reveal() end
        ns.Practice.Grade(true)
    elseif ex.build then
        local ui = ns.Practice.Frame()
        local _ = ui
        for want = 1, #ex.build.answer do
            for i, slot in ipairs(ex.build.tiles) do
                if slot == want then ns.Practice.Tile(i) end
            end
        end
        ns.Practice.Check()
    else
        for i, o in ipairs(ex.opts) do if o.right then ns.Practice.Choose(i) end end
    end
end
local function answerWrong()
    local ex = ns.Practice.Current()
    if ex.self then
        if ex.reveal then ns.Practice.Reveal() end
        ns.Practice.Grade(false)
    elseif ex.build then
        for i = #ex.build.tiles, 1, -1 do ns.Practice.Tile(i) end
        if #ex.build.tiles == 1 then ns.Practice.Tile(1) end
        ns.Practice.Check()
    else
        for i, o in ipairs(ex.opts) do if not o.right then ns.Practice.Choose(i) break end end
    end
end

ns.Book.Show("lesson", "s1")
texts = table.concat(M.Texts(SirrBook), "\n")
ok(texts:find("slides a note", 1, true) and texts:find("boat-shaped body", 1, true), "the contract opens with Zahra's note")
local startTest = M.Button(SirrBook, "Start the test")
ok(startTest, "a button starts the test")
startTest:Click()
local asked, wrongOnce, kindsSeen = 0, false, {}
while ns.Practice.Current() and asked < 40 do
    local ex = ns.Practice.Current()
    kindsSeen[ex.kind] = true
    if not wrongOnce then answerWrong(); wrongOnce = true else answerRight() end
    ns.Practice.Next()
    asked = asked + 1
end
ok(asked > 8 and asked < 40, "the test runs through its questions (" .. asked .. ", one missed and asked again)")
ok(ns.P().done.s1 and ns.P().xp == 25, "the contract is fulfilled: +25 XP")
local deck = 0
for _ in pairs(ns.P().srs) do deck = deck + 1 end
ok(deck == 7, "its 4 letters and 3 words go into the review deck (" .. deck .. ")")
texts = table.concat(M.Texts(SirrBook), "\n")
ok(texts:find("Contract fulfilled", 1, true) and M.Button(SirrBook, "Next: Hello, how are you?"), "the end card offers the next contract")
ok(ns.P().streak.n == 1, "a day's streak starts")

-- every contract's lesson page and test open, with and without a voice
local errs = #M.errors
for _, lesson in ipairs(AR.lessons) do
    ns.Book.Show("lesson", lesson.id)
    local q = ns.Contracts.Queue(lesson)
    for _, ex in ipairs(q) do
        if ex.self then
            -- (a say card with a task asks with the task instead of the plain meaning)
            if not (ex.english or ex.big or (ex.kind == "say" and ex.it.task and ex.ask:find(ex.it.task, 1, true))) then M.errors[#M.errors + 1] = lesson.id .. " " .. ex.kind .. " shows nothing" end
        elseif not ex.build then
            local rights = 0
            for _, o in ipairs(ex.opts) do if o.right then rights = rights + 1 end end
            if rights ~= 1 or #ex.opts < 2 then M.errors[#M.errors + 1] = lesson.id .. " " .. ex.kind .. " has " .. rights .. " right answers" end
        elseif #ex.build.tiles ~= #ex.build.answer then
            M.errors[#M.errors + 1] = lesson.id .. " tiles"
        end
    end
end
ok(#M.errors == errs, "all 33 contracts open, and every question has exactly one right answer " .. table.concat(M.errors, "; ", errs + 1))

-- === the review deck =======================================================================
ns.Book.Show("review")
texts = table.concat(M.Texts(SirrBook), "\n")
ok(texts:find("cards in the deck", 1, true) and not M.Button(SirrBook, "Review 7"), "nothing due on the day you learn it")
M.now = M.now + 86400 + 60
ns.Book.Show("review")
local go = M.Button(SirrBook, "Review 7 cards")
ok(go, "the next day, all 7 are due")
go:Click()
local reviewed = 0
while ns.Practice.Current() and reviewed < 20 do answerRight(); ns.Practice.Next(); reviewed = reviewed + 1 end
ok(reviewed == 7 and #ns.Due() == 0 and ns.P().xp == 25 + 28, "reviewed all 7: none due now, +4 XP each")
local card = ns.P().srs["L:ب"]
ok(card and card.b == 1 and card.d == ns.Today() + 1, "a right card comes back later")
ns.Reviewed("L:ب", false)
ok(ns.P().srs["L:ب"].b == 0, "a missed card starts over")

-- === a speaking contract ===================================================================
ns.Book.Show("lesson", "e1")
texts = table.concat(M.Texts(SirrBook), "\n")
ok(texts:find("izzayyik", 1, true) and texts:find("Written:", 1, true), "the phrases show how they're said and their written twin")
local before = #M.spoken
M.Button(SirrBook, "Say it with me (3x)"):Click()
ok(#M.spoken == before + 3, "Say it with me plays a phrase three times")
ok(M.Button(SirrBook, "Role-play: you answer Mona"), "a conversation can be role-played")
local q = ns.Contracts.Queue(AR.lesson["e1"])
kindsSeen = {}
for _, ex in ipairs(q) do kindsSeen[ex.kind] = true end
ok(#q <= ns.Contracts.MAX_SPEAK and kindsSeen.say, "the test is mostly saying it yourself (" .. #q .. " questions)")
local sawKinds = {}
for _ = 1, 60 do sawKinds[ns.Practice.Make(AR.items["W:إِزَّيِّك؟"]).kind] = true end
ok(sawKinds.say and sawKinds.shadow and sawKinds.twin, "phrase exercises: say it, shadow it, and the written twin")
-- say it: check shows the answer and plays it, then you grade yourself
ns.Practice.Start(ns.Book.Frame and ns.Book.Frame() or SirrBook, { ns.Practice.Make(AR.items["W:إِزَّيِّك؟"], "say") }, { onDone = function() end })
local ex = ns.Practice.Current()
before = #M.spoken
ns.Practice.Grade(true)
ok(not ex.answered, "you can't grade yourself before checking the answer")
ns.Practice.Reveal()
ok(#M.spoken == before + 1 and M.spoken[#M.spoken].text == "إِزَّيِّك؟", "Check plays the answer")
ns.Practice.Grade(true)
ok(ex.answered, "then you grade yourself")
ns.Practice.Hide()
-- role-play: Mona's line, then your reply
ns.Book.Show("lesson", "e1")
M.Button(SirrBook, "Role-play: you answer Mona"):Click()
ex = ns.Practice.Current()
ok(ex and ex.kind == "reply" and ex.say == "أَهْلًا! إِزَّيِّك؟", "role-play: Mona speaks first, you pick your reply")
while ns.Practice.Current() do answerRight(); ns.Practice.Next() end
texts = table.concat(M.Texts(SirrBook), "\n")
ok(texts:find("2 / 2", 1, true), "both of your lines answered")
-- take the contract
ns.Book.Show("lesson", "e1")
M.Button(SirrBook, "Start the test"):Click()
local n = 0
while ns.Practice.Current() and n < 40 do answerRight(); ns.Practice.Next(); n = n + 1 end
ok(ns.P().done.e1, "the speaking contract is fulfilled")

-- === a quick round on Arabic data ==========================================================
-- the next day: the due cards first (oldest first), then new phrases of the next contract,
-- taught as say-it-aloud; each answer counts as it's given
M.now = M.now + 86400 + 60
local due = #ns.Due()
local q = ns.QuickRound()
local inDeck = 0
for _, id in ipairs(q) do if ns.P().srs[id] then inDeck = inDeck + 1 end end
ok(#q == 8 and inDeck == math.min(8, due) and due > 0, "a quick round: " .. inDeck .. " due cards first, then new ones (" .. #q .. ")")
ns.Book.Show("home")
ok(Texts():find("8 cards · about 2 minutes", 1, true), "Home: 8 cards · about 2 minutes")
local deckBefore, xpBefore = ns.DeckSize(), ns.P().xp
M.Button(SirrBook, "Go"):Click()
n = 0
while ns.Practice.Current() and n < 20 do
    answerRight(); ns.Practice.Next(); n = n + 1
end
ok(n == 8 and ns.DeckSize() == deckBefore + 8 - inDeck and ns.P().xp == xpBefore + 32, "the round runs through: " .. n .. " cards, the new ones join the deck, +4 XP each")
ok(Texts():find("Quick round done", 1, true), "the round's end card")
-- nothing due: a round of new phrases from the next contract, taught as say-it-aloud
local keep = {}
for id, c in pairs(ns.P().srs) do keep[id] = c.d; c.d = ns.Today() + 5 end
local nextL = ns.NextLesson()
q = ns.QuickRound()
ns.Book.Show("home")
M.Button(SirrBook, "Go"):Click()
local cur = ns.Practice.Current()
ok(#q > 0 and not ns.P().srs[q[1]] and AR.items[q[1]].lesson == nextL.id and cur and cur.it.id == q[1], "with nothing due, the round is the next contract's new items (" .. nextL.t .. ")")
ok((cur.it.m and cur.kind == "say" and cur.ask:find("New:", 1, true)) or (not cur.it.m and cur.kind ~= "say"),
    "a new phrase is taught as say-it-aloud: " .. tostring(cur.kind) .. " / " .. tostring(cur.ask))
ns.Practice.Reveal()
ok(Texts():find(cur.it.t, 1, true), "Check shows how it's said")
ns.Practice.Hide()
for id, d in pairs(keep) do ns.P().srs[id].d = d end
-- a quick round never brings in a letter its contract hasn't taught yet (letters come in through
-- their contract); the next contract's words still do
do
    local p = ns.P()
    local keptDone, keptSrs = p.done, p.srs
    p.done, p.srs = { [AR.lessons[1].id] = true }, {}
    local ids, how = ns.QuickRound()
    local letters, words = {}, 0
    for _, id in ipairs(ids) do
        if AR.items[id].k == "L" then letters[#letters + 1] = id elseif how[id] == "new" then words = words + 1 end
    end
    ok(ns.NextLesson() == AR.lessons[2] and #letters == 0 and words > 0,
        ("a quick round before \"%s\": its new words (%d), none of its letters (%s)"):format(AR.lessons[2].plain, words, table.concat(letters, ",")))
    p.done, p.srs = keptDone, keptSrs
end
ns.Book.Show("review")
local drill = M.Button(SirrBook, "Speaking drill (10)")
ok(drill, "the review deck has a speaking drill")
drill:Click()
ex = ns.Practice.Current()
ok(ex and (ex.kind == "say" or ex.kind == "shadow"), "the drill is all speaking: " .. (ex and ex.kind or "nothing"))
ns.Practice.Hide()

-- === the alphabet ===========================================================================
ns.Book.Show("letters")
local before = #M.spoken
local kha = M.Button(SirrBook, A.LETTER["خ"].cs)
ok(kha, "all 28 letters are on the page")
kha:Click()
ok(#M.spoken == before + 1 and M.spoken[#M.spoken].text == "خاء", "clicking a letter says its name")
texts = table.concat(M.Texts(SirrBook), "\n")
ok(texts:find("Scottish", 1, true) and texts:find("khanjar", 1, true) == nil or texts:find("dagger", 1, true), "and shows how to say it, with its example word")

-- === the tracing pad ========================================================================
ns.Book.Show("trace", "ب", 2)
local pad = A.Trace
M.cursor = { 300, 300 }
pad.Begin()
for i = 1, 10 do M.cursor = { 300 + i * 12, 300 + i * 3 }; pad.Move() end
pad.End()
ok(pad.Strokes() == 1, "a stroke is drawn")
pad.Begin(); M.cursor = { 500, 500 }; pad.Move(); pad.End()
ok(pad.Strokes() == 2, "and another")
pad.Undo()
ok(pad.Strokes() == 1, "Undo takes back the last one")
local xp = ns.P().xp
M.Button(SirrBook, "Next shape"):Click()
ok(ns.P().xp == xp + 3 and ns.P().traced == 1, "a traced shape is worth 3 XP")

-- === the dictionary ===========================================================================
local found = ns.Dictionary.Find("kitab")
local hasBook = false
for _, it in ipairs(found) do if it.m == "book" then hasBook = true end end
ok(hasBook, "searching kitab finds kitāb, book")
ok(#ns.Dictionary.Find("dagger") >= 1 and #ns.Dictionary.Find("") == #AR.words, "search by meaning; an empty search lists everything")
ns.Book.Show("dictionary")
SirrSearch:SetText("ab")
SirrSearch.__scripts.OnTextChanged(SirrSearch)
texts = table.concat(M.Texts(SirrBook), "\n")
ok(texts:find("father", 1, true), "typing in the box shows the matches")

-- === settings ================================================================================
ns.Book.Show("settings")
texts = table.concat(M.Texts(SirrBook), "\n")
ok(texts:find("Naayf", 1, true), "settings show the voice in use")
M.Button(SirrBook, "Next voice") -- not shown until you've picked one
M.Button(SirrBook, "Pick a voice"):Click()
ok(SirrDB.set.voices.ar == M.voices[1].name, "Pick a voice goes through the game's voices, and keeps it for Arabic")
M.Button(SirrBook, "Pick for me"):Click()
ok(SirrDB.set.voices.ar == nil and ns.Speech.Voice().voiceID == 7, "Pick for me goes back to the Arabic voice")
M.Button(SirrBook, "Mute"):Click()
ok(SirrDB.set.mute, "Mute")
M.Button(SirrBook, "Unmute"):Click()
M.Button(SirrBook, "Hide the minimap button"):Click()
ok(SirrDB.set.minimap.hidden and not SirrMinimapButton:IsShown(), "the minimap button can be hidden")
M.Button(SirrBook, "Show the minimap button"):Click()
M.Button(SirrBook, "Start the course over"):Click()
ok(M.popup == "SIRR_RESET", "starting over asks first")
M.voices = {}
ns.Book.Show("settings")
texts = table.concat(M.Texts(SirrBook), "\n")
ok(texts:find("Add voices", 1, true), "with no Arabic voice, settings say how to add one")

-- === baked words always in Arabic's font ======================================================
-- Every shown text holding a baked glyph (Private Use Area) must be drawn in the Arabic font,
-- or it shows as boxes: on every lesson page, every tab, and the end of a test.
local function WrongFont(f, out)
    out = out or {}
    for _, r in ipairs(f.__regions or {}) do
        if r.__kind == "FontString" and r.__shown and baked(r.__text or "") and r.__font ~= AR.font then out[#out + 1] = r.__text end
    end
    for _, k in ipairs(f.__kids or {}) do if k.__shown then WrongFont(k, out) end end
    return out
end
local wrongFont = {}
for _, lesson in ipairs(AR.lessons) do
    ns.Book.Show("lesson", lesson.id)
    for _, t in ipairs(WrongFont(SirrBook)) do wrongFont[#wrongFont + 1] = lesson.id .. ": " .. t end
end
for _, key in ipairs({ "home", "contracts", "review", "letters", "trace", "dictionary", "settings" }) do
    ns.Book.Show(key)
    for _, t in ipairs(WrongFont(SirrBook)) do wrongFont[#wrongFont + 1] = key .. ": " .. t end
end
ns.Practice.End(SirrBook, "1 / 1", "Done", { "Next: " .. AR.lessons[6].t, function() end }, { "All contracts", function() end })
for _, t in ipairs(WrongFont(SirrBook)) do wrongFont[#wrongFont + 1] = "end card: " .. t end
ns.Practice.Hide()
ok(#wrongFont == 0, "every baked Arabic text is drawn in the Arabic font (" .. #wrongFont .. " not)")

-- === Arabic's hooks ==========================================================================
ok(ns.Book.HasPage("letters") and ns.Book.HasPage("trace"), "Arabic brings Letters and Trace")
ns.Book.Show("lesson", "s1")
ok(M.Button(SirrBook, "Trace it") and Texts():find("Words you can read now", 1, true), "Arabic's lesson page has its letter cards before the words")
local lk = table.concat(ns.Practice.Kinds(AR.items["L:ب"]), ",")
ok(lk:find("sound") and lk:find("shape") and not lk:find("mean"), "letters get Arabic's own kinds (" .. lk .. ")")
local rk = table.concat(ns.Practice.Kinds(AR.items["W:خَنْجَر"]), ",")
ok(rk:find("translit") and rk:find("mean"), "reading words get the core's kinds and Arabic's (" .. rk .. ")")
local rev = ns.Practice.Make(AR.items["W:خَنْجَر"], "rev")
ns.Practice.Start(SirrBook, { rev }, { onDone = function() end })
local pui = ns.Practice.Frame()
ok(pui.opts[1].text.__font == AR.font and pui.ask.__font == ns.TextFont(), "Arabic answers use the Arabic font, the question Sirr's text font")
ok(rev.ask:find("in Arabic", 1, true), "questions name the language")
ns.Practice.Hide()
M.voices = { { voiceID = 7, name = "Microsoft Naayf - Arabic (Saudi)" } }
local letter = ns.Practice.Make(AR.items["L:ب"], "sound")
ns.Practice.Start(SirrBook, { letter }, { onDone = function() end })
local known = ns.P().known["ب"] or 0
for i, o in ipairs(letter.opts) do if not o.right then ns.Practice.Choose(i) break end end
ok(Texts():find("bāʾ", 1, true) and Texts():find("It's", 1, true), "a missed letter says which letter it was (Arabic's feedback)")
ok(ns.P().known["ب"] == math.max(0, known - 1) and M.spoken[#M.spoken].text == "باء", "and Arabic scores the letter and says its name")
ns.Practice.Hide()
M.voices = {}
ok(ns.Book.Frame().mark and ns.Book.Frame().mark.__font == AR.font, "the header's mark is drawn in the Arabic font")

-- === pop quizzes in Arabic ====================================================================
-- the small card asks Arabic cards with Arabic's font, kinds and scoring, and leaves the book alone
local Q = ns.Quiz
local function QuizAnswer(right)
    local ex = Q.Current()
    if not ex then return end
    if ex.self then
        if ex.reveal and not Q.Frame().yes:IsShown() then M.Button(SirrPopQuiz, "Check"):Click() end
        Q.Frame()[right and "yes" or "no"]:Click()
    else
        for i, o in ipairs(ex.opts) do
            if (o.right and right) or (not o.right and not right) then Q.Frame().opts[i]:Click() break end
        end
    end
    Q.Frame().next:Click()
end
SirrBook:Hide()
local quizFont, quizKinds, quizBad, xpQuiz, shows = {}, {}, {}, ns.P().xp, 0
for round = 1, 12 do
    if Q.Show() then shows = shows + 1 end
    for _ = 1, 3 do
        local ex = Q.Current()
        if not ex then break end
        quizKinds[ex.kind] = true
        if ex.build or not (ex.self or (ex.opts and #ex.opts <= 4)) then quizBad[#quizBad + 1] = ex.kind end
        for _, t in ipairs(WrongFont(SirrPopQuiz)) do quizFont[#quizFont + 1] = ex.kind .. ": " .. t end
        if ex.reveal then
            M.Button(SirrPopQuiz, "Check"):Click()
            for _, t in ipairs(WrongFont(SirrPopQuiz)) do quizFont[#quizFont + 1] = ex.kind .. " checked: " .. t end
        end
        QuizAnswer(round % 2 == 0)
        for _, t in ipairs(WrongFont(SirrPopQuiz)) do quizFont[#quizFont + 1] = ex.kind .. " answered: " .. t end
    end
end
ok(shows == 12 and Q.Lang() == "ar", "pop quizzes show Arabic cards")
local seenKinds = {}
for k in pairs(quizKinds) do seenKinds[#seenKinds + 1] = k end
table.sort(seenKinds)
ok(#quizBad == 0 and quizKinds.say, "quiz cards are say-it-aloud or a choice, never building (" .. table.concat(seenKinds, ",") .. ")")
ok(#quizFont == 0, "every baked Arabic text on the pop quiz is drawn in the Arabic font (" .. #quizFont .. " not) " .. table.concat(quizFont, " | ", 1, math.min(3, #quizFont)))
ok(ns.P().xp > xpQuiz and Q.Frame().mark.__font == AR.font and Q.Frame().mark.__text == AR.text.mark, "answers earn Arabic XP; the card's header shows Arabic's mark in its font")
-- letters only: Arabic's own letter kinds on the small card
local keptSrs = ns.P().srs
ns.P().srs = { ["L:ب"] = { b = 1, d = ns.Today() - 2 }, ["L:ت"] = { b = 0, d = ns.Today() + 1 }, ["L:ث"] = { b = 2, d = ns.Today() + 3 } }
local letterKinds, letterFont = {}, 0
for _ = 1, 6 do
    Q.Show()
    for _ = 1, 3 do
        local ex = Q.Current()
        if not ex then break end
        letterKinds[#letterKinds + 1] = ex.kind
        letterFont = letterFont + #WrongFont(SirrPopQuiz)
        QuizAnswer(true)
    end
end
ok(#letterKinds == 18 and not table.concat(letterKinds, ","):find("buildL") and letterFont == 0,
    "letter cards use Arabic's letter kinds on the card (" .. table.concat(letterKinds, ",", 1, 6) .. "...)")
-- a listening card on a flight: silent until Hear it is pressed
M.voices = { { voiceID = 7, name = "Microsoft Naayf - Arabic (Saudi)" } }
local heard, spokenBefore = nil, #M.spoken
for _ = 1, 200 do
    SirrPopQuiz:Hide(); Q.Show()
    if Q.Current() and Q.Current().kind == "hearL" then heard = Q.Current() break end
end
ok(heard and #M.spoken == spokenBefore and M.Button(SirrPopQuiz, "Hear it"), "a letter to listen to appears silently, behind Hear it")
if heard then
    M.Button(SirrPopQuiz, "Hear it"):Click()
    ok(#M.spoken == spokenBefore + 1 and M.spoken[#M.spoken].id == 7, "Hear it says the letter")
end
M.voices = {}
ns.P().srs = keptSrs
SirrPopQuiz:Hide()
ok(#M.errors == 0, "pop quizzes in Arabic: no errors " .. table.concat(M.errors, " | "))

-- === pictures and tasks (tools/pictures.py, merged by tools/build_data.py) =====================
-- tests/run.py passes PIC_SCENES (lesson ids with a scene), PIC_WORDS (item id -> picture key),
-- PIC_TASKS (item id -> task) and PIC_LISTED (keys whose texture exists), and has checked the files.
local sceneOf, nScenes = {}, 0
for _, id in ipairs(PIC_SCENES or {}) do sceneOf[id] = true; nScenes = nScenes + 1 end
local lessonOf = {}
for _, L in ipairs(AR.lessons) do lessonOf[L.id] = L end
local scenesSpeak = nScenes > 0
for id in pairs(sceneOf) do if not (lessonOf[id] and lessonOf[id].speak) then scenesSpeak = false end end
ok(scenesSpeak, "scenes only for speaking (Egyptian) contracts, none for reading ones (" .. nScenes .. ")")
local noScene = {}
for _, L in ipairs(AR.lessons) do
    if L.speak and not sceneOf[L.id] then noScene[#noScene + 1] = L.id end
end
ok(#noScene == 0, "every Egyptian speaking contract (each a situation) has a scene " .. table.concat(noScene, ","))
local nWords = 0
for _ in pairs(PIC_WORDS or {}) do nWords = nWords + 1 end
ok(nWords >= 20 and nWords <= 30, "20-30 word pictures (" .. nWords .. ")")
local wordsOk = true
for id in pairs(PIC_WORDS or {}) do
    local it = AR.items[id]
    if not (it and (it.k == "W" or it.k == "P") and not it.a:find(" ")) then wordsOk = false end
end
ok(wordsOk, "every word picture is for a single word of the course")
-- a meaning as plain words: lower case, no " · ..." explanation, no (...) asides, punctuation as spaces
local function Plain(text)
    local s = text:lower():gsub(" \194\183 .*$", ""):gsub("%b()", " ")
    s = s:gsub("[^%w']", " "):gsub("'", " ")
    return " " .. s:gsub("%s+", " "):gsub("^ ", ""):gsub(" $", "") .. " "
end
local function Words(s) local n = 0; for _ in s:gmatch("%S+") do n = n + 1 end; return n end
-- the meaning, whole and each of its parts between commas and semicolons, of 3+ words
local function Quoted(task, meaning)
    local t = Plain(task)
    local parts = { (meaning:gsub(" \194\183 .*$", "")) }
    for seg in parts[1]:gsub("%b()", " "):gmatch("[^,;]+") do parts[#parts + 1] = seg end
    for _, part in ipairs(parts) do
        local m = Plain(part)
        if Words(m) >= 3 and t:find(m, 1, true) then return part end
    end
    return nil
end
ok(Quoted("Say: I have a question.", "I have a question") and not Quoted("Raise your hand.", "I have a question")
    and Quoted("Ask, can you say that again.", "can you say that again? (to a man)"), "the quote check sees a meaning copied into a task")
local tasks, missingTask, quoting, stale = 0, {}, {}, {}
local seenTask = {}
for _, L in ipairs(AR.lessons) do
    for _, it in ipairs(L.items) do
        if it.task then
            if not seenTask[it.id] then tasks = tasks + 1; seenTask[it.id] = true end
            if it.k ~= "P" then stale[#stale + 1] = it.id .. " (not a phrase)" end
            if PIC_TASKS[it.id] ~= it.task then stale[#stale + 1] = it.t end
            local q = Quoted(it.task, it.m)
            if q then quoting[#quoting + 1] = it.t .. " (" .. q .. ")" end
        end
        if sceneOf[L.id] and it.k == "P" and not it.task then missingTask[#missingTask + 1] = it.t end
    end
end
local nTasks = 0
for _ in pairs(PIC_TASKS or {}) do nTasks = nTasks + 1 end
ok(#stale == 0 and tasks == nTasks, "Data.lua's tasks are pictures.py's (run python3 tools/build_data.py) " .. table.concat(stale, ", "))
ok(#missingTask == 0, "every phrase of a scene contract has a task " .. table.concat(missingTask, ", "))
ok(#quoting == 0, "no task copies its meaning word for word " .. table.concat(quoting, ", "))
ok(tasks >= 100, "tasks: " .. tasks .. " (on phrases only)")
local same, oneWord, longTask, notEnglish = {}, {}, {}, {}
for _, L in ipairs(AR.lessons) do
    local seen = {}
    for _, it in ipairs(L.items) do
        if it.task then
            local k = Plain(it.task)
            if seen[k] then same[#same + 1] = L.id .. ": " .. seen[k] .. " / " .. it.t end
            seen[k] = it.t
            if k:find(" answer in one word ", 1, true) then oneWord[#oneWord + 1] = it.t end
            if #it.task > 140 or select(2, it.task:gsub("[.!?]%s", "")) > 1 then longTask[#longTask + 1] = it.t end
            if it.task:find("[\216-\219]") then notEnglish[#notEnglish + 1] = it.t end
        end
    end
end
ok(Plain("Answer, in ONE word!") == " answer in one word " and Plain("x") ~= Plain("y"), "tasks are compared without case or punctuation")
ok(#same == 0, "no two tasks in a contract are the same " .. table.concat(same, ", "))
ok(#oneWord == 0, "no task just says \"answer in one word\" " .. table.concat(oneWord, ", "))
ok(#longTask == 0, "every task is short: one or two sentences " .. table.concat(longTask, ", "))
ok(#notEnglish == 0, "every task is English (no Arabic script, which would show boxes) " .. table.concat(notEnglish, ", "))
-- pictures: only those with a texture file are listed, and each lesson scene / item pic names one
local P = "Interface\\AddOns\\Sirr_Arabic\\Pictures\\"
local pathsOk, refsOk, listedOk = true, true, true
for key, path in pairs(AR.pictures or {}) do
    if path ~= P .. key then pathsOk = false end
    if not PIC_LISTED[key] then listedOk = false end
end
for key in pairs(PIC_LISTED or {}) do
    if not (AR.pictures and AR.pictures[key]) then listedOk = false end
end
for _, L in ipairs(AR.lessons) do
    if L.scene and not (AR.pictures and AR.pictures[L.scene] and sceneOf[L.id] and L.scene == L.id) then refsOk = false end
    if sceneOf[L.id] and PIC_LISTED[L.id] and L.scene ~= L.id then refsOk = false end
    for _, it in ipairs(L.items) do
        if it.pic and not (AR.pictures and AR.pictures[it.pic] and PIC_WORDS[it.id] == it.pic) then refsOk = false end
        if PIC_WORDS[it.id] and PIC_LISTED[PIC_WORDS[it.id]] and it.pic ~= PIC_WORDS[it.id] then refsOk = false end
    end
end
ok(AR.pictures == DATA.pictures, "the registered pictures are ns.DATA's")
ok(pathsOk, "every picture's path is Interface\\AddOns\\Sirr_Arabic\\Pictures\\<key>")
ok(listedOk, "Data.lua lists exactly the pictures whose texture file exists")
ok(refsOk, "every scene and word picture named in the data is listed in pictures")
ok(AR.pictures == nil or next(AR.pictures) ~= nil, "no pictures yet: the module lists none (not an empty table)")
do
    local phrase
    for _, L in ipairs(AR.lessons) do
        if L.id == "e6" then for _, it in ipairs(L.items) do if it.k == "P" and it.task and not phrase then phrase = it end end end
    end
    ns.SetLang("ar")
    local ex = phrase and ns.Practice.Make(phrase, "say")
    ok(ex and ex.ask and ex.ask:find(phrase.task, 1, true) and ex.english == nil, "an Arabic say card asks with the phrase's task")
    local mean = phrase and ns.Practice.Make(phrase, "mean")
    ok(mean and mean.pic == nil, "a mean card never shows a picture")
end
ok(#M.errors == 0, "pictures: no errors " .. table.concat(M.errors, " | "))

-- === every tab ==================================================================================
errs = #M.errors
for _, key in ipairs({ "home", "contracts", "review", "letters", "trace", "dictionary", "settings" }) do ns.Book.Show(key) end
ns.Book.Toggle()
ok(not SirrBook:IsShown(), "the book closes")
Sirr_OnCompartmentClick(nil, "LeftButton")
ok(SirrBook:IsShown(), "the AddOns menu entry opens it")
SlashCmdList.SIRR("")
ok(#M.errors == errs and #M.errors == 0, "no errors anywhere " .. table.concat(M.errors, " | "))


-- === without the core ========================================================================
-- The toc's Dependencies keep the game from loading Arabic without Sirr; if it ever did, the
-- module stays quiet: no Lua error, nothing registered.
local core = Sirr
Sirr = nil
local quiet = {}
local okAlone, err = pcall(function()
    for _, f in ipairs(MODULE_FILES) do MODULE_LOAD(f)("Sirr_Arabic", quiet) end
end)
Sirr = core
ok(okAlone and quiet.DATA ~= nil and #ns.Langs == 1 and #ns.Failed == 0, "without the core, the module loads quietly " .. tostring(err))

return failed
