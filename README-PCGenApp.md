# PCGenApp

PCGenApp is a port of [PCGen](https://github.com/PCGen/pcgen) 6.09.08, the open-source
character generator for tabletop role-playing games, from Java to Dart and
[Flutter](https://flutter.dev). It reads PCGen's game data (the LST and PCC files for
D&D 3.0, 3.5 and 5e, Pathfinder, Starfinder, Modern and more), opens PCGen character files,
and prints them through PCGen's own output sheets.

> **Moving in.** The code is being moved into this repository (into `flutter-code/`). Until
> that is done, this repository holds only its two documents.

**PCGenApp is not official PCGen.** It is an independent port, not made or endorsed by the
PCGen project. Report problems with PCGenApp here, not to PCGen.

## Goal and status

The goal, in order:

1. **Full compatibility with PCGen 6.09.08:** every data set loads, and every character
   reads, exports and saves exactly as Java PCGen does.
2. **Then a modern interface,** on more platforms than a Java desktop program reaches.

Status: **alpha**. The rules engine, the character files and the output sheets work, and
the interface follows Java PCGen's tabs. Compatibility is measured against Java PCGen's own
output, and the measures may only move toward Java:

- On PCGen's own test characters, about 87% of the lines of their reference output
  sheets come out exactly as Java writes them.
- On a set of more than a hundred real characters, every ability score and every
  skill total matches Java's.
- On characters built by Java PCGen itself, all but a handful of skill totals match.

What works and what doesn't, with the checks behind it: [STATUS-PCGenApp.md](STATUS-PCGenApp.md).

Until compatibility is complete, the app saves its own copy of a character (`.pcgft`)
beside the original `.pcg`, so a PCGen character file is never changed.

## Platforms

| Platform | State |
|---|---|
| Windows (desktop) | the main platform; built and tested |
| Linux, macOS (desktop) | build; not regularly tested |
| Android | builds; in progress |
| iOS, web | not supported yet |

## What you need

- **Flutter 3.47** (the project uses 3.47.9) with the **Dart 3.13** that comes with it.
  The minimum versions are in [flutter-code/pubspec.yaml](flutter-code/pubspec.yaml).
- **The platform toolchain** Flutter asks for: on Windows, Visual Studio with "Desktop
  development with C++"; on macOS, Xcode; on Linux, the packages `flutter doctor` lists.
  Run `flutter doctor` to see what is missing.
- **Git.**

### PCGen's data

PCGenApp does not include PCGen's game data. It reads PCGen's data from one of these:

- **In the app:** on the first run, the app offers to download PCGen's data, or to use the
  folder of an existing Java PCGen installation (also in Preferences > Location).
- **For development:** a checkout of [PCGen](https://github.com/PCGen/pcgen) at commit
  `798dca368e` (version 6.09.08). Point the environment variable `PCGEN_ROOT` at it.
  Development runs, the tests that need data, and the comparison tools take PCGen's
  `data`, `system`, `outputsheets` and `preview` folders from there. Without
  `PCGEN_ROOT`, they look in the folder above `flutter-code/`, which is where PCGen's own
  folders are if this repository is placed inside a PCGen checkout.

A release build never reads `PCGEN_ROOT`; it uses the folders chosen in the app.

## Build and run

All commands run in the `flutter-code` folder:

```
cd flutter-code
flutter pub get
flutter run -d windows
```

`flutter run` builds a debug version and starts it. Use `-d linux` or `-d macos` on
those systems.

Release builds:

| Command | Output |
|---|---|
| `flutter build windows` | `build/windows/x64/runner/Release/PCGenApp.exe` |
| `flutter build linux` | `build/linux/x64/release/bundle/PCGenApp` |
| `flutter build macos` | `build/macos/Build/Products/Release/PCGenApp.app` |
| `flutter build apk` | `build/app/outputs/flutter-apk/app-release.apk` |

**Keep test runs away from real characters.** The app keeps characters in
`Documents/PCGen/characters`, the same folder as Java PCGen. When you try a development
build, point your user folder at a test folder (on Windows, set `USERPROFILE` before
starting it), and work on copies of characters, never the originals.

## Test

From the `flutter-code` folder:

```
flutter analyze
flutter test
```

- `flutter analyze` must report no errors. The code has a known list of warnings and
  infos; a change may not add to it.
- `flutter test` runs the unit and widget tests. They need no PCGen data: a test that
  needs data takes it from `PCGEN_ROOT`, and is skipped without it.
- **The compatibility check** is slow and needs `PCGEN_ROOT`:

  ```
  flutter test --tags compat --run-skipped
  ```

  It loads every PCGen test character, exports it through PCGen's test output sheet, saves
  and reloads it, and compares the results with Java's. Its reports are written to
  `build/compat` (`FP_COMPAT_OUT` changes that).

Beyond these, the project measures each change against Java PCGen's exports of private
characters. Those characters and their Java exports are not published, so the tools that
compare them are not part of this repository; the method is described in
[CONTRIBUTING-PCGenApp.md](CONTRIBUTING-PCGenApp.md).

## Layout

| Path | Holds |
|---|---|
| `README-PCGenApp.md` | this file |
| `flutter-code/lib` | the app: the rules engine, character files, export, interface |
| `flutter-code/test` | unit and widget tests; `test/compat` holds the compatibility check |
| `flutter-code/tool` | development tools (licence headers, data packs, icons) |
| `flutter-code/assets` | images, fonts, translations, licences |
| `flutter-code/docs` | design notes and build details |
| `flutter-code/android`, `ios`, `linux`, `macos`, `web`, `windows` | the Flutter platform projects |
| `flutter-code/example-characters` | example characters made by the project, for trying the app |
| `CONTRIBUTING-PCGenApp.md` | how work is done, and how to contribute |

**Why this layout.** Every file in this repository has a path that PCGen's own repository
does not have: the whole app sits in `flutter-code/` (beside PCGen's Java `code/`), and this readme
and the contributing guide have their own names. So the
repository could one day be merged into PCGen's repository as additions only, without
changing any file already there. That is also why there is no top-level `README.md`,
`LICENSE`, `.gitignore`, `docs/` or `.github/`, and why PCGen's data is not copied
here.

## Licence and credits

- **Licence.** Like PCGen, PCGenApp is licensed under the
  [GNU Lesser General Public License 2.1](flutter-code/LICENSE), or (at your option) any
  later version.
- **Derived from PCGen.** PCGenApp is a port of PCGen, by the PCGen contributors
  ([pcgen.org](http://pcgen.org)). Each ported source file keeps the copyright lines of the
  Java file it was translated from, and names that file.
- **The port.** Copyright (C) 2026 William John de'Lara.
- **AI assistance.** PCGenApp is developed with AI assistance (Anthropic's Claude), under
  the project owner's direction and review.
- **Game data.** PCGen's data is published by the PCGen project under the Open Game
  License 1.0a, or under the licence each publisher granted to PCGen, as each data set
  states.
- **Trademarks.** Dungeons & Dragons, Pathfinder, Starfinder and other game and publisher
  names are trademarks of their owners. PCGenApp is not affiliated with or endorsed by
  them, or by the PCGen project.

## Contributing

Issues and pull requests are welcome at
[ratbert-s-pcgen/pcgenapp](https://github.com/ratbert-s-pcgen/pcgenapp). Read
[CONTRIBUTING-PCGenApp.md](CONTRIBUTING-PCGenApp.md) first: it explains how changes are
checked against Java PCGen, and what a change needs before it is merged.
