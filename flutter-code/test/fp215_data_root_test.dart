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

// FP-215: tests read PCGen's own data from PCGEN_ROOT's checkout when it
// is set, else from the repo (test/support/data_root.dart), so the suite
// passes with the repo's data/ and system/ removed (the project owner's D6).

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

import 'support/data_root.dart';

void main() {
  late Directory tmp;
  setUpAll(() => tmp = Directory.systemTemp.createTempSync('fp215_'));
  tearDownAll(() => tmp.deleteSync(recursive: true));

  test('PCGEN_ROOT naming a data root (system/gameModes) is where tests read', () {
    final root = Directory(p.join(tmp.path, 'pcgen'));
    Directory(p.join(root.path, 'system', 'gameModes')).createSync(recursive: true);
    expect(testDataRoot(environment: {'PCGEN_ROOT': ' ${root.path} '}), root.path);
  });

  // FP-219: the working folder is pinned, so the real one's parent (a
  // PCGen checkout once this repository is merged into PCGen's) cannot leak.
  test('unset, empty, or not a data root: the working folder (the repo)', () {
    final notData = Directory(p.join(tmp.path, 'empty'))..createSync();
    final work = Directory(p.join(tmp.path, 'alone', 'flutter-code'))..createSync(recursive: true);
    for (final env in [<String, String>{}, {'PCGEN_ROOT': ''}, {'PCGEN_ROOT': notData.path}]) {
      expect(testDataRoot(environment: env, workingFolder: work.path), work.path, reason: '$env');
    }
  });

  test('FP-219: unset, and the folder above the working folder is a PCGen checkout: that folder', () {
    final top = Directory(p.join(tmp.path, 'merged'));
    Directory(p.join(top.path, 'system', 'gameModes')).createSync(recursive: true);
    final work = Directory(p.join(top.path, 'flutter-code'))..createSync();
    expect(testDataRoot(environment: const {}, workingFolder: work.path), top.path);
  });

  test('testDataPath joins a slash path under the root', () {
    expect(testDataPath('data/35e/x.pcc'), p.join(testDataRoot(), 'data', '35e', 'x.pcc'));
  });
}
