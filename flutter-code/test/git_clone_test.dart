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

// FP-225: a .git that git cannot read (git missing, "dubious ownership")
// fails here, once, with git's message, instead of every check that reads
// git skipping as if this were a zip download. In a zip download (no .git)
// it skips; in a clone it passes.

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'support/git_clone.dart';

void main() {
  test('git can read this clone (or this is a zip download)', () {
    final problem = gitCloneProblem;
    if (problem != null) fail(problem);
    final skip = noGitClone;
    if (skip != null) markTestSkipped(skip);
  });

  group('checkGitClone', () {
    late Directory dir;
    setUp(() => dir = Directory.systemTemp.createTempSync('fp225_git_'));
    tearDown(() => dir.deleteSync(recursive: true));

    ProcessResult result(int code, {String err = ''}) => ProcessResult(0, code, '', err);

    test('no .git in the folder or above: a zip download, skipped, git never asked', () {
      var asked = 0;
      final c = checkGitClone(dir.path, run: (a, d) {
        asked++;
        return result(0);
      });
      // The system temp folder is not inside a git clone on any machine
      // this suite runs on; if it were, the case would not be a zip.
      if (findDotGit(dir.path) != null) return markTestSkipped('the temp folder is inside a git clone');
      expect(c, (skip: notAGitClone, fail: null));
      expect(asked, 0);
    });

    test('a .git, but git cannot read it: one failure with git\'s message', () {
      Directory('${dir.path}/.git').createSync();
      final c = checkGitClone(dir.path,
          run: (a, d) => result(128, err: "fatal: detected dubious ownership in repository at '/x'\n"));
      expect(c.skip, gitCannotRead);
      expect(c.fail, allOf(contains('.git'), contains('dubious ownership')));
    });

    test('a .git, but git is not on PATH: one failure saying so', () {
      File('${dir.path}/.git').writeAsStringSync('gitdir: elsewhere\n'); // a worktree's .git is a file
      final c = checkGitClone((Directory('${dir.path}/sub')..createSync()).path,
          run: (a, d) => throw const ProcessException('git', [], 'The system cannot find the file specified'));
      expect(c.skip, gitCannotRead);
      expect(c.fail, allOf(contains('git does not run'), contains('cannot find')));
    });

    test('a clone that tracks pubspec.yaml: nothing to skip or fail', () {
      Directory('${dir.path}/.git').createSync();
      final c = checkGitClone(dir.path, run: (a, d) => result(0));
      expect(c, (skip: null, fail: null));
    });

    test('a zip unpacked inside another repository: skipped as a zip', () {
      Directory('${dir.path}/.git').createSync();
      final c = checkGitClone(dir.path,
          run: (a, d) => a.first == 'ls-files' ? result(1, err: "error: pathspec 'pubspec.yaml' did not match") : result(0));
      expect(c, (skip: notAGitClone, fail: null));
    });

    test('this working folder, with real git', () {
      final c = checkGitClone(Directory.current.path);
      if (findDotGit(Directory.current.path) == null) {
        expect(c.skip, notAGitClone);
      } else if (c.fail == null) {
        expect(c.skip, isNull, reason: 'a clone of this repository');
      }
    });
  });
}
