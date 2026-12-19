#!/usr/bin/env python3
"""Draws Sirr's book pages with Arabic as pictures, without the game: runs the core (from $SIRR_CORE,
default ../Sirr) and this module against the core's fake game (its tests/mocks.lua), works out where
every frame, texture and text sits from their anchors, and draws them with the real fonts (Pillow,
no Arabic shaping, like WoW), with the core's tools/render.py. For checking layouts by eye;
tools/check_layout.py checks them all.

    python3 tools/preview.py [out folder]      (writes contracts.png, lesson_letters.png, ...)
"""
import os, sys

HERE = os.path.dirname(os.path.abspath(__file__))
ADDON = os.path.dirname(HERE)
CORE = os.path.abspath(os.environ.get("SIRR_CORE") or os.path.join(ADDON, "..", "Sirr"))
if not os.path.isfile(os.path.join(CORE, "tools", "render.py")):
    sys.exit("The core isn't at %s: clone Sirr next to this folder, or set SIRR_CORE" % CORE)
sys.path.insert(0, os.path.join(CORE, "tools"))
import render

OUT = sys.argv[1] if len(sys.argv) > 1 else "/tmp/sirr_preview"
game = render.Game(module=ADDON)
lua, G, ns, ar = game.lua, game.G, game.ns, game.mod
G.MOCK.voices = lua.table_from([lua.table_from({"voiceID": 7, "name": "Microsoft Naayf - Arabic (Saudi)"})])
s = render.s


def shot(name, frame=None):
    """A page (or the pop quiz) at scale 1."""
    os.makedirs(OUT, exist_ok=True)
    render.picture(game, frame or G.SirrBook).save(os.path.join(OUT, name + ".png"))


B = ns.Book
B.Show("home"); shot("home")
B.Show("contracts"); shot("contracts")
B.Show("lesson", "s3"); shot("lesson_letters")
B.Show("lesson", "v9"); shot("lesson_words")
B.Show("lesson", "e6"); shot("lesson_talk")
G.MOCK.voices = lua.eval('{ { voiceID = 7, name = "Microsoft Hoda - Arabic (Egypt)" } }')
P = ns.Practice
for kind, iid in [("say", "W:إِزَّيِّك؟"), ("shadow", "W:مِش فَاهْمَة"), ("twin", "W:عَايْزَة قَهْوَة، لَوْ سَمَحْت"), ("reply", "W:لَأ، مِنْ غِير سُكَّر.")]:
    AR = ns.LANG["ar"]
    item = AR["items"][iid]
    if kind == "reply":
        for it in AR.lesson["e6"]["items"].values():
            if it.ps and it.a == "لَأ، مِنْ غِير سُكَّر.": item = it
    P.Start(G.SirrBook, lua.table_from([P.Make(item, kind)]), lua.eval("{ onDone = function() end }"))
    shot("speak_" + kind)
    if kind == "say":
        P.Reveal(); shot("speak_say_checked")
    P.Hide()
B.Show("lesson", "s1")
G.MOCK.Button(G.SirrBook, "Start the test").Click(G.MOCK.Button(G.SirrBook, "Start the test"))
for i in range(12):
    ex = ns.Practice.Current()
    if ex is None: break
    shot("practice_%02d_%s" % (i, s(ex.kind)))
    if ex.build:
        for want in range(1, len(list(ex.build.answer.values())) + 1):
            for idx, slot in ex.build.tiles.items():
                if slot == want: ns.Practice.Tile(idx)
        ns.Practice.Check()
    else:
        for idx, o in ex.opts.items():
            if o.right: ns.Practice.Choose(idx)
    if i == 0: shot("practice_answered")
    ns.Practice.Next()
shot("practice_end")
B.Show("review"); shot("review")
G.MOCK.now = G.MOCK.now + 86400 + 60      # the next day: the contract's cards are due
B.Show("home"); shot("home_due")
G.MOCK.Button(G.SirrBook, "Go").Click(G.MOCK.Button(G.SirrBook, "Go"))
for i in range(8):
    ex = ns.Practice.Current()
    if ex is None: break
    if i < 3: shot("quick_%02d_%s" % (i, s(ex.kind)))
    if ex.self:
        if ex.reveal: ns.Practice.Reveal()
        ns.Practice.Grade(True)
    elif ex.build:
        for want in range(1, len(list(ex.build.answer.values())) + 1):
            for idx, slot in ex.build.tiles.items():
                if slot == want: ns.Practice.Tile(idx)
        ns.Practice.Check()
    else:
        for idx, o in ex.opts.items():
            if o.right: ns.Practice.Choose(idx)
    ns.Practice.Next()
shot("quick_end")
lua.execute("for _, c in pairs(Sirr.P().srs) do c.d = c.d + 30 end")
B.Show("home"); G.MOCK.Button(G.SirrBook, "Go").Click(G.MOCK.Button(G.SirrBook, "Go"))
shot("quick_new"); ns.Practice.Reveal(); shot("quick_new_checked"); ns.Practice.Hide()
B.Show("letters"); shot("letters")
B.Show("trace", "خ", 2)
T = ar.Arabic.Trace
G.MOCK.cursor = lua.table_from([300, 300]); T.Begin()
for i in range(12):
    G.MOCK.cursor = lua.table_from([300 + i * 15, 300 + (i % 4) * 8]); T.Move()
T.End()
shot("trace")
B.Show("dictionary"); shot("dictionary")
B.Show("settings"); shot("settings")
# pop quizzes (the small card): each kind as asked, checked and answered wrong; letters; the
# longest phrase and meaning of the course
G.SirrBook.Hide(G.SirrBook)
Q = ns.Quiz
def quiz_shot(name): shot(name, G.SirrPopQuiz)
def quiz_check():
    if Q.Current().reveal and not Q.Frame().yes.IsShown(Q.Frame().yes):
        b = G.MOCK.Button(G.SirrPopQuiz, "Check"); b.Click(b)
def quiz_wrong():
    ex = Q.Current()
    if ex.self:
        quiz_check(); b = Q.Frame()["no"]; b.Click(b)
    else:
        for idx, o in ex.opts.items():
            if not o.right:
                b = Q.Frame().opts[idx]; b.Click(b); break
def quiz_kinds(prefix, rounds):
    seen = set()
    for i in range(rounds):
        Q.Show()
        ex = Q.Current()
        kind = s(ex.kind)
        if kind in seen: continue
        seen.add(kind)
        quiz_shot("%s_%s" % (prefix, kind))
        if ex.reveal: quiz_check(); quiz_shot("%s_%s_checked" % (prefix, kind))
        quiz_wrong(); quiz_shot("%s_%s_wrong" % (prefix, kind))
quiz_kinds("quiz", 60)
for i in range(3):
    if Q.Current() is None: break
    if not Q.Current().answered: quiz_wrong()
    Q.Frame().next.Click(Q.Frame().next)
quiz_shot("quiz_end")
AR = ns.LANG["ar"]
kept = lua.eval("function() local p = Sirr.P(); local k = p.srs; p.srs = {}; return k end")()
lua.execute('local p = Sirr.P(); for _, c in ipairs({ "L:ب", "L:خ", "L:ض" }) do p.srs[c] = { b = 1, d = 1 } end')
quiz_kinds("quiz_letter", 30)
words = sorted(AR["words"].values(), key=lambda it: -len(s(it.a)))
longest_a, longest_m = words[0], sorted(AR["words"].values(), key=lambda it: -len(s(it.m)))[0]
for name, it in [("long_phrase", longest_a), ("long_meaning", longest_m)]:
    lua.eval("function(id) local p = Sirr.P(); p.srs = { [id] = { b = 1, d = 1 } } end")(it.id)
    seen = set()
    for i in range(60):
        Q.Show()
        ex = Q.Current(); kind = s(ex.kind)
        if kind in seen: continue
        seen.add(kind)
        quiz_shot("quiz_%s_%s" % (name, kind))
        if ex.reveal: quiz_check(); quiz_shot("quiz_%s_%s_checked" % (name, kind))
        quiz_wrong(); quiz_shot("quiz_%s_%s_wrong" % (name, kind))
lua.eval("function(k) Sirr.P().srs = k end")(kept)
print("pictures in", OUT)
