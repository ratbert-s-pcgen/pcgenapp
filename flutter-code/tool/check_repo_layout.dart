// FP-219: the repository's layout rule, so that it could be merged into
// PCGen's own repository as additions only.
//
//   dart run tool/check_repo_layout.dart [--pcgen <PCGen checkout>]
//
// Checks the tracked files (the index) of the repository this folder is in:
//   1. the top level holds only flutter-code/, README-PCGenApp.md,
//      CONTRIBUTING-PCGenApp.md and STATUS-PCGenApp.md (no README.md, LICENSE, .gitignore,
//      .gitattributes, .github/, docs/, data/, system/ ...);
//   2. no file without a NUL byte (a text file) has a CR byte in its blob:
//      the bytes are read, because git calls a file with a stray \r\r\n
//      binary and `ls-files --eol` then shows no CRLF (FP-219 review F2);
//   3. with a PCGen checkout (--pcgen, else PCGEN_ROOT): no tracked path is
//      one PCGen's .gitignore would hide after a merge, apart from
//      [knownIgnoredByPcgen]. Without one, it says the check did not run.
// Prints each problem and exits 1 when there is one.

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

/// The only names allowed at the repository's top level.
const allowedTopLevel = {'flutter-code', 'README-PCGenApp.md', 'CONTRIBUTING-PCGenApp.md', 'STATUS-PCGenApp.md'};

/// Tracked paths PCGen's .gitignore matches that are known and kept: once
/// committed, git keeps tracking them; new files must not add to this.
const knownIgnoredByPcgen = {'flutter-code/.metadata'};

/// Problems with the top level of [paths] (repository-relative, '/'
/// separators).
List<String> topLevelProblems(Iterable<String> paths) {
  final tops = {for (final x in paths) x.split('/').first};
  return [
    for (final t in tops.toList()..sort())
      if (!allowedTopLevel.contains(t)) 'top level: "$t" is not allowed (only ${allowedTopLevel.join(', ')})',
  ];
}

/// Whether [bytes] (a blob) is text with a CR in it: no NUL byte, and a
/// byte 13 somewhere.
bool textWithCr(List<int> bytes) => !bytes.contains(0) && bytes.contains(13);

/// Problems for the blobs [blobs] (path -> bytes) that are text with CR.
List<String> crProblems(Map<String, List<int>> blobs) => [
      for (final e in blobs.entries)
        if (textWithCr(e.value)) 'line endings: ${e.key} is committed with CR bytes',
    ];

/// Problems in `git check-ignore -v` output [lines] made with PCGen's
/// .gitignore: each path it hides that is not in [knownIgnoredByPcgen].
List<String> pcgenIgnoreProblems(Iterable<String> lines) => [
      for (final l in lines)
        if (l.contains('\t') && !knownIgnoredByPcgen.contains(l.split('\t').last))
          'PCGen .gitignore would hide ${l.split('\t').last} (${l.split('\t').first})',
    ];

/// The repository's top folder, from [from].
String repoTop(String from) =>
    (Process.runSync('git', ['-C', from, 'rev-parse', '--show-toplevel']).stdout as String).trim();

List<String> _lines(String s) => s.split('\n').map((l) => l.trimRight()).where((l) => l.isNotEmpty).toList();

/// The tracked paths of the repository at [top] ('/' separators).
List<String> trackedPaths(String top) =>
    _lines(Process.runSync('git', ['-C', top, 'ls-files', '--full-name'], stdoutEncoding: utf8).stdout as String);

/// The index blobs of the repository at [top]: path -> bytes.
Future<Map<String, List<int>>> indexBlobs(String top) async {
  final staged = (Process.runSync('git', ['-C', top, 'ls-files', '-s', '-z'], stdoutEncoding: utf8).stdout as String)
      .split('\x00')
      .where((e) => e.isNotEmpty)
      .map((e) => (e.substring(e.indexOf('\t') + 1), e.split(' ')[1]))
      .toList();
  final proc = await Process.start('git', ['-C', top, 'cat-file', '--batch']);
  final chunks = BytesBuilder(copy: false);
  final done = proc.stdout.listen(chunks.add).asFuture<void>();
  for (final (_, hash) in staged) {
    proc.stdin.writeln(hash);
  }
  await proc.stdin.close();
  await done;
  await proc.exitCode;
  // Each answer: "<hash> blob <size>\n<bytes>\n".
  final all = chunks.takeBytes();
  final blobs = <String, List<int>>{};
  var at = 0;
  for (final (path, _) in staged) {
    final nl = all.indexOf(10, at);
    final size = int.parse(ascii.decode(all.sublist(at, nl)).split(' ')[2]);
    blobs[path] = Uint8List.sublistView(all, nl + 1, nl + 1 + size);
    at = nl + 1 + size + 1;
  }
  return blobs;
}

/// Checks 1 and 2 on the repository at [top].
/// Whether the repository at [top] is PCGen's own (this repository merged
/// into it): it has PCGen's system/gameModes at its top.
bool isPcgenRepository(String top) => Directory('$top/system/gameModes').existsSync();

/// Checks 1 and 2 on the repository at [top]. Merged into PCGen's
/// repository ([isPcgenRepository]) the top level is PCGen's, so check 1
/// does not apply, and check 2 covers only this project's paths.
Future<List<String>> checkRepository(String top) async {
  final merged = isPcgenRepository(top);
  bool ours(String path) => allowedTopLevel.contains(path.split('/').first);
  final blobs = await indexBlobs(top);
  return [
    if (!merged) ...topLevelProblems(trackedPaths(top)),
    ...crProblems(merged ? {for (final e in blobs.entries) if (ours(e.key)) e.key: e.value} : blobs),
  ];
}

/// Check 3: the tracked paths PCGen's .gitignore in [pcgen] would hide, or
/// null when it cannot run (no checkout, or no .gitignore in it).
Future<List<String>?> pcgenIgnoreCheck(String top, String? pcgen) async {
  final ignore = pcgen == null ? null : File('$pcgen/.gitignore');
  if (ignore == null || !ignore.existsSync()) return null;
  // Only PCGen's rules (core.excludesFile; its patterns are relative to the
  // top, as after a merge), on every tracked path.
  final proc = await Process.start('git', [
    '-C', top, '-c', 'core.excludesFile=${ignore.absolute.path}', 'check-ignore', '--no-index', '-v', '--stdin',
  ]);
  final out = proc.stdout.transform(systemEncoding.decoder).join();
  proc.stdin.write(trackedPaths(top).join('\n'));
  await proc.stdin.close();
  await proc.exitCode;
  // -v names the rule's file: keep the hits of PCGen's rules, not those of
  // our own flutter-code/.gitignore.
  return pcgenIgnoreProblems(_lines(await out).where((l) => !l.startsWith('flutter-code/')));
}

/// The PCGen checkout [args] or the environment names (PCGEN_ROOT, then the
/// deprecated FP_PCGEN_ROOT and FP_PCGEN_JAVA).
String? pcgenFrom(List<String> args, Map<String, String> env) {
  final i = args.indexOf('--pcgen');
  if (i >= 0 && i + 1 < args.length) return args[i + 1];
  for (final n in ['PCGEN_ROOT', 'FP_PCGEN_ROOT', 'FP_PCGEN_JAVA']) {
    final v = env[n]?.trim();
    if (v != null && v.isNotEmpty) return v;
  }
  return null;
}

Future<void> main(List<String> args) async {
  final top = repoTop(Directory.current.path);
  if (isPcgenRepository(top)) {
    stdout.writeln("merged into PCGen's repository: the top-level check does not apply; CR checked in this project's paths only");
  }
  final problems = await checkRepository(top);
  final pcgen = pcgenFrom(args, Platform.environment);
  final ignored = await pcgenIgnoreCheck(top, pcgen);
  if (ignored == null) {
    stdout.writeln('PCGen .gitignore check: NOT RUN (no PCGen checkout with a .gitignore: '
        '${pcgen ?? 'set PCGEN_ROOT or --pcgen'})');
  } else {
    problems.addAll(ignored);
  }
  for (final x in problems) {
    stdout.writeln(x);
  }
  stdout.writeln(problems.isEmpty ? 'repository layout: OK' : 'repository layout: ${problems.length} problem(s)');
  exitCode = problems.isEmpty ? 0 : 1;
}
