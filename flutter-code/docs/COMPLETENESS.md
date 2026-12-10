# How complete is PCGenApp?

PCGenApp is **alpha** software. In short: what it does, it mostly does the same way as Java
PCGen (about 86%), but about half of Java PCGen's features are not there yet (about 47%).
This page gives the two numbers:

1. **Compatibility with Java PCGen:** how much of what Java PCGen reads, works out, prints and
   saves the app does the same way. This is measured, and the table below gives the result.
2. **Features complete: about 47%.** How many of Java PCGen's tabs, menus, dialogs and
   actions are in the app; see [Features complete](#features-complete).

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

**47%** of Java PCGen's user-facing features are in PCGenApp (56 work, 63 partly, 68 missing, of 187 features).

This is a count of features as a user sees them, not of how correct the numbers are (the compatibility table above measures that).

- **What was counted.** Every tab and sub-tab part, menu item, dialog, preference page and major action of Java PCGen 6.09.08 (`798dca368e`), listed from its source: 189 features in 23 areas. Two are left out of the score: the LST data converter (a separate tool) and the Java plugin mechanism.
- **How it was scored.** Each feature was looked for in the running app and in its source. Works = 1, partly = 0.5, missing = 0. "Partly" means a real part is there, or the same thing can be done only in a different place than in PCGen. A menu item that only says "not ported" counts as missing. The percentages are computed by a script from the table.
- **Build checked.** PCGenApp 0.1.180-alpha, commit `ecfbc29e`, Windows, 2026-12-10, with the example characters in `example-characters/`.
- **Checked twice.** A second, independent check of 20 features chosen at random agreed on 17; the other 3 differed by half a step each and leave the total at 47%.
- **Not counted in PCGenApp's favour.** Features PCGen does not have (the History tab, character archives, the data sets screen) add nothing to the score.

| Area | Scored rows | Works | Partly | Missing | Not counted | % |
|---|---|---|---|---|---|---|
| Main window | 11 | 3 | 5 | 3 | 0 | 50% |
| File menu | 18 | 7 | 4 | 7 | 0 | 50% |
| Edit menu | 3 | 0 | 1 | 2 | 0 | 17% |
| Sources menu | 5 | 2 | 2 | 1 | 0 | 60% |
| Source selection | 12 | 4 | 4 | 4 | 0 | 50% |
| Tools menu | 6 | 1 | 0 | 5 | 0 | 17% |
| Help menu | 4 | 1 | 2 | 1 | 0 | 50% |
| Summary tab | 16 | 6 | 7 | 3 | 0 | 59% |
| Race tab | 4 | 3 | 1 | 0 | 0 | 88% |
| Templates tab | 3 | 1 | 2 | 0 | 0 | 67% |
| Class tab | 7 | 3 | 3 | 1 | 0 | 64% |
| Skills tab | 6 | 0 | 4 | 2 | 0 | 33% |
| Abilities tab | 6 | 4 | 2 | 0 | 0 | 83% |
| Domains tab | 5 | 2 | 2 | 1 | 0 | 60% |
| Spells tab | 11 | 2 | 3 | 6 | 0 | 32% |
| Inventory tab | 17 | 5 | 8 | 4 | 0 | 53% |
| Description tab | 6 | 0 | 2 | 4 | 0 | 17% |
| Temporary bonus tab | 4 | 0 | 2 | 2 | 0 | 25% |
| Companions tab | 7 | 5 | 2 | 0 | 0 | 86% |
| Character sheet tab | 4 | 2 | 0 | 2 | 0 | 50% |
| Dialogs | 11 | 2 | 6 | 3 | 0 | 45% |
| Preferences | 17 | 3 | 0 | 14 | 0 | 18% |
| Other | 4 | 0 | 1 | 3 | 2 | 12% |
| **All** | 187 | 56 | 63 | 68 | 2 | 47% |

The largest gaps: most preference pages, the Tools menu (log, calculator, core view, solver view), party files, printing and PDF, kits, spell books and metamagic, the biography, portrait and campaign history pages, and temporary bonuses taken from the data.
