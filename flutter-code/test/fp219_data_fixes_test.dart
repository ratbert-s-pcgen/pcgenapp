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

// FP-219 M1: the project's own changes to PCGen's data, which lived in the
// repository's data/ until FP-219, are kept in data-fixes/ and read over the
// PCGen checkout in development (lib/src/system/data_fixes.dart).
import 'dart:io';

import 'package:flutter_pcgen/src/persistence/lst/lst_file_loader.dart';
import 'package:flutter_pcgen/src/system/configuration_settings.dart';
import 'package:flutter_pcgen/src/system/data_fixes.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

import 'support/data_root.dart';

void main() {
  tearDown(() {
    DataFixes.resetForTest();
    ConfigurationSettings.devLookup = true;
  });

  group('the overlay, on a temp PCGen tree', () {
    late Directory tmp, tree, fixes;
    setUp(() {
      DataFixes.resetForTest();
      tmp = Directory.systemTemp.createTempSync('fp219fix_');
      tree = Directory(p.join(tmp.path, 'pcgen'));
      Directory(p.join(tree.path, 'system', 'gameModes')).createSync(recursive: true);
      Directory(p.join(tree.path, 'data', 'gm', 'set')).createSync(recursive: true);
      File(p.join(tree.path, 'data', 'gm', 'set', 'a.lst')).writeAsStringSync('A pcgen\n');
      File(p.join(tree.path, 'data', 'gm', 'set', 'b.lst')).writeAsStringSync('B pcgen\n');
      fixes = Directory(p.join(tmp.path, 'data-fixes'));
      Directory(p.join(fixes.path, 'data', 'gm', 'set')).createSync(recursive: true);
      File(p.join(fixes.path, 'data', 'gm', 'set', 'a.lst')).writeAsStringSync('A fixed\n');
      File(p.join(fixes.path, 'data', 'gm', 'set', 'new.lst')).writeAsStringSync('NEW\n');
      DataFixes.folderForTest = fixes.path;
    });
    tearDown(() => tmp.deleteSync(recursive: true));

    String read(String rel) => LstFileLoader.readFromURISync(Uri.file(p.join(tree.path, 'data', rel)).toString())!;

    test('a fixed file is read in place of PCGen\'s; an added one as if it were there; others as they are', () async {
      expect(read('gm/set/a.lst'), 'A fixed\n');
      expect(read('gm/set/new.lst'), 'NEW\n');
      expect(read('gm/set/b.lst'), 'B pcgen\n');
      expect(await LstFileLoader.readFromURI(Uri.file(p.join(tree.path, 'data', 'gm', 'set', 'a.lst')).toString()), 'A fixed\n',
          reason: 'the async read too');
    });

    test('only in the data folder of a PCGen tree (one with system/gameModes)', () {
      final plain = Directory(p.join(tmp.path, 'plain', 'data', 'gm', 'set'))..createSync(recursive: true);
      final f = File(p.join(plain.path, 'a.lst'))..writeAsStringSync('plain\n');
      expect(DataFixes.apply(f.path), f.path, reason: 'no system/gameModes beside data/');
      final sys = p.join(tree.path, 'system', 'gameModes', 'x.lst');
      expect(DataFixes.apply(sys), sys, reason: 'system/ is not fixed');
    });

    test('never in a release build', () {
      ConfigurationSettings.devLookup = false;
      expect(read('gm/set/a.lst'), 'A pcgen\n');
    });
  });

  group("the project's fixes over PCGen's checkout (needs PCGEN_ROOT)", () {
    final fixesData = Directory(p.join(DataFixes.folderName, 'data'));
    List<String> fixFiles() => [
          for (final f in fixesData.listSync(recursive: true).whereType<File>())
            p.relative(f.path, from: fixesData.path).replaceAll(r'\', '/'),
        ]..sort();

    test('the fixes are the four files FP-219 found, each named in data-fixes/README.md', () {
      expect(fixFiles(), [
        '5e/wizards_of_the_coast/srd5/_system_reference_document_5.0.pcc',
        '5e/wizards_of_the_coast/srd5/srd5_backgrounds.lst',
        '5e/wizards_of_the_coast/srd5/srd5_kits.lst',
        'homebrew/my_pathfinder_campaign/mpc__align.lst',
      ]);
      final readme = File(p.join(DataFixes.folderName, 'README.md')).readAsStringSync();
      for (final f in fixFiles()) {
        expect(readme, contains('`data/$f`'), reason: f);
      }
    });

    test('each is read in place of the checkout\'s file, through the app\'s reader', () {
      if (noTestData != null) return markTestSkipped(noTestData!);
      final root = testDataRoot();
      for (final rel in fixFiles()) {
        final inCheckout = p.joinAll([root, 'data', ...rel.split('/')]);
        final expected = File(p.joinAll([fixesData.path, ...rel.split('/')])).readAsStringSync();
        expect(LstFileLoader.readFromURISync(Uri.file(inCheckout).toString()), expected, reason: rel);
      }
      // What the fixes change, seen through the reader.
      String read(String rel) => LstFileLoader.readFromURISync(Uri.file(p.joinAll([root, 'data', ...rel.split('/')])).toString())!;
      expect(read('5e/wizards_of_the_coast/srd5/_system_reference_document_5.0.pcc'), contains('ABILITY:srd5_backgrounds.lst'));
      expect(read('5e/wizards_of_the_coast/srd5/srd5_backgrounds.lst'), contains('Urchin'));
      expect(read('homebrew/my_pathfinder_campaign/mpc__align.lst'), contains('\nTrue Neutral\t'));
    });

    test('a fix changes or adds files, never a .pcc of its own (sources are found by listing the checkout)', () {
      if (noTestData != null) return markTestSkipped(noTestData!);
      final root = testDataRoot();
      for (final rel in fixFiles().where((f) => f.endsWith('.pcc'))) {
        expect(File(p.joinAll([root, 'data', ...rel.split('/')])).existsSync(), isTrue, reason: rel);
      }
    });
  });
}
