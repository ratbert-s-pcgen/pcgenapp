// Copyright (C) 2026 William John de'Lara
//
// This library is free software; you can redistribute it and/or modify it under
// the terms of the GNU Lesser General Public License as published by the Free
// Software Foundation; either version 2.1 of the License, or (at your option)
// any later version.
//
// This library is distributed in the hope that it will be useful, but WITHOUT
// ANY WARRANTY; without even the implied warranty of MERCHANTABILITY or FITNESS
// FOR A PARTICULAR PURPOSE. See the GNU Lesser General Public License for more
// details.
//
// You should have received a copy of the GNU Lesser General Public License
// along with this library; if not, write to the Free Software Foundation, Inc.,
// 59 Temple Place, Suite 330, Boston, MA 02111-1307 USA

// FP-225: whether the tests run in a git clone of this repository. A zip
// download (GitHub's "Download ZIP") has no .git, so the checks that read
// git (tracked files, ignore rules, history) skip with [noGitClone] as the
// reason instead of failing. Only a missing .git counts as a zip download:
// when a .git is there but git is missing or cannot read it (for example
// "dubious ownership"), those checks skip too, but test/git_clone_test.dart
// fails once with git's own message, so a broken clone is never quietly
// green. Use markTestSkipped, not `skip:`, so that `--run-skipped` does not
// turn the skip into a failure.

import 'dart:io';

/// The reason a check that reads git skips in a zip download.
const String notAGitClone = 'not a git clone of this repository (a zip download has no .git): '
    'this check reads git, so it is skipped';

/// The reason a check that reads git skips when a .git is there but git
/// cannot read it; test/git_clone_test.dart fails with the cause.
const String gitCannotRead = 'git cannot read this clone (test/git_clone_test.dart fails with the cause): '
    'this check reads git, so it is skipped';

/// The reason a check that runs git itself skips when git is missing.
const String noGitInstalled = 'git is not installed: this check runs git, so it is skipped';

bool? _hasGit;

/// Whether the git program runs.
bool get gitInstalled => _hasGit ??= (() {
      try {
        return Process.runSync('git', ['--version']).exitCode == 0;
      } on ProcessException {
        return false;
      }
    })();

/// Runs git with [args] in [dir]. Throws [ProcessException] when git does
/// not run at all.
typedef GitRunner = ProcessResult Function(List<String> args, String dir);

ProcessResult _runGit(List<String> args, String dir) => Process.runSync('git', args, workingDirectory: dir);

/// The `.git` (a folder, or a file in a worktree) in [dir] or a folder
/// above it, or null.
String? findDotGit(String dir) {
  var d = Directory(dir).absolute;
  while (true) {
    final g = '${d.path}${Platform.pathSeparator}.git';
    if (FileSystemEntity.typeSync(g) != FileSystemEntityType.notFound) return g;
    final up = d.parent;
    if (up.path == d.path) return null;
    d = up;
  }
}

/// What [dir] (flutter-code/) is, for the checks that read git:
/// - no `.git` in it or above it: a zip download; `skip` is [notAGitClone];
/// - a `.git`, but git does not run or cannot read it: `fail` is the cause
///   with git's own message, and `skip` is [gitCannotRead];
/// - git reads it but does not track pubspec.yaml here (a zip unpacked
///   inside some other repository): `skip` is [notAGitClone];
/// - a clone of this repository: both null.
({String? skip, String? fail}) checkGitClone(String dir, {GitRunner run = _runGit}) {
  final dotGit = findDotGit(dir);
  if (dotGit == null) return (skip: notAGitClone, fail: null);
  final ProcessResult top;
  try {
    top = run(['rev-parse', '--show-toplevel'], dir);
  } on ProcessException catch (e) {
    return (
      skip: gitCannotRead,
      fail: 'There is a .git at "$dotGit", but git does not run (${e.message}). '
          'Install git or put it on PATH: the checks that read git need it.',
    );
  }
  if (top.exitCode != 0) {
    return (
      skip: gitCannotRead,
      fail: 'There is a .git at "$dotGit", but git cannot read it:\n${'${top.stderr}'.trim()}',
    );
  }
  final tracked = run(['ls-files', '--error-unmatch', 'pubspec.yaml'], dir);
  if (tracked.exitCode != 0) return (skip: notAGitClone, fail: null);
  return (skip: null, fail: null);
}

({String? skip, String? fail})? _here;

/// [checkGitClone] for the working folder, worked out once.
({String? skip, String? fail}) get _hereCheck => _here ??= checkGitClone(Directory.current.path);

/// Null in a git clone of this repository, else the reason a check that
/// reads git skips ([notAGitClone] or [gitCannotRead]).
String? get noGitClone => _hereCheck.skip;

/// Null unless a `.git` is there but git cannot read it; then the cause,
/// for test/git_clone_test.dart to fail with.
String? get gitCloneProblem => _hereCheck.fail;
