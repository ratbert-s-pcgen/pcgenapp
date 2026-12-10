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

// FP-218: the first start under the new app id copies the earlier id's
// settings folder across (UserFolders.carryOver). Temp folders only.
import 'dart:io';

import 'package:flutter_pcgen/src/app_identity.dart';
import 'package:flutter_pcgen/src/system/user_folders.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

late Directory tmp;

File put(String path, String text) => File(path)
  ..createSync(recursive: true)
  ..writeAsStringSync(text);

void main() {
  setUp(() => tmp = Directory.systemTemp.createTempSync('fp218_'));
  tearDown(() => tmp.deleteSync(recursive: true));

  group('Windows: %APPDATA%\\<company>\\PCGenApp', () {
    String roaming() => p.join(tmp.path, 'Roaming');
    String newDir() => p.join(roaming(), appCompany, appFolderName);
    String oldDir() => p.join(roaming(), 'io.github.someone_earlier', appFolderName);

    test('copies every file and folder; the old folder is kept as it was', () {
      put(p.join(oldDir(), 'config.ini'), 'language=fr');
      put(p.join(oldDir(), 'options.ini'), 'a=1');
      put(p.join(oldDir(), 'sub', 'deep.txt'), 'deep');
      expect(UserFolders.carryOver(newDir(), windows: true), oldDir());
      expect(File(p.join(newDir(), 'config.ini')).readAsStringSync(), 'language=fr');
      expect(File(p.join(newDir(), 'options.ini')).readAsStringSync(), 'a=1');
      expect(File(p.join(newDir(), 'sub', 'deep.txt')).readAsStringSync(), 'deep');
      expect(File(p.join(oldDir(), 'config.ini')).readAsStringSync(), 'language=fr', reason: 'copy, never move');
      expect(File(p.join(oldDir(), 'sub', 'deep.txt')).existsSync(), isTrue);
    });

    test('an empty new folder (path_provider makes it) is filled', () {
      put(p.join(oldDir(), 'config.ini'), 'x');
      Directory(newDir()).createSync(recursive: true);
      expect(UserFolders.carryOver(newDir(), windows: true), oldDir());
      expect(File(p.join(newDir(), 'config.ini')).existsSync(), isTrue);
    });

    test('the copy goes through a partial folder: a cut-short one from before is replaced, none is left', () {
      put(p.join(oldDir(), 'config.ini'), 'fresh');
      put(p.join('${newDir()}.fp218-partial', 'config.ini'), 'half');
      put(p.join('${newDir()}.fp218-partial', 'stale.txt'), 'half');
      expect(UserFolders.carryOver(newDir(), windows: true), oldDir());
      expect(File(p.join(newDir(), 'config.ini')).readAsStringSync(), 'fresh');
      expect(File(p.join(newDir(), 'stale.txt')).existsSync(), isFalse, reason: 'the half copy is not kept');
      expect(Directory('${newDir()}.fp218-partial').existsSync(), isFalse);
    });

    test('a copy cut short leaves no settings in the new folder, so the next start copies again', () {
      put(p.join(oldDir(), 'a.ini'), 'a');
      put(p.join(oldDir(), 'm', 'b.ini'), 'b');
      final locked = put(p.join(oldDir(), 'z.ini'), 'z').openSync(mode: FileMode.append)
        ..lockSync(FileLock.exclusive);
      try {
        expect(() => UserFolders.carryOver(newDir(), windows: true), throwsA(anything));
      } finally {
        locked
          ..unlockSync()
          ..closeSync();
      }
      final target = Directory(newDir());
      expect(target.existsSync() && target.listSync().isNotEmpty, isFalse, reason: 'no half-filled settings folder');
      expect(UserFolders.carryOver(newDir(), windows: true), oldDir());
      expect(File(p.join(newDir(), 'z.ini')).readAsStringSync(), 'z');
      expect(File(p.join(newDir(), 'm', 'b.ini')).readAsStringSync(), 'b');
    }, skip: Platform.isWindows ? false : 'a locked file stops a copy only on Windows');

    test('nothing when the new folder already has settings', () {
      put(p.join(oldDir(), 'config.ini'), 'old');
      put(p.join(newDir(), 'config.ini'), 'new');
      expect(UserFolders.carryOver(newDir(), windows: true), isNull);
      expect(File(p.join(newDir(), 'config.ini')).readAsStringSync(), 'new');
    });

    test('nothing when there is no earlier folder, or more than one', () {
      expect(UserFolders.carryOver(newDir(), windows: true), isNull);
      put(p.join(roaming(), 'io.github.other', 'NotThisApp', 'x'), 'x');
      put(p.join(roaming(), 'Something', appFolderName, 'x'), 'x');
      expect(UserFolders.carryOver(newDir(), windows: true), isNull, reason: 'other apps and non-io.github folders');
      put(p.join(oldDir(), 'config.ini'), 'x');
      put(p.join(roaming(), 'io.github.another', appFolderName, 'config.ini'), 'y');
      expect(UserFolders.carryOver(newDir(), windows: true), isNull, reason: 'two candidates: no guess');
      expect(Directory(newDir()).existsSync(), isFalse);
    });
  });

  group('Linux and macOS: <support>/<app id>', () {
    String share() => p.join(tmp.path, 'share');

    test('copies the earlier io.github.*.pcgenapp folder', () {
      final old = p.join(share(), 'io.github.someone_earlier.pcgenapp');
      put(p.join(old, 'config.ini'), 'l');
      put(p.join(old, 'system', 'gameModes', 'x.lst'), 'data');
      final mine = p.join(share(), appId);
      expect(UserFolders.carryOver(mine, windows: false), old);
      expect(File(p.join(mine, 'system', 'gameModes', 'x.lst')).readAsStringSync(), 'data');
      expect(File(p.join(old, 'config.ini')).existsSync(), isTrue);
    });

    test('the bundle id form (macOS) is found the same way; other apps are not', () {
      put(p.join(share(), 'io.github.someone.otherapp', 'x'), 'x');
      expect(UserFolders.carryOver(p.join(share(), macBundleId), windows: false), isNull);
      final old = p.join(share(), 'io.github.someone-earlier.pcgenapp');
      put(p.join(old, 'config.ini'), 'm');
      expect(UserFolders.carryOver(p.join(share(), macBundleId), windows: false), old);
    });
  });

  test('under flutter test the real folders are never touched', () async {
    expect(await UserFolders.carryOverSettings(), isNull);
  });
}
