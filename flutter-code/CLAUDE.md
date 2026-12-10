# PCGenApp: notes for AI assistants

PCGenApp is a Dart and Flutter port of Java PCGen 6.09.08 (commit `798dca368e`), the
open-source character generator for tabletop role-playing games. This folder,
`flutter-code`, holds the whole Flutter project. How to build, run and test is in
[../README-PCGenApp.md](../README-PCGenApp.md) and [docs/BUILD.md](docs/BUILD.md); how work
is done (tickets, tests, measures, review) is in
[../CONTRIBUTING-PCGenApp.md](../CONTRIBUTING-PCGenApp.md). Follow those.

## Java is the specification

The port does what Java PCGen 6.09.08 does. To change behaviour, read the Java source first
and cite it (file and lines). A difference from Java is a bug in the port, unless it is a
known Java bug listed as such. Most Dart files translate one Java class and name it near the
top; keep Java's structure, so the two can be read side by side.

## Layout

| Path | Holds |
|---|---|
| `lib` | the app: rules engine, character files, export, interface |
| `test` | unit and widget tests; `test/compat` compares with Java's output |
| `tool` | development tools (licence headers, data packs, layout check) |
| `data-fixes` | the project's own changes to PCGen's data, at PCGen's paths |
| `assets` | images, fonts, translations, licences |
| `docs` | design notes and build details |
| `android`, `ios`, `linux`, `macos`, `web`, `windows` | the platform projects |

The repository carries no PCGen data. Development runs and tests read `data`, `system`,
`outputsheets` and `preview` from a PCGen checkout named by the environment variable
`PCGEN_ROOT` (else the folder above `flutter-code` when that is a PCGen checkout). Tests
that need the data skip without it.

## Commands

Run them in `flutter-code`:

```
flutter pub get
flutter analyze
flutter test
flutter test --tags compat --run-skipped     # slow; needs PCGEN_ROOT
dart run tool/check_repo_layout.dart          # the repository layout rule
```

- `flutter analyze` must show no new errors, warnings or infos.
- Every change comes with tests that fail when the change is undone.
- Never run tests against real characters: point the user folder (`USERPROFILE` on
  Windows) at a scratch folder, and work on copies.
- Branches do not change the build number; it is bumped when a branch is merged.

## Code notes

- **Character sheets.** `HtmlSheetPanel` renders an FTL template through the FTL engine
  (`lib/src/io/freemarker`, token values from `pcgen_token_api.dart`) into Flutter widgets
  (`ftl_widget_renderer.dart`).
- **Character files** are Java's PCG version 2 format (`lib/src/io`). The port's own lines
  start with `FLUTTERPCG_`, which Java ignores; sheet input values use Java's own
  `PREVIEWVAR:key|value` tag.
- **Bonuses** come from the bonus engine, as in Java, never from hard-coded formulas.
- **Missing features stay visible.** Do not hide a stub's message or return a dummy value to
  silence it: implement the feature or leave the stub.
- **Licence headers.** Each Dart file starts with the header `tool/licence` writes; see
  "Licence headers" in CONTRIBUTING-PCGenApp.md.
