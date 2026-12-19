#!/usr/bin/env python3
"""The text-fit check with Arabic: runs the core's tools/check_layout.py (from $SIRR_CORE, default
../Sirr) over every page with this module loaded, plus the Letters tab with each letter chosen and
the Trace tab with each letter and shape. Exit 0 when every text fits, else one line per problem.

    python3 tools/check_layout.py [--sizes small,default,4k]
"""
import os, sys

HERE = os.path.dirname(os.path.abspath(__file__))
ADDON = os.path.dirname(HERE)
CORE = os.path.abspath(os.environ.get("SIRR_CORE") or os.path.join(ADDON, "..", "Sirr"))
if not os.path.isfile(os.path.join(CORE, "tools", "check_layout.py")):
    sys.exit("The core isn't at %s: clone Sirr next to this folder, or set SIRR_CORE" % CORE)
sys.path.insert(0, os.path.join(CORE, "tools"))
import check_layout


def letters_and_trace(ck, game, H, snap):
    """The Letters tab with each letter chosen; Trace with each letter, and each shape of one."""
    B, letters = game.ns.Book, game.mod.DATA.letters
    for i in range(1, len(letters) + 1):
        B.Show("letters", i); snap("tab letters, letter %d" % i)
    for i in range(1, len(letters) + 1):
        B.Show("trace", letters[i].c, 1); snap("tab trace, letter %d" % i)
    for f in range(2, 5):
        B.Show("trace", letters[7].c, f); snap("tab trace, letter 7 shape %d" % f)


if __name__ == "__main__":
    sys.exit(check_layout.main(module=ADDON, extra=letters_and_trace, default_langs="ar"))
