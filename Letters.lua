-- Sirr — the alphabet: all 28 letters, set right to left like the script. Click one to hear its
-- name and see its four joined shapes, how to say it, and an example word. Sand tiles are the six
-- letters that never join to the letter after them; a green mark means you keep getting it right.
-- Part of Sirr: Arabic: a tab it brings to the book (it reaches the core only through Sirr).

local _, ns = ...
local A = ns.Arabic or {}
ns.Arabic = A
local selected = 1

function A.LettersPage(page, pick)
    local U, B = Sirr.UI, Sirr.Book
    if page.holder then page.holder:Hide() end
    Sirr.Practice.Hide()
    if pick then selected = pick end
    local h = CreateFrame("Frame", nil, page)
    h:SetAllPoints()
    page.holder = h
    local title = U.Text(h, 30, U.INK)
    title:SetPoint("TOPLEFT", 24, -20)
    title:SetText("The 28 letters")
    local about = U.Text(h, 15, U.FADED)
    about:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -4); about:SetWidth(560)
    about:SetText("Read right to left, from the top right. Sand tiles never join the next letter.")
    local top = 20 + U.Height(title) + 4 + U.Height(about, 560) + 10

    local known = Sirr.P().known
    for i, L in ipairs(ns.DATA.letters) do
        local row, col = math.floor((i - 1) / 7), (i - 1) % 7
        local b = U.Button(h, "", 76, 100, function() selected = i; Sirr.Speech.Say(L.n); B.Show("letters") end, "plain", 36)
        b:SetPoint("TOPLEFT", 24 + (6 - col) * 82, -top - row * 106)   -- right to left
        U.Target(b.text)
        b.text:ClearAllPoints()
        b.text:SetPoint("TOP", 0, -3); b.text:SetWidth(70)
        b.text:SetText(L.cs)
        local t = U.Text(b, 13, U.FADED, "CENTER")
        t:SetPoint("BOTTOM", 0, 3); t:SetWidth(70)
        t:SetText(L.t)
        if not L.j then b.bg:SetVertexColor(0.93, 0.83, 0.62, 1) end
        if i == selected then U.SetBorderColor(b, U.WINE, 1) end
        if (known[L.c] or 0) >= 3 then
            local dot = U.Tex(b, "OVERLAY", U.OK[1], U.OK[2], U.OK[3], 1)
            dot:SetSize(9, 9); dot:SetPoint("TOPLEFT", 6, -6)
        end
    end

    -- the chosen letter
    local L = ns.DATA.letters[selected]
    local d = U.Card(h, 400, 540)
    d:SetPoint("TOPRIGHT", -24, -20)
    -- top to bottom, each as tall as its text; the example word and the buttons at the bottom
    local function Put(fs, y, x, width, point)
        fs:ClearAllPoints()
        fs:SetPoint(point or "TOP", d, point or "TOP", x or 0, -y); fs:SetWidth(width)
        return y + (point and U.Height(fs, width) or U.Fit(fs, width))   -- (paragraphs wrap as they are)
    end
    local big = U.TText(d, 80, U.WINE, "CENTER")
    big:SetText(L.cs)
    local y = Put(big, 2, 0, 380) + 2
    local name = U.TText(d, 18, U.INK, "CENTER")
    name:SetText(("%s  ·  %s  ·  sound  %s"):format(L.name, L.ns, L.t))
    y = Put(name, y, 0, 380) + 6
    local tip = U.TText(d, 15, U.INK)
    tip:SetText(L.tip)
    y = Put(tip, y, 16, 368, "TOPLEFT") + 10
    local labels = { "alone", "start", "middle", "end" }
    for i = 1, 4 do
        local box = U.Card(d, 86, 96)
        box:SetPoint("TOPRIGHT", -16 - (i - 1) * 92, -y)   -- right to left
        local f = U.TText(box, 38, U.INK, "CENTER")
        f:SetPoint("TOP", 0, -2); f:SetWidth(84)
        f:SetText(L.forms[i])
        local l = U.Text(box, 12, U.FADED, "CENTER")
        l:SetPoint("BOTTOM", 0, 3); l:SetWidth(84)
        l:SetText(labels[i])
    end
    y = y + 96 + 8
    if not L.j then
        local nj = U.Text(d, 13, U.FADED)
        nj:SetText("This letter never joins to the one after it, so its start and middle shapes match its alone and end shapes.")
        Put(nj, y, 16, 368, "TOPLEFT")
    end
    local word = U.TText(d, 34, U.INK, "RIGHT")
    word:SetPoint("BOTTOMRIGHT", -16, 54); word:SetWidth(190)
    word:SetText(L.ws)
    U.Fit(word, 190)
    local wm = U.Text(d, 15, U.INK)
    wm:SetPoint("BOTTOMLEFT", 16, 58); wm:SetWidth(170); wm:SetJustifyV("BOTTOM")
    wm:SetText(L.wt .. "  ·  " .. L.wm)
    U.Fit(wm, 170)
    local hn = U.Button(d, "Hear the name", 130, 30, function() Sirr.Speech.Say(L.n) end)
    hn:SetPoint("BOTTOMLEFT", 16, 16)
    local hw = U.Button(d, "Hear the word", 130, 30, function() Sirr.Speech.Say(L.w) end)
    hw:SetPoint("LEFT", hn, "RIGHT", 6, 0)
    local tr = U.Button(d, "Trace it", 100, 30, function() B.Show("trace", L.c, 1) end, "main")
    tr:SetPoint("LEFT", hw, "RIGHT", 6, 0)
end

