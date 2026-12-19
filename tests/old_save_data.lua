-- A save from Sirr 1.x (Arabic only, before languages), shaped as the game wrote it: progress at the
-- top level, the voice as one name, and one review card the old version left broken.
SirrDB = {
    xp = 140,
    done = { e1 = true, s1 = true },
    srs = {
        ["L:ب"] = { b = 2, d = 20430 },
        ["L:ت"] = { b = 0, d = 20420 },
        ["W:أَب"] = { b = 3, d = 20440 },
        ["W:بَاب"] = "broken",
    },
    known = { ["ب"] = 3, ["ت"] = 1 },
    streak = { d = 20425, n = 4 },
    traced = 7,
    set = { voice = "Microsoft Naayf - Arabic (Saudi)", scale = 1.2, volume = 55, mute = false,
            minimap = { angle = 190, hidden = false } },
}
