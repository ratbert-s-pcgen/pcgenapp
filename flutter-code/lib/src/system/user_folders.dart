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

// The user's documents folder: the one place the app resolves it (FP-69
// review F1). Under `flutter test` it is never the real one: a test folder
// must be set (test/flutter_test_config.dart sets one for every test file),
// or resolving it fails the test.

import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_pcgen/src/app_identity.dart';
import 'package:path_provider/path_provider.dart';

class UserFolders {
  UserFolders._();

  /// The documents folder tests use in place of the user's.
  @visibleForTesting
  static String? documentsForTest;

  /// True when running under `flutter test`.
  static bool get runningTests => Platform.environment['FLUTTER_TEST'] == 'true';

  /// The documents folder (on Windows `Documents`, holding Java PCGen's
  /// `PCGen` folder with the user's characters). FP-192a: the app no longer
  /// keeps data here; an older build's packs folder `pcgen` is left alone.
  static Future<Directory> documents() async {
    final forTest = documentsForTest;
    if (forTest != null) return Directory(forTest);
    if (runningTests) {
      throw StateError('A test resolved the real documents folder. Set '
          'UserFolders.documentsForTest (test/flutter_test_config.dart does).');
    }
    return getApplicationDocumentsDirectory();
  }

  /// The settings folder tests use in place of the app's.
  @visibleForTesting
  static String? settingsForTest;

  /// FP-175a: the folder of the port's own settings file (config.ini): the
  /// app support folder, away from the documents folder and from any Java
  /// PCGen settings. Under `flutter test` a test folder must be set.
  static Future<Directory> settings() async {
    final forTest = settingsForTest;
    if (forTest != null) return Directory(forTest);
    if (runningTests) {
      throw StateError('A test resolved the real settings folder. Set '
          'UserFolders.settingsForTest (test/flutter_test_config.dart does).');
    }
    return getApplicationSupportDirectory();
  }

  /// The app data folder tests use in place of the app's.
  @visibleForTesting
  static String? appDataForTest;

  /// FP-192a (FP-192 D4): the app's own data folder, holding the data it
  /// installs (system/, data/, the packs list): on Windows
  /// `%LOCALAPPDATA%\<appFolderName>`, elsewhere the platform's app support
  /// folder. Never the documents folder (on Windows that is Java PCGen's
  /// Documents\PCGen, with the user's characters). The name comes from
  /// [appFolderName]. Under `flutter test` a test folder must be set.
  static Future<Directory> appData() async {
    final forTest = appDataForTest;
    if (forTest != null) return Directory(forTest);
    if (runningTests) {
      throw StateError('A test resolved the real app data folder. Set '
          'UserFolders.appDataForTest (test/flutter_test_config.dart does).');
    }
    final local = Platform.isWindows ? Platform.environment['LOCALAPPDATA'] : null;
    if (local != null && local.isNotEmpty) {
      return Directory('$local${Platform.pathSeparator}$appFolderName');
    }
    return getApplicationSupportDirectory();
  }

  /// FP-218: the settings folder's name comes from the app id, which changed
  /// (to [appCompany], [appId], [macBundleId]). On the first start under the
  /// new id, the folder of the earlier id is copied across so the user keeps
  /// their settings and, off Windows, their installed data. The old folder is
  /// never changed or deleted. Nothing is done under `flutter test`, when the
  /// new folder already has files, or when no earlier folder (or more than
  /// one) is found. Returns the folder copied from, or null.
  ///
  /// Desktop only in effect: on sandboxed macOS (an App Store build), iOS
  /// and Android each app id has its own container, so the new id cannot
  /// see the earlier id's folder and nothing is found.
  static Future<String?> carryOverSettings() async {
    if (runningTests) return null;
    try {
      final dir = await getApplicationSupportDirectory();
      return carryOver(dir.path, windows: Platform.isWindows);
    } catch (_) {
      return null; // never stops the app from starting
    }
  }

  /// [carryOverSettings] for the settings folder [newPath] (a test gives a
  /// temp folder). The earlier folder is found by its shape beside the new
  /// one, not by name:
  /// - Windows: `%APPDATA%\<company>\<appFolderName>`, so another
  ///   `io.github.*` company folder in `%APPDATA%` that holds a folder of the
  ///   same name;
  /// - Linux and macOS: the support folder is named by the app or bundle id,
  ///   so another `io.github.*.pcgenapp` folder beside it.
  static String? carryOver(String newPath, {required bool windows}) {
    final target = Directory(newPath);
    if (target.existsSync() && target.listSync().isNotEmpty) return null;
    final sep = Platform.pathSeparator;
    final candidates = <Directory>[];
    if (windows) {
      final company = target.parent;
      final roaming = company.parent;
      if (!roaming.existsSync()) return null;
      final ownCompany = _baseName(company.path).toLowerCase();
      for (final d in roaming.listSync().whereType<Directory>()) {
        final name = _baseName(d.path).toLowerCase();
        if (!name.startsWith('io.github.') || name == ownCompany) continue;
        final old = Directory('${d.path}$sep${_baseName(target.path)}');
        if (old.existsSync()) candidates.add(old);
      }
    } else {
      final parent = target.parent;
      if (!parent.existsSync()) return null;
      final own = _baseName(target.path).toLowerCase();
      for (final d in parent.listSync().whereType<Directory>()) {
        final name = _baseName(d.path).toLowerCase();
        if (name != own && name.startsWith('io.github.') && name.endsWith('.pcgenapp')) candidates.add(d);
      }
    }
    if (candidates.length != 1) return null;
    // Review R1: copy into a folder beside the target, then rename it into
    // place, so a copy cut short (the app closed, a full disk) leaves no
    // half-filled settings folder: the next start tries again. A partial
    // folder from such an earlier try is the app's own and is replaced.
    final partial = Directory('${target.path}.fp218-partial');
    if (partial.existsSync()) partial.deleteSync(recursive: true);
    _copyTree(candidates.single, partial);
    if (target.existsSync()) target.deleteSync(); // empty (checked above)
    partial.renameSync(target.path);
    return candidates.single.path;
  }

  static String _baseName(String path) {
    final parts = path.split(RegExp(r'[\\/]+'))..removeWhere((p) => p.isEmpty);
    return parts.isEmpty ? path : parts.last;
  }

  /// Copies every file and folder of [from] into [to] (made if missing);
  /// links are not followed.
  static void _copyTree(Directory from, Directory to) {
    to.createSync(recursive: true);
    final sep = Platform.pathSeparator;
    for (final e in from.listSync(followLinks: false)) {
      final dest = '${to.path}$sep${_baseName(e.path)}';
      if (e is File) {
        e.copySync(dest);
      } else if (e is Directory) {
        _copyTree(e, Directory(dest));
      }
    }
  }
}
