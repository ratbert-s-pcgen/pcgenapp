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

// FP-218: no tracked file holds a local path other than the documented
// placeholders, and the copyright line is the pen name in full. Every
// tracked file of the repository is read (its paths too). The words that
// identify the project owner, the machine and the team are not in the
// repository in any form: they are read from a team-side list named by the
// environment variable PCGENAPP_IDENTITY_PATTERNS (one `what<TAB>pattern`
// per line, '#' comments, matched case-blind). Without it, that check is
// skipped and says so. The only places that may hold a match are in
// [allowedWhileTheyExist], each only while the repository still has it; the
// list may shrink, never grow. The path patterns are built from pieces so
// this file does not match them.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'support/git_clone.dart';

/// The documented placeholders (agreed with FP-219's docs), the only local
/// paths a tracked file may hold: a drive path under `C:\src\` (or
/// `C:/src/`), `C:\Windows\` (the system's own fonts), or a made-up
/// user folder (`Users\` then one of [placeholderUsers]); and `/home/user/`. Any other
/// drive path (any letter) or home folder fails.
const placeholderUsers = ['x', 'someone', 'madeup', 'madeupother'];
final _placeholders = placeholderUsers.join('|');

/// The path patterns (and the short pen-name form), each with what it
/// stands for.
final forbidden = <String, RegExp>{
  'the short pen-name form (the full one is "William John de\'Lara")': RegExp("William de" "'Lara"),
  // Review R1 F1: local paths, built from pieces. The letter before the
  // colon must not follow a letter, digit, '/' or a non-ASCII letter (a word
  // like "e.g.:" or a URL is not a drive).
  'a drive path that is not a documented placeholder': RegExp(
      r'(?<![A-Za-z0-9/\u0080-\uFFFF])(?!c' r':([\\/]+(src|windows)([\\/]|$)|[\\/]+' 'us' r'ers[\\/]+(' '$_placeholders' r')([\\/"' "'" r'`\s]|$)))[A-Za-z]:[\\/]',
      caseSensitive: false),
  // Review R1-M1: the other spellings of a local path. A file URL to a
  // drive, a Git Bash drive (slash, letter, slash), a Mac user folder, the shared folder
  // of the Linux machine, and a network share; each with the same
  // placeholders as the drive form (and \\server\share for a share).
  'a file URL to a drive that is not a placeholder': RegExp(
      'fi' r'le:/+(?!c' r':/(src|windows)(/|$)|c' r':/' 'us' r'ers/(' '$_placeholders' r')(/|$))[A-Za-z]:',
      caseSensitive: false),
  'a Git Bash drive path that is not a placeholder': RegExp(
      r'(?<![A-Za-z0-9._~%$:/@-])/(?!c/(src|windows)(/|$)|c/' 'us' r'ers/(' '$_placeholders' r')(/|$))[A-Za-z]/',
      caseSensitive: false),
  'a Mac user folder that is not a made-up name': RegExp(
      r'(?<![A-Za-z0-9:\\/._-])/' 'Us' r'ers/(?!(' '$_placeholders' r')([/"' "'" r'`\s]|$))[A-Za-z0-9_.<-]'),
  'the shared projects folder of the Linux machine': RegExp('/media/' 'sf_', caseSensitive: false),
  'a network share other than \\\\server\\share': RegExp(
      r'(?<![A-Za-z0-9:\\])\\\\(?!server\\share)[A-Za-z0-9_.$-]+\\[A-Za-z0-9_.$-]',
      caseSensitive: false),
  'a home folder other than /home/user': RegExp('/ho' r'me/(?!user([/"' "'" r'`\s]|$))[A-Za-z0-9_.<-]'),
};

/// Paths (from the repository root, '/'-separated, ending '/' for a folder)
/// that may still hold a match, each only while the repository has it. FP-219
/// took PCGen's data/ and system/ out and moved the old Android folder, so
/// nothing is allowed now. The list may only hold entries of [knownAllowances].
final allowedWhileTheyExist = <String>{};

/// The only allowances there ever were (before FP-219): PCGen's data/ and
/// system/ (a surname in PCGen's names lists).
const knownAllowances = {'data/', 'system/'};

/// The team-side identity rules (see the top of this file), or null when
/// PCGENAPP_IDENTITY_PATTERNS is not set or its file is missing.
Map<String, RegExp>? identityRules() {
  final path = Platform.environment['PCGENAPP_IDENTITY_PATTERNS'];
  if (path == null || path.isEmpty || !File(path).existsSync()) return null;
  return {
    for (final line in File(path).readAsLinesSync())
      if (line.trim().isNotEmpty && !line.startsWith('#'))
        line.split('\t').first.trim(): RegExp(line.split('\t').skip(1).join('\t').trim(), caseSensitive: false),
  };
}

const identitySkip = 'PCGENAPP_IDENTITY_PATTERNS is not set (or its file is missing): '
    'the identity words are not checked. The path rules still are. '
    'Set it to the team-side identity list to check them.';

String _git(List<String> args, String cwd) {
  final r = Process.runSync('git', args, workingDirectory: cwd, stdoutEncoding: utf8);
  if (r.exitCode != 0) throw StateError('git ${args.join(' ')}: ${r.stderr}');
  return r.stdout as String;
}

void main() {
  // FP-225: outside a git clone (a zip download) the checks of the tracked
  // files skip; the pattern checks still run.
  final noGit = noGitClone;
  final root = noGit != null ? '' : _git(['rev-parse', '--show-toplevel'], Directory.current.path).trim();
  final prefix = noGit != null ? '' : _git(['rev-parse', '--show-prefix'], Directory.current.path).trim();
  final files = noGit != null
      ? <String>[]
      : _git(['ls-files', '-z'], root).split('\x00').where((f) => f.isNotEmpty).toList();

  test('the allowances are known ones that still exist (the list only shrinks)', () {
    if (noGit != null) return markTestSkipped(noGit);
    for (final a in allowedWhileTheyExist) {
      expect(knownAllowances, contains(a), reason: 'no new exclusion');
      expect(files.any((f) => f.startsWith('$prefix$a')), isTrue, reason: '$a is gone: take it off the list');
    }
  });

  test('the patterns catch what they stand for, and not the placeholders', () {
    bool hit(String s) => forbidden.values.any((rx) => rx.hasMatch(s));
    for (final bad in [
      'P' ':/x/y',
      'N' r':\Documents',
      'D' r':\Games\data',
      'P' r':\src\pcgen',
      'D' ':/Windows/x',
      'E' r':\Us' r'ers\x',
      'D' ':/work/a.pcg',
      'C' r':\pcgen\x',
      'C' ':/Us' 'ers/realperson/a',
      'C' r':\Us' r'ers\realperson',
      '/ho' 'me/realperson/x',
      '/ho' 'me/x/pcgen',
      'fi' 'le:///P' ':/x/y',
      'fi' 'le:///D' ':/a.pcg',
      'cd /' 'p/projects',
      '/' 'c/Us' 'ers/realperson/x',
      '/' 'd/work',
      '/' 'Users/realperson/Library',
      '/media/' 'sf_projects/x',
      r'\\' r'host\share\x',
    ]) {
      expect(hit(bad), isTrue, reason: bad);
    }
    for (final ok in [
      'C' r':\src\pcgen',
      'C' ':/src/a.pcg',
      'C' ':/Windows/Fonts',
      'C' ':/Us' 'ers/someone/Documents',
      'C' r':\Us' r'ers\MadeUp\Desktop',
      'c' ':/us' 'ers/x/appdata',
      '/ho' 'me/user/pcgen',
      'https://example.com/P' ':/x',
      'fi' 'le:///C' ':/src/a.pcg',
      'fi' 'le:///c' ':/Us' 'ers/someone/a',
      'cd /' 'c/src/pcgen',
      '/' 'c/Us' 'ers/x/pcgen',
      '/' 'c/Windows/Fonts',
      '/' 'Users/someone/Library',
      '@/c/d.lst',
      'data/c/d.lst',
      '/media/cdrom',
      r'\\' r'server\share\pcgen',
      "'\\\\n'",
      'e.g.' ':\n',
      'Refer\u00eancia e.g.' ':\n',
    ]) {
      expect(hit(ok), isFalse, reason: ok);
    }
  });

  List<String> scan(Map<String, RegExp> rules, {required bool skipBinary}) {
    bool isAllowed(String f) => allowedWhileTheyExist.any((a) => f.startsWith('$prefix$a'));
    final hits = <String>[];
    var read = 0;
    for (final f in files) {
      if (isAllowed(f)) continue;
      for (final MapEntry(key: what, value: rx) in rules.entries) {
        if (rx.hasMatch(f)) hits.add('$f (path): $what');
      }
      final file = File('$root/$f');
      if (!file.existsSync()) continue;
      read++;
      final bytes = file.readAsBytesSync();
      // In a binary file (an image) random bytes can look like a path: the
      // path rules skip binary files; the identity words do not.
      if (skipBinary && bytes.contains(0)) continue;
      final text = latin1.decode(bytes);
      for (final MapEntry(key: what, value: rx) in rules.entries) {
        final m = rx.firstMatch(text);
        if (m != null) {
          final line = '\n'.allMatches(text.substring(0, m.start)).length + 1;
          hits.add('$f:$line: $what');
        }
      }
    }
    expect(read, greaterThan(100), reason: 'the tracked files were read');
    return hits;
  }

  test('every tracked file and path is free of local paths', () {
    if (noGit != null) return markTestSkipped(noGit);
    expect(scan(forbidden, skipBinary: true), isEmpty);
  });

  final identity = identityRules();
  test('the team-side identity list has rules, each a pattern', () {
    if (identity == null) return markTestSkipped(identitySkip);
    expect(identity, isNotEmpty);
    expect(identity.keys.every((k) => k.isNotEmpty), isTrue);
    // FP-225: a line with no tab has an empty pattern, which matches every
    // file; each rule must be a real pattern.
    for (final MapEntry(key: label, value: rx) in identity.entries) {
      expect(rx.pattern.trim(), isNotEmpty, reason: 'rule "$label" has no pattern: label<TAB>regex');
      expect(rx.hasMatch(''), isFalse, reason: 'rule "$label" matches an empty text');
    }
  }, skip: identity == null ? identitySkip : false);

  test('every tracked file and path is free of the identity words (team-side list)', () {
    if (identity == null) return markTestSkipped(identitySkip);
    if (noGit != null) return markTestSkipped(noGit);
    expect(scan(identity, skipBinary: false), isEmpty);
  }, skip: identity == null ? identitySkip : false);

  test('every own copyright line is the pen name in full (any year)', () {
    if (noGit != null) return markTestSkipped(noGit);
    // A copyright line: Copyright then (C) or a year (prose about the lines is not one).
    final rx = RegExp('Copy' r'right\s*(\(C\)|\d)[^\n]*de.Lara'); // in pieces: not a match itself
    final good = RegExp('Copy' r"right \(C\) (\d{4}) William John de'Lara");
    final bad = <String>[];
    var n = 0;
    for (final f in files) {
      final file = File('$root/$f');
      if (!file.existsSync()) continue;
      for (final m in rx.allMatches(latin1.decode(file.readAsBytesSync()))) {
        n++;
        final g = good.firstMatch(m.group(0)!);
        final year = g == null ? 0 : int.parse(g.group(1)!);
        if (g == null || year < 2026 || year > DateTime.now().year + 1) bad.add('$f: ${m.group(0)}');
      }
    }
    expect(n, greaterThan(2000), reason: 'the licence headers were found');
    expect(bad, isEmpty);
  });
}
