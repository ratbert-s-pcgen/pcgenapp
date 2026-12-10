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

// FP-6: shared support for the compatibility check (test/compat).
//
// Safety: the app saves characters to the user's real folder
// (%USERPROFILE%\...\Documents\PCGen\characters). Everything here runs inside
// [guardedZone], which refuses to create any File, Directory or Link object
// whose path is under a "Documents\PCGen" folder or under the user profile.
// Inside the profile it allows only the system temp folder, this repository's
// clone and the PCGEN_ROOT checkout (FP-224: a clone under any user's home
// folder works), but never that checkout's characters or settings folder.
// Paths are compared after `.`, `..` and repeated slashes are resolved.
// The check writes only to a temp folder it makes itself, and
// never calls CharacterFileIO.save or the migrate action.

import 'dart:async';
import 'dart:io';

import 'package:flutter_pcgen/src/facade/core/chooser_facade.dart';
import 'package:flutter_pcgen/src/facade/core/equipment_builder_facade.dart';
import 'package:flutter_pcgen/src/facade/core/spell_builder_facade.dart';
import 'package:flutter_pcgen/src/facade/core/ui_delegate.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as pth;
import '../support/data_root.dart';

/// Where upstream Java PCGen is checked out (read only): PCGEN_ROOT
/// (FP-219; PCGEN_ROOT is a deprecated fallback), see [javaCheckoutDir].
String pcgenJavaDir() => javaCheckoutDir();

/// The reason every compat test file skips without a PCGen checkout.
const String needsPcgenRoot = 'needs PCGEN_ROOT (a PCGen checkout), see README';

/// FP-225: the reason the compat files skip when PCGEN_ROOT is set but is
/// not a checkout; the one failure is in pcgen_root_compat_test.dart.
const String wrongPcgenRoot = 'PCGEN_ROOT is set but is not a PCGen checkout: '
    'see the failing test in test/compat/pcgen_root_compat_test.dart';

/// FP-224 (FP-219 check N1): call first in main() of every compat test file,
/// and return when it is true. Without a PCGen checkout (no PCGEN_ROOT and no
/// pcgen-java beside the clone: no `code` folder, or no PCGen data), it
/// registers one test that is skipped with [needsPcgenRoot], so the check
/// skips instead of failing. When PCGEN_ROOT is set but wrong (FP-225), the
/// files skip with [wrongPcgenRoot] and pcgen_root_compat_test.dart fails
/// once, saying why. markTestSkipped, not `skip:`, because `--run-skipped`
/// (how the check is run) lifts `skip:`.
bool skipWithoutPcgenRoot() {
  if (noJavaCheckout == null && hasTestData) return false;
  final why = badPcgenRoot() == null ? needsPcgenRoot : wrongPcgenRoot;
  test('the compatibility check (PCGEN_ROOT)', () => markTestSkipped(why));
  return true;
}

/// Where the reports are written. Set FP_COMPAT_OUT to change it; the default
/// is build/compat inside the worktree (ignored by git).
String reportDir() {
  final env = Platform.environment['FP_COMPAT_OUT'];
  final dir = (env != null && env.isNotEmpty)
      ? env
      : '${Directory.current.path}${Platform.pathSeparator}build${Platform.pathSeparator}compat';
  Directory(dir).createSync(recursive: true);
  return dir;
}

String _git(String dir, List<String> args) {
  try {
    final r = Process.runSync('git', ['-C', dir, ...args]);
    return r.exitCode == 0 ? (r.stdout as String).trim() : '?';
  } catch (_) {
    return '?';
  }
}

Map<String, String>? _inputs;

/// What a run read, so runs can be compared: the PCGEN_ROOT commit, the port
/// commit, and git tree ids (a hash of their content) of PCGEN_ROOT's data/
/// and system/ and of the port's data-fixes/ (FP-225: since FP-219 the port
/// has no data/ or system/ of its own), each marked "+changes" if the
/// working tree differs from it. No dates, timings or absolute paths. Worked
/// out once, before the guard.
Map<String, String> compatInputs() {
  return _inputs ??= (() {
    final java = pcgenJavaDir(), port = Directory.current.path;
    String dirty(String dir, List<String> paths) =>
        _git(dir, ['status', '--porcelain', '--', ...paths]).isEmpty ? '' : ' +changes';
    return {
      'pcgenJavaCommit': _git(java, ['rev-parse', 'HEAD']) + dirty(java, ['code/testsuite']),
      'portCommit': _git(port, ['rev-parse', 'HEAD']) + dirty(port, ['lib', 'test', 'pubspec.yaml']),
      'pcgenDataTree': _git(java, ['rev-parse', 'HEAD:data']) + dirty(java, ['data']),
      'pcgenSystemTree': _git(java, ['rev-parse', 'HEAD:system']) + dirty(java, ['system']),
      'portDataFixesTree': _git(port, ['rev-parse', 'HEAD:./data-fixes']) + dirty(port, ['data-fixes']),
    };
  })();
}

/// [compatInputs] as one line for a report.
String inputsLine() =>
    compatInputs().entries.map((e) => '${e.key} `${e.value}`').join(', ');

// Worked out once, outside the guard (making a File or Directory inside the
// guard would call the guard again).
final String _cwdRaw = Directory.current.absolute.path;

/// FP-224 review F1: one spelling for a path, made before every test: a
/// file: URI as its path, absolute (a relative path joins the working
/// folder), `.`, `..` and repeated slashes resolved, `/` separators, lower
/// case. So `..` cannot step out of an allowed folder, and
/// `Documents/./PCGen` or `Documents//PCGen` is still seen. Strings only: a
/// link inside an allowed folder is not followed (review N1).
String _norm(String path) {
  var s = path;
  if (s.toLowerCase().startsWith('file:')) s = Uri.parse(s).toFilePath();
  s = Platform.isWindows ? s.replaceAll('/', '\\') : s.replaceAll('\\', '/');
  return pth.normalize(pth.join(_cwdRaw, s)).replaceAll('\\', '/').toLowerCase();
}

final String _cwd = _norm(_cwdRaw);
final String _temp = _norm(Directory.systemTemp.absolute.path);
final String? _profile = (() {
  final p = Platform.environment['USERPROFILE'] ?? Platform.environment['HOME'];
  return (p == null || p.isEmpty) ? null : _norm(p);
})();

/// FP-224 review M1: inside the PCGEN_ROOT checkout, the folders where a
/// Java PCGen install keeps the user's own files: characters, settings and
/// custom data (Java's default `@data/customsources`). Always refused, so a
/// PCGEN_ROOT that is someone's own install stays safe.
final List<String> _refused = [
  for (final sub in ['characters', 'settings', 'data/customsources']) _norm(pth.join(pcgenJavaDir(), sub)),
];

/// FP-224 R1 review: spellings the check never needs and that a string
/// test cannot place, so they are refused outright: a Windows
/// drive-relative path (`C:foo`, `C:..\x`, a bare `C:`), which Windows opens
/// against that drive's own current folder, not the working folder; the
/// Win32 namespaces (two slashes, `?` or `.`, a slash); the NT object
/// namespace (a slash, two `?`, a slash: FP-225); and an admin share (a
/// share name ending in `$`). Either slash, any case.
final RegExp _oddSpelling =
    RegExp(r'^(?:[a-z]:(?!/)|//[?.]/|/\?\?/|//[^/]+/[^/]*\$(?:/|$))', caseSensitive: false);

bool _isOddSpelling(String path) {
  var s = path;
  if (s.toLowerCase().startsWith('file:')) s = Uri.parse(s).toFilePath();
  return _oddSpelling.hasMatch(s.replaceAll('\\', '/'));
}

/// FP-224: the folders the check may touch even inside the profile: this
/// repository's clone (git's top folder; the working folder if git gives
/// none) and the PCGEN_ROOT checkout. A folder that is the profile itself or
/// holds it is dropped by [isForbiddenPathWith].
final List<String> _allowed = (() {
  String? top;
  try {
    final r = Process.runSync('git', ['rev-parse', '--show-toplevel'], workingDirectory: Directory.current.path);
    final out = r.exitCode == 0 ? (r.stdout as String).trim() : '';
    if (out.isNotEmpty) top = _norm(out);
  } catch (_) {
    // No git: the working folder below.
  }
  return [
    ?top,
    _cwd,
    _norm(pcgenJavaDir()),
  ];
})();

/// [path] is [folder] or inside it (both made by [_norm], which drops a
/// trailing slash except on a drive or file-system root).
bool _isUnder(String path, String folder) =>
    path == folder || path.startsWith(folder.endsWith('/') ? folder : '$folder/');

/// True if [path] must never be touched by the check.
bool isForbiddenPath(String path) =>
    isForbiddenPathWith(path, profile: _profile, temp: _temp, allowed: _allowed, refused: _refused);

/// The rule of [isForbiddenPath] with the profile, temp, allowed and refused
/// folders given, so a test can check the profile rule with a made-up profile
/// (FP-74 review N5: the test runs have USERPROFILE under temp, where the
/// rule is moot). Every path and folder is first put in one spelling
/// ([_norm]). A drive-relative, `\\?\`, `\\.\` or admin-share path, any
/// "Documents/PCGen" folder and the [refused] folders (PCGEN_ROOT's
/// characters, settings and custom data) are always refused. Under the
/// profile only temp and the [allowed] folders (FP-224: the clone,
/// PCGEN_ROOT) are allowed; an allowed folder that is the profile or holds it
/// counts for nothing, so it can never open the whole profile.
bool isForbiddenPathWith(String path,
    {required String? profile,
    required String temp,
    List<String> allowed = const [],
    List<String> refused = const []}) {
  if (_isOddSpelling(path)) return true;
  final abs = _norm(path);
  if (abs.contains('/documents/pcgen')) return true;
  for (final r in refused.map(_norm)) {
    if (_isUnder(abs, r)) return true;
  }
  final p = profile == null || profile.isEmpty ? null : _norm(profile);
  if (p == null || !_isUnder(abs, p)) return false;
  if (_isUnder(abs, _norm(temp))) return false;
  for (final a in allowed.map(_norm)) {
    // The profile itself or a folder above it (a root, or an empty name): no use.
    if (_isUnder(p, a)) continue;
    if (_isUnder(abs, a)) return false;
  }
  return true;
}

/// Call once before [guardedZone] so the cached paths are made outside it.
void initGuard() {
  // Touch the lazy finals.
  _cwd.length + _temp.length + (_profile?.length ?? 0) + _allowed.length + _refused.length;
  compatInputs();
}

class ForbiddenPathError extends Error {
  final String path;
  ForbiddenPathError(this.path);
  @override
  String toString() => 'FP-6 safety: refused to touch $path (real user folder)';
}

final class _Guard extends IOOverrides {
  final List<String> refused;
  _Guard(this.refused);

  void _check(String path) {
    if (isForbiddenPath(path)) {
      refused.add(path);
      throw ForbiddenPathError(path);
    }
  }

  @override
  File createFile(String path) {
    _check(path);
    return super.createFile(path);
  }

  @override
  Directory createDirectory(String path) {
    _check(path);
    return super.createDirectory(path);
  }

  @override
  Link createLink(String path) {
    _check(path);
    return super.createLink(path);
  }
}

/// Runs [body] with the path guard on and every print() captured into
/// [printed]. Paths the guard refused are added to [refused].
Future<T> guardedZone<T>(Future<T> Function() body,
    {required List<String> printed, required List<String> refused}) {
  initGuard();
  return IOOverrides.runWithIOOverrides(
    () => runZoned(body,
        zoneSpecification: ZoneSpecification(
            print: (self, parent, zone, line) => printed.add(line))),
    _Guard(refused),
  );
}

/// A UI delegate that answers every question with "no" and records messages.
class NullDelegate implements UIDelegate {
  final List<String> messages = [];
  @override
  bool showWarningConfirm(String title, String message) {
    messages.add('confirm: $message');
    return false;
  }

  @override
  void showWarningMessage(String title, String message) => messages.add('warning: $message');
  @override
  void showErrorMessage(String title, String message) => messages.add('error: $message');
  @override
  void showInfoMessage(String title, String message) => messages.add('info: $message');
  @override
  void showLevelUpInfo(dynamic character, int oldLevel) {}
  @override
  bool showGeneralChooser(ChooserFacade chooserFacade) => false;
  @override
  CustomEquipResult showCustomEquipDialog(dynamic character, EquipmentBuilderFacade equipBuilder) =>
      CustomEquipResult.cancelled;
  @override
  bool showCustomSpellDialog(SpellBuilderFacade spellBuilderFacade) => false;
}

/// The result of comparing two files line by line.
class LineDiff {
  int equal = 0;
  int changed = 0;
  int lost = 0;
  int added = 0;
  final Map<String, int> lostByTag = {};
  final Map<String, int> addedByTag = {};
  final Map<String, int> changedByTag = {};
  final List<String> samples = [];
}

/// The tag of a PCG line: the text before the first ':' (or the whole line).
String pcgTag(String line) {
  final i = line.indexOf(':');
  return i < 0 ? line : line.substring(0, i);
}

/// Compares [before] with [after] by longest common subsequence. Lines in
/// [before] that are not matched are "lost"; lines in [after] not matched are
/// "added". A lost and an added line with the same tag are paired as one
/// "changed" line.
LineDiff diffLines(List<String> before, List<String> after, {int maxSamples = 12}) {
  final n = before.length, m = after.length;
  // LCS table, rows of Uint16 would overflow for big files; use int lists.
  final dp = List.generate(n + 1, (_) => List<int>.filled(m + 1, 0));
  for (var i = n - 1; i >= 0; i--) {
    for (var j = m - 1; j >= 0; j--) {
      dp[i][j] = before[i] == after[j]
          ? dp[i + 1][j + 1] + 1
          : (dp[i + 1][j] >= dp[i][j + 1] ? dp[i + 1][j] : dp[i][j + 1]);
    }
  }
  final lostLines = <String>[], addedLines = <String>[];
  final d = LineDiff();
  var i = 0, j = 0;
  while (i < n && j < m) {
    if (before[i] == after[j]) {
      d.equal++;
      i++;
      j++;
    } else if (dp[i + 1][j] >= dp[i][j + 1]) {
      lostLines.add(before[i++]);
    } else {
      addedLines.add(after[j++]);
    }
  }
  while (i < n) {
    lostLines.add(before[i++]);
  }
  while (j < m) {
    addedLines.add(after[j++]);
  }
  final addedByTag = <String, List<String>>{};
  for (final a in addedLines) {
    (addedByTag[pcgTag(a)] ??= []).add(a);
  }
  for (final l in lostLines) {
    final t = pcgTag(l);
    final pool = addedByTag[t];
    if (pool != null && pool.isNotEmpty) {
      final a = pool.removeAt(0);
      d.changed++;
      d.changedByTag[t] = (d.changedByTag[t] ?? 0) + 1;
      if (d.samples.length < maxSamples) d.samples.add('~ $l\n  => $a');
    } else {
      d.lost++;
      d.lostByTag[t] = (d.lostByTag[t] ?? 0) + 1;
      if (d.samples.length < maxSamples) d.samples.add('- $l');
    }
  }
  for (final e in addedByTag.entries) {
    for (final a in e.value) {
      d.added++;
      d.addedByTag[e.key] = (d.addedByTag[e.key] ?? 0) + 1;
      if (d.samples.length < maxSamples) d.samples.add('+ $a');
    }
  }
  return d;
}

// ---- FP-201: the round trip against Java 798's own re-save -----------------

/// The team's test data (the sample sets and their Java re-saves). Set
/// FP_TESTDATA to change it; the default is `testdata` two folders above this
/// worktree (the team folder's testdata).
String teamTestdataDir() {
  final env = Platform.environment['FP_TESTDATA'];
  if (env != null && env.isNotEmpty) return env;
  return '${teamDir()}${Platform.pathSeparator}testdata';
}

/// Where Java 798's re-saves are: `<dir>/<set>/<path>`, the path of the
/// original in its set. Set FP_JAVA_RESAVE to change it; the default is
/// [teamTestdataDir]/java-resave.
String javaResaveDir() {
  final env = Platform.environment['FP_JAVA_RESAVE'];
  if (env != null && env.isNotEmpty) return env;
  return '${teamTestdataDir()}${Platform.pathSeparator}java-resave';
}

/// The private character set's folder under the team's testdata
/// (FP_PRIVATE_SET; the team's runs set it). The repository does not name
/// it; its set name here is `private`.
String privateSetFolder() {
  final v = Platform.environment['FP_PRIVATE_SET'];
  return v == null || v.isEmpty ? 'private' : v;
}

/// The round-trip sets, in order: their name (the java-resave folder) and
/// where the originals are.
Map<String, String> roundTripSetDirs() => {
      'pcgfiles': '${pcgenJavaDir()}/code/testsuite/PCGfiles',
      'examples': '${teamTestdataDir()}/examples',
      'companions': '${teamTestdataDir()}/companions',
      'private': '${teamTestdataDir()}/${privateSetFolder()}',
    };

/// The sets this run reads: FP_RT_SETS, a comma list of set names or `all`;
/// the default is `pcgfiles` only (upstream's test characters, as before).
List<String> roundTripSets([String? value]) {
  final v = (value ?? Platform.environment['FP_RT_SETS'] ?? '').trim();
  final known = roundTripSetDirs().keys.toList();
  if (v.isEmpty) return ['pcgfiles'];
  if (v.toLowerCase() == 'all') return known;
  final want = v.split(',').map((s) => s.trim().toLowerCase()).where((s) => s.isNotEmpty).toSet();
  final unknown = want.difference(known.toSet());
  if (unknown.isNotEmpty) throw ArgumentError('FP_RT_SETS: unknown set(s) ${unknown.join(', ')}; known: ${known.join(', ')}, all');
  return [for (final k in known) if (want.contains(k)) k];
}

/// The .pcg files of a set folder, as paths relative to it ('/'-separated),
/// sorted ignoring case.
List<String> pcgFilesIn(String setDir) {
  final root = Directory(setDir);
  if (!root.existsSync()) return const [];
  final base = root.absolute.path.replaceAll('\\', '/');
  final out = <String>[
    for (final f in root.listSync(recursive: true).whereType<File>())
      if (f.path.toLowerCase().endsWith('.pcg'))
        f.absolute.path.replaceAll('\\', '/').substring(base.length).replaceFirst(RegExp('^/+'), ''),
  ]..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
  return out;
}

/// FP-201: a folder holding `system/` and `data/` to load the game modes
/// and sources from instead of the worktree's (FP_RT_ROOT), or null. The
/// sample sets other than upstream's need the project owner's extra sources
/// (testdata/extra-sources: Bahamut35e, the private set's and WotC books);
/// the dd tool's merged root (`tools/dd-compare/work/<name>/root`, the
/// worktree's data and system with the extra sources copied in) is one.
String? roundTripDataRoot() {
  final env = Platform.environment['FP_RT_ROOT'];
  return env == null || env.isEmpty ? null : env;
}

/// Java's re-save of [rel] in [set], or null when there is none yet.
File? javaResaveFor(String set, String rel, [String? dir]) {
  final f = File('${dir ?? javaResaveDir()}/${set == 'private' ? privateSetFolder() : set}/$rel');
  return f.existsSync() ? f : null;
}

/// Whether a file of [set] is a private character (the set itself, and
/// companions/dd): reports give counts only for those, never names or lines.
bool isPrivateRoundTripFile(String set, String rel) =>
    set == 'private' || (set == 'companions' && rel.toLowerCase().startsWith('dd/'));

/// FP-201: the port's re-save [port] against Java's re-save [java] (both
/// normalised): the lines of Java's that the port's has (in order, by
/// longest common subsequence), and Java's line count. FP-201 R1: [port]
/// null (the port could not load or write the file) is 0 equal of all
/// Java's lines (review F1); [portOnly] is the port's lines not in Java's
/// (review N1), which the share does not show.
({int equal, int total, int portOnly}) againstJavaResave(List<String>? port, List<String> java) {
  if (port == null) return (equal: 0, total: java.length, portOnly: 0);
  final equal = diffLines(java, port, maxSamples: 0).equal;
  return (equal: equal, total: java.length, portOnly: port.length - equal);
}

/// FP-201 (blind check gap): one file's measure against its Java re-save.
/// Made from Java's re-save lines (null: there is none) before the port
/// loads the file, so Java's lines are counted from the start: a file the
/// port cannot load or write stays 0 equal of all of them (R1 F1), and is
/// not left out of its set's total. [portWrote] counts the port's written
/// lines against them.
class ResaveMeasure {
  /// Java's re-save, normalised; null when there is none.
  final List<String>? java;
  int lines = 0, equal = 0, portOnly = 0;

  ResaveMeasure(this.java) {
    final j = java;
    if (j != null) lines = againstJavaResave(null, j).total;
  }

  bool get hasJavaResave => java != null;

  /// The port's written file [port] (normalised).
  void portWrote(List<String> port) {
    final j = java;
    if (j == null) return;
    final r = againstJavaResave(port, j);
    lines = r.total;
    equal = r.equal;
    portOnly = r.portOnly;
  }
}

/// FP-201: a set's totals against Java's re-saves: the files with one, those
/// the port loaded, and the lines (Java's, equal, port-only) of every file
/// with one, loaded or not.
Map<String, int> resaveSetTotals(Iterable<({bool loaded, ResaveMeasure resave})> files) {
  final w = files.where((f) => f.resave.hasJavaResave).toList();
  int sum(int Function(ResaveMeasure) f) => w.fold(0, (a, x) => a + f(x.resave));
  return {
    'withJavaResave': w.length,
    'loaded': w.where((f) => f.loaded).length,
    'lines': sum((m) => m.lines),
    'equal': sum((m) => m.equal),
    'portOnly': sum((m) => m.portOnly),
  };
}
