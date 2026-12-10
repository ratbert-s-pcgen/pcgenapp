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

// FP-6: the compatibility check's safety guard refuses the user's real
// characters folder. Fast, no data needed, so it is not tagged `compat`.
//
// Only path checks use the real folder's name; no test here ever tries to
// write it. The write test uses a made-up path under the system temp folder
// that the same "Documents/PCGen" rule covers, so a broken guard could only
// write inside temp.

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'compat_support.dart';

void main() {
  final profile = Platform.environment['USERPROFILE'] ?? Platform.environment['HOME'] ?? '/home/user';
  final real = '$profile${Platform.pathSeparator}someone${Platform.pathSeparator}Home'
      '${Platform.pathSeparator}Documents${Platform.pathSeparator}PCGen'
      '${Platform.pathSeparator}characters${Platform.pathSeparator}Alice.pcg';

  test('real character folder and profile paths are forbidden', () {
    expect(isForbiddenPath(real), isTrue);
    expect(isForbiddenPath('C:/Users/someone/Documents/PCGen/characters/x.pcg'), isTrue);
    expect(isForbiddenPath(Uri.file(real).toString()), isTrue);
  });

  test('the profile rule, with a made-up profile and temp folder', () {
    // Review N5: the team's runs set USERPROFILE to a scratch folder under
    // temp, which the guard always allows, so the rule is checked here with
    // made-up folders (only path strings; nothing is touched).
    const profile = 'C:/Users/madeup', temp = 'C:/Users/madeup/AppData/Local/Temp';
    expect(isForbiddenPathWith('C:/Users/madeup/notes.txt', profile: profile, temp: temp), isTrue);
    expect(isForbiddenPathWith(r'C:\Users\MadeUp\Desktop\a.pcg', profile: profile, temp: temp), isTrue,
        reason: 'either slash, any case');
    expect(isForbiddenPathWith('C:/Users/madeup', profile: profile, temp: temp), isTrue);
    expect(isForbiddenPathWith('C:/Users/madeup/AppData/Local/Temp/x/a.pcg', profile: profile, temp: temp), isFalse,
        reason: 'temp inside the profile is allowed');
    expect(isForbiddenPathWith('C:/Users/madeupother/a.pcg', profile: profile, temp: temp), isFalse,
        reason: 'only the profile folder itself, not a name that starts the same');
    expect(isForbiddenPathWith('C:/src/a.pcg', profile: profile, temp: temp), isFalse);
    expect(isForbiddenPathWith('C:/src/a.pcg', profile: null, temp: temp), isFalse);
  });

  test('FP-224: a clone under the profile, with a made-up profile', () {
    // A contributor's clone usually sits under their home folder. Only path
    // strings; nothing is touched.
    const profile = 'C:/Users/madeup', temp = 'C:/Users/madeup/AppData/Local/Temp';
    const clone = 'C:/Users/madeup/src/flutter_pcgen', java = 'C:/Users/madeup/src/pcgen';
    const javaOwn = ['$java/characters', '$java/settings'];
    bool forbidden(String path, [List<String> allowed = const [clone, java]]) =>
        isForbiddenPathWith(path, profile: profile, temp: temp, allowed: allowed, refused: javaOwn);

    expect(forbidden('C:/Users/madeup/src/flutter_pcgen/flutter-code/build/compat/a.md'), isFalse,
        reason: 'the clone itself is allowed');
    expect(forbidden('C:/Users/madeup/src/flutter_pcgen/README.md', [r'C:\Users\madeup\src\flutter_pcgen\']), isFalse,
        reason: 'a clone folder given with a trailing slash');
    expect(forbidden(r'C:\Users\MadeUp\src\Flutter_PCGen\flutter-code\testdata\a.pcg'), isFalse,
        reason: 'either slash, any case');
    expect(forbidden(clone), isFalse);
    expect(forbidden('C:/Users/madeup/src/pcgen/data/35e/a.pcc'), isFalse, reason: 'the PCGEN_ROOT checkout');
    expect(forbidden('C:/Users/madeup/AppData/Local/Temp/fp6_x/a.pcg'), isFalse, reason: 'temp');

    expect(forbidden('C:/Users/madeup/Documents/PCGen/characters/a.pcg'), isTrue);
    expect(forbidden('C:/Users/madeup/src/flutter_pcgen/Documents/PCGen/a.pcg'), isTrue,
        reason: 'a Documents/PCGen folder is refused even inside the clone');
    expect(forbidden('C:/Users/madeup/Documents/notes.txt'), isTrue, reason: 'the rest of the profile');
    expect(forbidden('C:/Users/madeup/src/other/a.pcg'), isTrue);
    expect(forbidden('C:/Users/madeup/src/flutter_pcgen_old/a.pcg'), isTrue,
        reason: 'only the clone folder itself, not a name that starts the same');
    expect(forbidden('C:/Users/madeup'), isTrue);

    expect(forbidden('C:/Users/madeup/Desktop/a.pcg', [profile]), isTrue,
        reason: 'an allowed folder that is the profile opens nothing');
    expect(forbidden('C:/Users/madeup/Desktop/a.pcg', [profile.substring(0, profile.lastIndexOf('/'))]), isTrue,
        reason: 'nor one that holds the profile');
    expect(forbidden('C:/Users/madeup/Desktop/a.pcg', ['C:/Users/madeup/']), isTrue,
        reason: 'nor the profile with a trailing slash');
    expect(forbidden('C:/Users/madeup/Desktop/a.pcg', ['', '/']), isTrue,
        reason: 'nor an empty folder or a root (an empty name is the working folder, not on this '
            "made-up profile's drive)");
  });

  test('FP-224 review F1: `..`, `/./` and `//` cannot step out of an allowed folder', () {
    const profile = 'C:/Users/madeup', temp = 'C:/Users/madeup/AppData/Local/Temp';
    const clone = 'C:/Users/madeup/src/flutter_pcgen';
    bool forbidden(String path) => isForbiddenPathWith(path, profile: profile, temp: temp, allowed: const [clone]);

    expect(forbidden('C:/Users/madeup/src/flutter_pcgen/flutter-code/../../../Desktop/a.pcg'), isTrue,
        reason: '.. out of the clone into the profile');
    expect(forbidden('C:/Users/madeup/src/flutter_pcgen/../../Documents/./PCGen/characters/a.pcg'), isTrue,
        reason: 'the real characters folder, spelled with .. and /./');
    expect(forbidden('C:/Users/madeup/src/flutter_pcgen/../../Documents//PCGen/characters/a.pcg'), isTrue,
        reason: 'and with //');
    expect(forbidden(r'C:\Users\madeup\src\flutter_pcgen\..\..\Documents\.\PCGen\a.pcg'), isTrue,
        reason: 'the same with backslashes');
    expect(forbidden('C:/Users/madeup/AppData/Local/Temp/../../../Desktop/a.pcg'), isTrue, reason: '.. out of temp');
    expect(forbidden('C:/src/Documents/./PCGen/a.pcg'), isTrue, reason: 'Documents/PCGen outside the profile too');
    expect(forbidden('C:/src//Documents//PCGen/a.pcg'), isTrue);

    expect(forbidden('C:/Users/madeup/src/flutter_pcgen/./flutter-code//build/a.md'), isFalse,
        reason: '/./ and // that stay inside the clone');
    expect(forbidden('C:/Users/madeup/src/flutter_pcgen/flutter-code/../README.md'), isFalse,
        reason: '.. that stays inside the clone');

    // A relative path joins the real working folder (flutter-code). With the
    // profile three folders up and the clone one up, as in a clone at
    // <profile>/src/<clone>, `../../../Desktop` is the profile's Desktop.
    final cwd = Directory.current.absolute;
    final rel = isForbiddenPathWith('../../../Desktop/a.pcg',
        profile: cwd.parent.parent.parent.path, temp: temp, allowed: [cwd.parent.path, cwd.path]);
    expect(rel, isTrue, reason: 'a relative ../../.. path out of the working folder');
    expect(
        isForbiddenPathWith('../README.md',
            profile: cwd.parent.parent.parent.path, temp: temp, allowed: [cwd.parent.path, cwd.path]),
        isFalse,
        reason: 'a relative path into the clone');
  });

  test('FP-224 review M1: the PCGEN_ROOT checkout\'s characters, settings and custom data are refused', () {
    const profile = 'C:/Users/madeup', temp = 'C:/Users/madeup/AppData/Local/Temp';
    const java = 'C:/Users/madeup/PCGen6', other = 'C:/src/pcgen';
    bool forbidden(String path, String root) => isForbiddenPathWith(path,
        profile: profile,
        temp: temp,
        allowed: [root],
        refused: ['$root/characters', '$root/settings', '$root/data/customsources']);

    expect(forbidden('C:/Users/madeup/PCGen6/data/35e/a.pcc', java), isFalse, reason: 'the checkout is read');
    expect(forbidden('C:/Users/madeup/PCGen6/characters/a.pcg', java), isTrue);
    expect(forbidden('C:/Users/madeup/PCGen6/settings/options.ini', java), isTrue);
    expect(forbidden(r'C:\Users\MadeUp\PCGen6\Settings', java), isTrue, reason: 'the folder itself, any case');
    expect(forbidden('C:/Users/madeup/PCGen6/data/../characters/a.pcg', java), isTrue, reason: 'also through ..');
    expect(forbidden('C:/src/pcgen/characters/a.pcg', other), isTrue, reason: 'also outside the profile');
    expect(forbidden('C:/src/pcgen/settings/a.ini', other), isTrue);
    expect(forbidden('C:/src/pcgen/charactersheets/a.ftl', other), isFalse, reason: 'not a name that starts the same');
    expect(forbidden('C:/Users/madeup/PCGen6/data/customsources/customEquipment.lst', java), isTrue,
        reason: "Java's default custom-data folder");
    expect(forbidden('C:/src/pcgen/data/customsources', other), isTrue);
    expect(forbidden('C:/Users/madeup/PCGen6/data/35e/../customsources/a.lst', java), isTrue);
    expect(forbidden('C:/Users/madeup/PCGen6/data/customsourcesx/a.lst', java), isFalse);

    // The real guard refuses the real checkout's folders.
    final sep = Platform.pathSeparator;
    expect(isForbiddenPath('${pcgenJavaDir()}${sep}characters${sep}a.pcg'), isTrue);
    expect(isForbiddenPath('${pcgenJavaDir()}${sep}settings${sep}a.ini'), isTrue);
    expect(isForbiddenPath('${pcgenJavaDir()}${sep}data${sep}customsources${sep}a.lst'), isTrue);
  });

  test('FP-224 R1 review: drive-relative, Win32 namespace and admin-share paths are refused outright', () {
    const profile = 'C:/Users/madeup', temp = 'C:/Users/madeup/AppData/Local/Temp';
    const clone = 'C:/Users/madeup/src/flutter_pcgen';
    bool forbidden(String path) => isForbiddenPathWith(path, profile: profile, temp: temp, allowed: const [clone]);

    // Drive-relative: Windows opens these against drive C's own current
    // folder, which is not the working folder the guard would join them to.
    expect(forbidden(r'C:Users\madeup\Desktop\a.pcg'), isTrue, reason: 'the cwd on another drive');
    expect(forbidden(r'C:..\..\..\Desktop\a.pcg'), isTrue, reason: 'the cwd on C, in the clone');
    expect(forbidden(r'C:Documents\PCGen\characters\a.pcg'), isTrue);
    expect(forbidden('C:foo'), isTrue);
    expect(forbidden('c:foo/a.pcg'), isTrue, reason: 'either slash, any case');
    expect(forbidden('C:'), isTrue, reason: 'a bare drive');
    expect(isForbiddenPath('C:foo'), isTrue, reason: 'the real guard too');

    // Win32 namespaces and admin shares, each with both slashes. The
    // backslash form is made from the slash form by [win], so the
    // repository's own path rules see only the slash form.
    String win(String s) => s.replaceAll('/', r'\');
    for (final s in [
      '//?/C:/Users/madeup/Desktop/a.pcg',
      '//./C:/Users/madeup/Desktop/a.pcg',
      '//?/C:/Users/madeup/src/flutter_pcgen/a.md', // even into the clone
      '//./C:/Users/madeup/src/flutter_pcgen/a.md',
      '//localhost/C\$/Users/madeup/Desktop/a.pcg',
      '//server/c\$/Users/madeup/src/flutter_pcgen/a.md',
      '//server/ADMIN\$', // the share itself, any name ending in $
      '/??/C:/Users/madeup/Desktop/a.pcg', // FP-225: the NT object namespace
      '/??/C:/Users/madeup/src/flutter_pcgen/a.md',
      '/??/UNC/server/share/a.pcg',
    ]) {
      expect(forbidden(s), isTrue, reason: s);
      expect(forbidden(win(s)), isTrue, reason: win(s));
    }
    expect(isForbiddenPath(win('//?/C:/src/a.pcg')), isTrue, reason: 'the real guard too');
    expect(isForbiddenPath(win('//./C:/src/a.pcg')), isTrue);
    expect(isForbiddenPath(win('/??/C:/src/a.pcg')), isTrue, reason: 'FP-225: the real guard too');

    // Still allowed: a normal share, and full drive paths.
    expect(forbidden(r'\\server\share\a.pcg'), isFalse);
    expect(forbidden('C:/Users/madeup/src/flutter_pcgen/a.md'), isFalse);
    expect(forbidden(r'C:\src\a.pcg'), isFalse);
  });

  test('temp folder, the working folder and the clone are allowed', () {
    expect(isForbiddenPath('${Directory.systemTemp.path}${Platform.pathSeparator}fp6_x${Platform.pathSeparator}a.pcg'),
        isFalse);
    expect(isForbiddenPath('data${Platform.pathSeparator}x.lst'), isFalse);
    expect(isForbiddenPath(Directory.current.absolute.path), isFalse);
    final top = Process.runSync('git', ['rev-parse', '--show-toplevel']);
    if (top.exitCode == 0) {
      expect(isForbiddenPath('${(top.stdout as String).trim()}/README.md'), isFalse, reason: 'the git top folder');
    }
  });

  test('inside the guard, making a File under a Documents/PCGen folder throws and is recorded', () async {
    final sep = Platform.pathSeparator;
    final fake = '${Directory.systemTemp.path}${sep}fp6_guard_test${sep}Documents${sep}PCGen'
        '${sep}characters${sep}Made_up.pcg';
    expect(isForbiddenPath(fake), isTrue, reason: 'the same rule as the real folder must cover it');
    final printed = <String>[], refused = <String>[];
    Object? error;
    await guardedZone(() async {
      try {
        File(fake).writeAsStringSync('must never be written');
      } catch (e) {
        error = e;
      }
    }, printed: printed, refused: refused);
    expect(error, isA<ForbiddenPathError>());
    expect(refused, [fake]);
    expect(File(fake).existsSync(), isFalse);
  });
}
