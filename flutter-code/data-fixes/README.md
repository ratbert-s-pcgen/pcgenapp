# data-fixes

The project's own changes to PCGen's game data. This repository does not carry PCGen's data
(it comes from `PCGEN_ROOT`), so the few files the project changed or added are kept here,
at the same paths as in PCGen's repository, under `data/` (and one preview sheet under `preview/`). The base is PCGen 6.09.08,
commit `798dca368e`.

How they are used:

- **Development** (`flutter run`, `flutter test`, the compatibility check): when the app
  reads a file in the `data` folder of a PCGen checkout, and this folder has a file at the
  same path, it reads this one instead (`lib/src/system/data_fixes.dart`). A file that is
  only here is read as if it were in the checkout. This needs Flutter commands to run from
  `flutter-code`, as all of them do.
- **Release builds** never read `PCGEN_ROOT`. Their data packs carry these files in
  `port-additions.zip` (`tool/pack_data.dart`).

Only changed and added files can be expressed here, not removed ones. A new `.pcc` file
would not be found, because sources are found by listing the checkout; an added `.lst`
file is found through the `.pcc` that names it.

| File | Change | Origin | Why |
|---|---|---|---|
| `data/5e/wizards_of_the_coast/srd5/srd5_backgrounds.lst` | new: the 13 SRD 5.1 backgrounds (Acolyte, Charlatan, Criminal, Entertainer, Folk Hero, Guild Artisan, Hermit, Noble, Outlander, Sage, Sailor, Soldier, Urchin), each with its skill and tool proficiencies, languages, feature and kit | commit `7c29c9cb` (build 136) | PCGen's 5e data has one background, the Acolyte (key `Background ~ Acolyte`, with No Background and Custom). This file's Acolyte (key `Acolyte`) is a second entry beside it |
| `data/5e/wizards_of_the_coast/srd5/_system_reference_document_5.0.pcc` | one line: `ABILITY:srd5_backgrounds.lst` | commit `7c29c9cb` (build 136) | loads the backgrounds |
| `data/5e/wizards_of_the_coast/srd5/srd5_kits.lst` | 12 starting-equipment kits, one per new background (Acolyte's was there) | commit `7c29c9cb` (build 136) | each background grants its kit |
| `data/homebrew/my_pathfinder_campaign/mpc__align.lst` | the 11 alignment lines are no longer commented out; "Neutral" is "True Neutral" | commit `4882646a` | in PCGen's file every line is a comment, so the campaign had no alignments |
| `preview/35e_info.html.ftl` | new: the 3.5e information preview sheet, byte for byte the same as PCGen's `preview/summary/35e_info.html.ftl`; only the path differs (the top of `preview/`, not `preview/summary/`) | the port's earlier copy of PCGen's preview sheets; the data packs have carried it since PCGen's data left this repository | kept so the packs and the list the app carries stay as they are; in development the sheet is read from `PCGEN_ROOT`'s `preview/summary/` (only `data/` files here replace a checkout's) |

The SRD 5.1 text is used under the Open Game License 1.0a, as PCGen's own 5e data is (see
`OGL.txt` in that folder of PCGen's data).

To change PCGen's data, add the file here at its PCGen path, add a row to this table with
the reason, and rebuild the data packs. A fix that PCGen takes upstream is removed here when
the base commit moves past it.
