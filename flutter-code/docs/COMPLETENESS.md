# How complete is PCGenApp?

PCGenApp is **alpha** software. This page gives two numbers:

1. **Compatibility with Java PCGen:** how much of what Java PCGen reads, works out, prints and
   saves the app does the same way. This is measured, and the table below gives the result.
2. **Features complete:** how many of Java PCGen's tabs, menus, dialogs and actions work in
   the app. This count is being made now and is not finished yet; see
   [Features complete](#features-complete).

The detail behind each number, and what has not been checked, is in
[STATUS-PCGenApp.md](../../STATUS-PCGenApp.md).

## Compatibility with Java PCGen: about 86%

These are measurements of commit `7f0d2405` (build 180, version 0.1.180-alpha), compared with
Java PCGen 6.09.08 (commit `798dca368e`) run on the same characters and the same data. The
code now in this repository measured the same on every number.

| Area | Result | % |
|---|---|---|
| Loading game data: the sources that load on their own | 533 of 533 | 100% |
| Saving and reopening a character: same export after reload (test characters; real play characters) | 40 of 40; 118 of 118 | 100% |
| Opening PCGen's own test characters with all their sources | 40 of 42 | 95% |
| Character numbers (hit points, ability scores, skills and more) match Java: example characters | 139 of 152 | 91% |
| Printing through PCGen's FreeMarker output sheets (`.ftl`): lines the same as Java's | 56,628 of 64,711 | 88% |
| Character numbers match Java: characters built in Java PCGen | 57 of 66 | 86% |
| Spell lists on the sheet match Java's | 571 of 690 | 83% |
| The saved file: Java's lines also found in the app's file | 4,865 of 6,942 | 70% |
| PCGen's token output sheets (`csheet_*`, `psheet_*`): token lines the same as Java's | 103,870 of 166,004 | 63% |
| **Average of the nine areas** | | **≈ 86%** |

The average gives each area the same weight. It is a summary, not a measurement of its own.

## Features complete

**Not counted yet.** The count is in progress and works like this:

- List every user-facing feature of Java PCGen 6.09.08: each tab and sub-tab, menu item,
  dialog, preference page and major action.
- Check each one in the app and mark it *works*, *partly works* or *missing*.
- Score works = 1, partly = ½, missing = 0, overall and per area.

The result will replace this section when it is done.
