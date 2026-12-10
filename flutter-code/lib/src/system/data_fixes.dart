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

// FP-219: the project's own changes to PCGen's data, kept in
// flutter-code/data-fixes/ (mirroring PCGen's data/; see its README.md)
// since the repository no longer carries PCGen's data. A development run
// reads a fixed file in place of PCGen's, and a file the fixes add, as if
// they were in the PCGen checkout. A release build never does: its data
// packs carry the fixes (port-additions.zip, tool/pack).

import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_pcgen/src/system/configuration_settings.dart';
import 'package:path/path.dart' as p;

class DataFixes {
  DataFixes._();

  /// The folder's name, in flutter-code/.
  static const String folderName = 'data-fixes';

  /// The fixes folder tests use instead of `data-fixes` in the working
  /// folder.
  @visibleForTesting
  static String? folderForTest;

  /// The fixes folder, or null: development only
  /// ([ConfigurationSettings.devLookup]), `<working folder>/data-fixes` when
  /// it exists.
  static String? get folder {
    if (!ConfigurationSettings.devLookup) return null;
    if (folderForTest != null) return folderForTest;
    final f = p.join(ConfigurationSettings.workingFolder, folderName);
    return Directory(f).existsSync() ? f : null;
  }

  // A folder named data -> whether its parent is a PCGen tree.
  static final Map<String, bool> _dataFolders = {};

  /// The file to read for [path]: its fix when [path] lies in the `data`
  /// folder of a PCGen tree (one with system/gameModes) and the fixes folder
  /// has a file at the same path under its own `data`; else [path].
  static String apply(String path) {
    final fixes = folder;
    if (fixes == null) return path;
    final parts = p.split(p.normalize(p.absolute(path)));
    // The innermost folder named data whose parent is a PCGen tree.
    for (var i = parts.length - 2; i > 0; i--) {
      if (parts[i].toLowerCase() != 'data') continue;
      final data = p.joinAll(parts.sublist(0, i + 1));
      final isTree = _dataFolders.putIfAbsent(data, () => ConfigurationSettings.isDataRoot(p.dirname(data)));
      if (!isTree) continue;
      final fixed = p.joinAll([fixes, 'data', ...parts.sublist(i + 1)]);
      return File(fixed).existsSync() ? fixed : path;
    }
    return path;
  }

  /// Forgets which folders are PCGen trees (tests that make and remove
  /// them).
  @visibleForTesting
  static void resetForTest() {
    folderForTest = null;
    _dataFolders.clear();
  }
}
