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

// FP-219: the repository is laid out to merge into PCGen's own as additions
// only (flutter-code/ and two top-level documents), keeps PCGen's data out,
// and reads it through one setting, PCGEN_ROOT (FP_PCGEN_ROOT and
// FP_PCGEN_JAVA are deprecated fallbacks).
import 'dart:io';

import 'package:flutter_pcgen/src/system/configuration_settings.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

import '../tool/check_repo_layout.dart';
import 'support/data_root.dart';

void main() {
  group('the layout rule (tool/check_repo_layout.dart)', () {
    test('only flutter-code/ and the two PCGenApp documents may be at the top', () {
      expect(topLevelProblems(['flutter-code/lib/main.dart', 'README-PCGenApp.md', 'CONTRIBUTING-PCGenApp.md', 'STATUS-PCGenApp.md']), isEmpty);
      for (final bad in ['README.md', 'LICENSE', '.gitignore', '.gitattributes', '.github/workflows/x.yml',
          'docs/a.md', 'data/35e/x.pcc', 'system/gameModes/x', 'preview/x.png', 'pcgenapp/lib/x.dart']) {
        expect(topLevelProblems(['flutter-code/x', bad]), hasLength(1), reason: bad);
      }
    });

    test('a text blob with any CR byte is a problem, by its bytes (review F2)', () {
      List<int> b(String s) => s.codeUnits;
      expect(crProblems({'a.dart': b('a\nb\n'), 'a.png': [0x89, 0, 13, 10]}), isEmpty, reason: 'LF text; NUL means binary');
      expect(crProblems({'b.dart': b('a\r\nb\r\n')}), hasLength(1), reason: 'CRLF');
      expect(crProblems({'c.dart': b('a\nb\r\r\nc\n')}), hasLength(1), reason: r'one \r\r\n: git calls it binary, the bytes do not');
      expect(crProblems({'d.dart': b('a\rb')}), hasLength(1), reason: 'a lone CR');
    });

    test("a path PCGen's .gitignore hides is a problem, apart from the known flutter-code/.metadata", () {
      expect(pcgenIgnoreProblems(['x/.gitignore:73:.metadata\tflutter-code/.metadata']), isEmpty);
      expect(pcgenIgnoreProblems(['x/.gitignore:5:bin/\tflutter-code/tool/bin/a.dart']), hasLength(1));
    });

    test('this repository passes: top level, no CR in any text blob, no .github/', () async {
      final top = repoTop(Directory.current.path);
      expect(await checkRepository(top), isEmpty);
      if (isPcgenRepository(top)) {
        return markTestSkipped("merged into PCGen's repository: its top level and .github/ are PCGen's");
      }
      expect(Directory(p.join(top, '.github')).existsSync(), isFalse, reason: 'no .github/ (it would run in PCGen\'s CI)');
    });

    test("merged into PCGen's repository: the top level is PCGen's; CR is checked in our paths only", () async {
      final tmp = Directory.systemTemp.createTempSync('fp219merged_');
      addTearDown(() => tmp.deleteSync(recursive: true));
      Process.runSync('git', ['init', '-q', tmp.path]);
      Process.runSync('git', ['-C', tmp.path, 'config', 'core.autocrlf', 'false']);
      void put(String rel, String text) => File(p.join(tmp.path, rel))
        ..parent.createSync(recursive: true)
        ..writeAsStringSync(text);
      put('system/gameModes/x/miscinfo.lst', 'x\r\n'); // PCGen's own file, with CR
      put('code/Main.java', 'class Main {}\n');
      put('flutter-code/lib/a.dart', 'a\n');
      Process.runSync('git', ['-C', tmp.path, 'add', '-A']);
      expect(isPcgenRepository(tmp.path), isTrue);
      expect(await checkRepository(tmp.path), isEmpty);
      put('flutter-code/lib/b.dart', 'b\r\n'); // ours, with CR
      Process.runSync('git', ['-C', tmp.path, 'add', '-A']);
      expect(await checkRepository(tmp.path), ['line endings: flutter-code/lib/b.dart is committed with CR bytes']);
      Directory(p.join(tmp.path, 'system')).deleteSync(recursive: true);
      Process.runSync('git', ['-C', tmp.path, 'add', '-A']);
      expect(await checkRepository(tmp.path), contains(startsWith('top level: "code"')), reason: 'not PCGen\'s: the rule applies');
    });

    test("this repository passes PCGen's .gitignore (needs PCGEN_ROOT; review M2: skipped visibly)", () async {
      final pcgen = ConfigurationSettings.pcgenRootFrom(Platform.environment);
      final hits = await pcgenIgnoreCheck(repoTop(Directory.current.path), pcgen);
      if (hits == null) {
        return markTestSkipped("PCGen .gitignore check NOT RUN: set PCGEN_ROOT to a PCGen checkout (got ${pcgen ?? 'nothing'})");
      }
      expect(hits, isEmpty);
    });

    test("the .gitignore check says it cannot run, rather than passing, without a checkout", () async {
      final top = repoTop(Directory.current.path);
      expect(await pcgenIgnoreCheck(top, null), isNull);
      expect(await pcgenIgnoreCheck(top, p.join(Directory.systemTemp.path, 'no-such-pcgen-checkout')), isNull);
    });
  });

  group('PCGEN_ROOT', () {
    test('PCGEN_ROOT wins; FP_PCGEN_ROOT, then FP_PCGEN_JAVA, only when it is unset; blank is unset', () {
      expect(ConfigurationSettings.pcgenRootFrom({}), isNull);
      expect(ConfigurationSettings.pcgenRootFrom({'PCGEN_ROOT': ' a ', 'FP_PCGEN_ROOT': 'b', 'FP_PCGEN_JAVA': 'c'}), 'a');
      expect(ConfigurationSettings.pcgenRootFrom({'PCGEN_ROOT': ' ', 'FP_PCGEN_ROOT': 'b', 'FP_PCGEN_JAVA': 'c'}), 'b');
      expect(ConfigurationSettings.pcgenRootFrom({'FP_PCGEN_JAVA': 'c'}), 'c');
    });

    group('unset, the repository top above flutter-code/ when it is a PCGen checkout', () {
      late Directory top;
      setUp(() {
        top = Directory.systemTemp.createTempSync('fp219_top_');
        Directory(p.join(top.path, 'system', 'gameModes')).createSync(recursive: true);
        Directory(p.join(top.path, 'flutter-code')).createSync();
      });
      tearDown(() {
        ConfigurationSettings.environmentForTest = null;
        ConfigurationSettings.cwdForTest = null;
        top.deleteSync(recursive: true);
      });

      test('the app (development): pcgenRoot', () {
        ConfigurationSettings.environmentForTest = const {};
        ConfigurationSettings.cwdForTest = p.join(top.path, 'flutter-code');
        expect(p.normalize(ConfigurationSettings.pcgenRoot!), p.normalize(top.path));
        Directory(p.join(top.path, 'system')).deleteSync(recursive: true);
        expect(ConfigurationSettings.pcgenRoot, isNull, reason: 'a top without system/gameModes is not used');
      });

      test('the tests: testDataRoot', () {
        final cwd = p.join(top.path, 'flutter-code');
        expect(p.normalize(testDataRoot(environment: const {}, workingFolder: cwd)), p.normalize(top.path));
        Directory(p.join(top.path, 'system')).deleteSync(recursive: true);
        expect(testDataRoot(environment: const {}, workingFolder: cwd), cwd);
      });
    });
  });
}
