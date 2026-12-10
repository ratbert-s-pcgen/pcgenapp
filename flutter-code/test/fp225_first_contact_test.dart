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

// FP-225: first-contact checks for the public repository: what a new
// contributor sees after cloning (or downloading a zip), running
// `flutter pub get` and reading docs/BUILD.md.

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'compat/compat_support.dart' show compatInputs;
import 'support/data_root.dart';
import 'support/git_clone.dart';

/// The files `flutter pub get` writes itself (besides analysis_options.yaml).
const pubGetWrites = [
  'linux/flutter/generated_plugin_registrant.cc',
  'linux/flutter/generated_plugin_registrant.h',
  'linux/flutter/generated_plugins.cmake',
  'windows/flutter/generated_plugin_registrant.cc',
  'windows/flutter/generated_plugin_registrant.h',
  'windows/flutter/generated_plugins.cmake',
  'macos/Flutter/GeneratedPluginRegistrant.swift',
];

String _git(List<String> args) => (Process.runSync('git', args).stdout as String).trim();

void main() {
  test('no tracked file matches a .gitignore rule', () {
    final noGit = noGitClone;
    if (noGit != null) return markTestSkipped(noGit);
    final r = Process.runSync('git', ['ls-files', '-ci', '--exclude-standard', '--', '.']);
    expect(r.exitCode, 0, reason: '${r.stderr}');
    expect((r.stdout as String).split('\n').where((l) => l.trim().isNotEmpty), isEmpty,
        reason: 'a rule that matches tracked files hides real changes to them');
  });

  test('the files pub get writes are kept as it writes them, so a clone stays clean', () {
    final options = File('analysis_options.yaml').readAsStringSync();
    for (final d in ['build', 'android', 'ios', 'web', 'windows', 'macos', 'linux']) {
      expect(options, contains('    - $d/**'), reason: "the tool adds the excludes once; kept, it no longer rewrites the file");
    }
    final noGit = noGitClone;
    if (noGit != null) return markTestSkipped(noGit);
    for (final f in pubGetWrites) {
      expect(_git(['check-attr', 'eol', '--', f]), '$f: eol: lf', reason: 'pub get writes LF');
    }
  });

  test('docs/BUILD.md: the test counts and the files to put back are current', () {
    final build = File('docs/BUILD.md').readAsStringSync();
    expect(build, isNot(contains('+1600 ~300')), reason: 'the old sample count');
    expect(build, contains('git checkout -- analysis_options.yaml windows/flutter linux/flutter macos/Flutter'));
    for (final f in pubGetWrites) {
      expect(build, contains(f.split('/').last), reason: f);
    }
  });

  test('the compat report inputs name real trees, not "?"', () {
    final why = noGitClone ?? noJavaCheckout ?? noTestData;
    if (why != null) return markTestSkipped(why);
    final inputs = compatInputs();
    expect(inputs.keys, ['pcgenJavaCommit', 'portCommit', 'pcgenDataTree', 'pcgenSystemTree', 'portDataFixesTree']);
    for (final MapEntry(:key, :value) in inputs.entries) {
      expect(value, matches(RegExp(r'^[0-9a-f]{40}( \+changes)?$')), reason: key);
    }
  });
}
