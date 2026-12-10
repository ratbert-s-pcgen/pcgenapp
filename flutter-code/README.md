# flutter-code

This folder holds the whole PCGenApp Flutter project: `pubspec.yaml`, the app in `lib`,
the tests in `test`, the development tools in `tool`, the assets, and the platform
projects (`android`, `ios`, `linux`, `macos`, `web`, `windows`).

| Path | Holds |
|---|---|
| `lib` | the app: the rules engine, character files, export, interface |
| `test` | unit and widget tests; `test/compat` holds the compatibility check |
| `tool` | development tools (licence headers, data packs, icons) |
| `assets` | images, fonts, translations, licences |
| `docs` | design notes and build details |
| `example-characters` | example characters made by the project (no personal data) |
| `android`, `ios`, `linux`, `macos`, `web`, `windows` | the Flutter platform projects |

Run every Flutter command from this folder. How to build, run and test is in
[../README-PCGenApp.md](../README-PCGenApp.md); how work is done is in
[../CONTRIBUTING-PCGenApp.md](../CONTRIBUTING-PCGenApp.md).

The project sits in its own folder, beside PCGen's Java `code/`, so that this repository
could be merged into PCGen's own as additions only.
