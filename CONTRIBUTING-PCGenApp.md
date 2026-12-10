# How work is done on PCGenApp

PCGenApp is a port of [PCGen](https://github.com/PCGen/pcgen) 6.09.08 from Java to
Dart and Flutter. Its first goal is full compatibility: every data set loads, and every
character reads, exports and saves as Java PCGen does. This file describes how changes are
made and checked, so that anyone can work the same way. Building and testing are in
[README-PCGenApp.md](README-PCGenApp.md).

PCGenApp is developed with AI assistance (Anthropic's Claude), under the project owner's
direction and review. The steps below apply to every change, whoever or whatever writes
it: the same tickets, review, blind check and measures.

## Principles

1. **Java is the specification.** Every behaviour follows the Java source of PCGen
   6.09.08 (commit `798dca368e`). A change cites the Java file and lines it follows, in
   the code comment and in its report, for example `BonusManager.java 1191-1283`.
2. **Correct, not bug-compatible.** Where Java is clearly wrong, the port does the right
   thing and the case is written down as a Java bug (see "Java bugs"). A Java bug is
   never copied silently, and never "fixed" silently either.
3. **Measured, not assumed.** A change is judged by numbers against Java's own output.
   The measures may only move toward Java, and every line that moves is explained.
4. **No rules in widgets.** Interface code shows data and passes the user's choices on.
   Every game rule lives behind the character facade, as in Java's `CharacterFacade`.
5. **Small, checked steps.** One ticket, one branch. The person who writes a change never
   checks it.

## Tickets

All work starts from a ticket, `FP-<n>`. A ticket says:

- what is wrong or wanted, and which Java class defines the right behaviour;
- **Done when:** a short list of points that can be checked;
- the standard done-criteria below, which every ticket includes without repeating them.

A ticket that turns out larger than written is split before the work goes on (`FP-<n>a`,
`FP-<n>b`), each part with its own branch and check. A real problem found outside the
ticket becomes a new ticket, not extra work on the current one.

### Standard done-criteria

1. One branch per ticket, `fp-<n>-<short-name>`, from the current `master`.
2. The change follows Java, and cites the Java file and lines.
3. Tests for the new behaviour that **fail when the change is undone** (see "Tests that
   bite"). The whole suite passes.
4. `flutter analyze`: no error, no new warning, no new info, compared with the branch's
   base.
5. The measures (below) are at or above the base's, and every line that moved is
   explained.
6. Only this ticket's changes. Files that the Flutter tool rewrites by itself are not
   committed.
7. Every new source file has its licence header (see "Licence headers").
8. A report: the cause, the change, the commands run with their real results, the undo
   checks, and what was not done or not tested.

## Review and the blind check

```
ticket -> worker: branch, tests, measures, report
       -> review: the diff read against the Java source
       -> blind acceptance check (and an app check for anything with an interface)
       -> merge into master, build number bumped
       -> master measured again
```

- **Review.** A second reader checks the change against the Java source. Findings are
  either blocking (fixed before merge) or notes (fixed now if small, else a new ticket).
- **Blind acceptance check.** An independent checker gets only the ticket, the branch and
  its head commit. It does not read the worker's report or numbers. It checks each "Done
  when" point, runs its own measures, and undoes a sample of the change to see the tests
  fail. If the check could not stay blind, its report says so.
- **App check.** Anything with an interface is run in the app beside Java PCGen and
  compared, with test characters in a separate user folder.

## Tests that bite

A passing test proves little unless it can fail. For each behaviour a change adds, the
worker undoes or breaks that code on purpose and runs the tests: every such undo must make
a test fail. An undo that no test catches means a missing test, which is added before the
merge. An undo that only stops the code compiling proves nothing; it is rewritten so that
it compiles.

## Measures

Three kinds of measure compare the port with Java PCGen:

- **Export:** PCGen's own test characters, exported through PCGen's test output sheet,
  line by line against Java's reference sheets (`flutter test --tags compat
  --run-skipped`).
- **Characters:** sets of real characters, exported by the port and by Java PCGen 6.09.08,
  compared field by field (ability scores, skills, saves, combat, and more).
- **Token sheets:** the output sheets' tokens, compared with Java's output.

A change may only move a measure toward Java. Every line that changes is explained against
Java's own value. A move away from Java blocks the merge. A line where the port is correct
and Java has a listed bug is counted apart, not as a difference.

## Java bugs

When Java does something clearly wrong, the port does the right thing, and the case is
written down as a Java bug, `JB-<n>`: the Java file and line, how it was seen (by reading
the source, or in a real Java run), and what the port does instead. A suspected Java bug is
confirmed by a real Java PCGen run before the port departs from Java. Nothing is reported to
the PCGen project without the project owner's agreement.

## Branches, merges and builds

- Branches merge into `master` with `git merge --no-ff`. A branch is never rebased; to
  catch up, it merges `master` into itself.
- If a merge conflicts, the branch merges `master`, resolves the conflict keeping both
  sides' behaviour, and the resolution is reviewed.
- Each merge into `master` bumps the build number (`flutter-code/lib/src/version.dart` and the build
  number in `flutter-code/pubspec.yaml`). Branches do not change it.
- Nothing is pushed to the public repository, and nothing is deleted, without the
  project owner's agreement.

## Licence headers

The project follows PCGen's own source style:

- Every Dart file starts with one header comment: the copyright lines, then the GNU LGPL
  2.1 ("or any later version") notice.
- A file ported from Java keeps the original Java file's copyright lines, unchanged and
  oldest first, then adds the port's line, and names its original with a
  `Translation of <java.class.Name>` line.
- A file with no Java original carries the port's line, and is listed in
  `flutter-code/tool/licence/based-on.tsv` as based on PCGen or entirely the port's own.
- The port's line is exactly `Copyright (C) 2026 William John de'Lara`. Other
  contributors add their own line below it.
- `flutter-code/tool/licence/licence_headers.py` applies and checks the headers.

## Data and characters are never committed

- **PCGen's data** (`data`, `system`, `outputsheets`, `preview`) is not part of this
  repository. Development and the tests read it from a PCGen checkout through
  `PCGEN_ROOT`.
- **Characters** are never committed, with one exception: the project's own example
  characters in `flutter-code/example-characters/`, made by the project with Java PCGen,
  with invented names and every personal field blank. No character belonging to a person
  is ever committed, nor its Java export. Reports about private characters give counts
  only, never names.
- Tests make their own small data in temporary folders, or read PCGen's own test files
  through `PCGEN_ROOT`.

## Identity

- Copyright lines use exactly `William John de'Lara`.
- Any short name, account, author or id uses `ratbert`. Commits are made as `ratbert`.
- No other personal name, account or email address appears in the code, the
  documents or commit messages.

## Layout rule

The repository adds files only at paths that PCGen's own repository does not have: the
app lives in `flutter-code/` (beside PCGen's Java `code/`), and the top-level documents
are `README-PCGenApp.md` and this file, `CONTRIBUTING-PCGenApp.md`. Do not add other
top-level files or folders, and do not use names that PCGen's `.gitignore` would hide
(such as `bin/`, `out/`, `target/` or `.idea/`). This keeps the repository mergeable into
PCGen's as additions only.

## Contributing from outside

- **Report a problem** as an issue at
  [ratbert-s-pcgen/pcgenapp](https://github.com/ratbert-s-pcgen/pcgenapp/issues). Say what
  you did, what PCGenApp did, and what Java PCGen 6.09.08 does with the same data and
  character. Attach a character file only if it is yours to share, and only if you are
  happy for it to be public; otherwise describe the character.
- **Offer a change** as a pull request from a branch of your fork. It needs everything a
  ticket's done-criteria ask: the Java file and lines it follows, tests that bite, a
  passing `flutter test`, no new `flutter analyze` findings, and licence headers. If you
  can, add the export measure before and after (`flutter test --tags compat
  --run-skipped`). The change is then reviewed and checked as above before it is merged.
- **Questions** go in an issue.
