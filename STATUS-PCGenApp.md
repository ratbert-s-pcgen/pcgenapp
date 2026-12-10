# PCGenApp status

PCGenApp is **alpha** software. This page says plainly what works, what partly works, what
does not work yet, and what has not been checked. It is meant for anyone trying a test
build.

**Every "works" claim names the check behind it.** The numbers come from one measurement
of commit `7f0d2405` (build 180, version 0.1.180-alpha), compared with Java PCGen 6.09.08
(commit `798dca368e`) run on the same characters and the same data. When a later build is
measured, this page is updated. Anything no check covers is listed under
[Not checked](#not-checked), not under "works".

**In one number:** compatibility with Java PCGen is about 86%; see
[flutter-code/docs/COMPLETENESS.md](flutter-code/docs/COMPLETENESS.md) for the breakdown and
for the features-complete count.

**Keep your characters safe.** Try the app on copies of your characters. The app never
writes over a PCGen `.pcg` file: it saves its own copy (`.pcgft`) beside it. Even so, use
copies.

## Works

These are measured against Java PCGen's own output for the same characters.

| What | How it was checked | Result |
|---|---|---|
| Reading PCGen character files (`.pcg`) | PCGen's own 42 test characters, opened in the app | 40 of 42 open with all their sources (the 2 others are very old files; see Partly works) |
| Character numbers on real play characters | 118 real play characters (a private set, not published), each exported by the app and by Java PCGen, and compared number by number | all 118 match Java on base attack, hit points, AC (normal, touch, flat-footed), initiative, the three saves, all six ability modifiers, every skill total and rank, and spells per day at every level. All 4,107 skill lines match. |
| Character numbers on example characters | 152 example characters across several game modes, compared the same way | 139 of 152 match Java on all of the numbers above (hit points 150, ability scores 150, skill totals 140) |
| Character numbers on characters built in Java PCGen | 66 characters made in Java PCGen 6.09.08, compared the same way | 57 of 66 match Java on all of the numbers above |
| Companions (familiars, animal companions) opened with their master | 27 companion files; Java exports exist for 14 | 11 of the 14 match Java on all the numbers above |
| Printing a character through PCGen's FreeMarker output sheets (`.ftl`) | PCGen's 32 test characters with a reference sheet, exported through PCGen's test sheet and compared line by line with Java's | 56,628 of 64,711 lines (87.5%) are exactly as Java writes them |
| Saving and reopening a character | Each of the 40 opened test characters saved by the app, read back and exported again | 40 of 40 give the same export after the reload; 2 fields in 2 files are lost by the save |
| Saving and reopening real play characters | The 118 real characters, saved and reloaded | 118 of 118 give the same facts and the same export; 0 errors |
| Loading game data | All 680 `.pcc` source files in PCGen 6.09.08's data | 533 of the 533 sources that can load on their own load with no missing or unreadable file (the rest load only as part of another source, as in Java). See Partly works for what is dropped. |

## Partly works

| What | State | Check |
|---|---|---|
| Loading every rule in the data | 181 of the 533 sources load with nothing lost. In 301 sources the loader reports something it dropped. 202 data files are of a kind the app does not read yet (8,125 lines). | the data coverage report of the measurement above |
| Spell lists on the sheet | On the 118 real characters, 571 of 690 spell-level lists have the same spells as Java's | the real-character comparison |
| The saved file matches Java's | Compared with Java PCGen re-saving the same 40 test characters, 4,865 of 6,942 of Java's lines (70.1%) are in the app's file. The app writes its own `.pcgft` copy, so this does not change your `.pcg`. | the round-trip report of the measurement |
| Very old character files | 22 of 24 test characters saved by PCGen versions before 6 open; 2 do not | the round-trip report |
| PCGen's token output sheets (`csheet_*.htm`, `.xml`, `.txt`, and the `psheet_*` party sheets) | The engine is being ported. On 109 token sheets, 103,870 of 166,004 token lines (62.6%) match Java. They are **not yet offered in File > Export**. | the token-sheet comparison of the measurement |
| Game modes without a FreeMarker sheet | Six game modes have only old-style `.htm` sheets, which the app cannot print yet | (FP-145) |
| Matching Java PCGen's window | The app has Java PCGen's tabs, but some sub-tabs, dialogs and choosers are not there yet or differ (for example the Preferences dialog, the Item Customizer, the Summary tab's layout) | not measured; known from the open tickets |
| Android | The app builds for Android; it has not been tested there | not checked |

## Does not work yet

- **PDF output and print preview** (PCGen's FOP sheets). Not started (FP-213).
- **Party export** (File > Export for the whole party, the `psheet_*` sheets).
- **Saving back into PCGen's `.pcg` format** as the file you work on: the app keeps its own
  `.pcgft` copy until it reads and writes `.pcg` exactly as Java does.
- **iOS and web.** Not supported.

## Known problems

Open problems found in testing. The numbers are the project's ticket numbers; they will
become GitHub issues.

- **Opening a character can fail silently** when the characters-folder setting is not set and
  Windows cannot find the Documents folder: nothing opens and no message is shown (FP-216 a).
  Setting the characters folder in Preferences avoids it.
- **Data Packs: "Remove the latest copy"** asks for no confirmation and leaves a small file
  behind (FP-216 b).
- **The Open Character dialog forgets a folder you typed** the next time it opens (FP-216 c).
- **One example character logs "granted abilities did not settle"** when opened; the cause is
  not yet known (FP-216 d).
- **The app still shows PCGen's logo.** It is being replaced by PCGenApp's own logo before
  the first test release (FP-217).
- **Test builds are not signed.** Windows SmartScreen warns before the first start; choose
  "More info", then "Run anyway", only for a zip you downloaded from this repository.
- **Some automatic feats are missing** on one test character: Java lists them, the app does not (FP-189).

### Where the app deliberately differs from Java PCGen

Where Java PCGen 6.09.08 shows a value that comes from a bug in Java, the app shows the
correct value instead. "Confirmed" means a Java PCGen run showed the bug; "suspected" means
it was found by reading Java's code and has not been confirmed in a run yet.

- The special-licence dialog shows each licence line on its own line; Java shows them as one
  list in brackets (confirmed).
- The equipment customiser does not let you buy a scroll or wand with no spell on it for
  0 gp (confirmed).
- A class whose data gives caster level 2 shows 2; Java shows 1 in one lookup path (seen in one measured character).
- Skills that the data removes are not shown on the sheet (suspected).
- The Allow Debt box keeps the value saved in the character (suspected).
- Each open character has its own funds panel (suspected).
- A customised item's name has no stray leading space (suspected).
- The Language page of Preferences shows the saved choice after a restart, shows no
  "... not defined." tooltips, and fills in the unit-set label (suspected).
- The German and Portuguese Summary tab show the stat total (suspected).

## Not checked

These have **not** been checked by any measurement yet. They may work; nobody has shown it.

- The first start of a release build: downloading PCGen's data, or pointing the app at an
  existing Java PCGen installation.
- Making a new character, levelling up, and buying equipment, in the window.
- Exporting from File > Export to a file and opening it in a browser has been tried in the
  window on a development build, but not yet on a release build.
- Linux and macOS builds.
- Android, beyond building.
- Game modes and data sets outside the characters above.
- Speed and memory on large data sets.

## Trying it and reporting problems

1. Use copies of your characters, never the originals.
2. Note the PCGenApp version (in the zip name, or Help > About) and the game mode and sources you loaded.
3. Report each problem as an issue at
   [ratbert-s-pcgen/pcgenapp](https://github.com/ratbert-s-pcgen/pcgenapp/issues), with
   this text filled in:

```
**PCGenApp version:**
**System:** (Windows 11, ...)
**Game mode and sources:**
**What I did:** (steps, from opening the app)
**What happened:**
**What Java PCGen 6.09.08 does with the same character, if you know:**
**Character file:** (attach a copy only if you are happy for it to be public)
```

Problems with PCGenApp belong here, not with the PCGen project.
