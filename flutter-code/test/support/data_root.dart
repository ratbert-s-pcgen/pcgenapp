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

// FP-215, FP-219: where tests read PCGen's own data (system/, data/): the
// PCGen checkout named by PCGEN_ROOT (or a legacy name, as the app's
// development lookup, FP-195) when it is a data root, else the repository's
// top above flutter-code/ when it is one (this repository inside a PCGen
// checkout). The repository has no data of its own (FP-219): without
// either, the tests that need data skip ([noTestData]).
//
// Read from the process environment, not ConfigurationSettings.pcgenRoot,
// so tests that pin the lookup's environment (environmentForTest) still
// copy their fixtures from the real data.

import 'dart:io';

import 'package:flutter_pcgen/src/system/configuration_settings.dart';
import 'package:path/path.dart' as p;

/// The folder holding the PCGen system/ and data/ tests read. [environment]
/// stands in for the process's (for this helper's own test).
String testDataRoot({Map<String, String>? environment, String? workingFolder}) {
  final v = ConfigurationSettings.pcgenRootFrom(environment ?? Platform.environment);
  if (v != null && ConfigurationSettings.isDataRoot(v)) return v;
  final cwd = workingFolder ?? Directory.current.path;
  final top = p.normalize(p.join(cwd, '..'));
  if (ConfigurationSettings.isDataRoot(top)) return top;
  return cwd;
}

/// Whether [testDataRoot] holds PCGen's data.
bool get hasTestData => ConfigurationSettings.isDataRoot(testDataRoot());

/// A skip reason for a test that needs PCGen's data, or null when it is
/// there: `test(..., skip: noTestData)`.
String? get noTestData => hasTestData ? null : 'needs PCGen data: set PCGEN_ROOT to a PCGen checkout';

/// FP-219: Java PCGen's checkout (its code/testsuite and outputsheets), read
/// only: PCGEN_ROOT (or a legacy name), else the repository's top when it
/// is a PCGen checkout, else a folder pcgen-java beside the repository.
String javaCheckoutDir({Map<String, String>? environment}) {
  final v = ConfigurationSettings.pcgenRootFrom(environment ?? Platform.environment);
  if (v != null) return v;
  final top = p.normalize(p.join(Directory.current.path, '..'));
  if (Directory(p.join(top, 'code', 'testsuite')).existsSync()) return top;
  return p.normalize(p.join(top, '..', 'pcgen-java'));
}

/// [relative] (a path with '/' separators, e.g. 'data/35e/x.pcc') under
/// [testDataRoot].
String testDataPath(String relative) => p.joinAll([testDataRoot(), ...relative.split('/')]);

/// The team's folder (its testdata): three folders above the
/// working folder (flutter-code -> worktree -> wt -> team). Only a default:
/// each use has its own environment variable (FP_TESTDATA, FP_AUDIT_PCG).
String teamDir() => p.normalize(p.join(Directory.current.path, '..', '..', '..'));

/// A skip reason for a test that reads Java PCGen's checkout (its source,
/// code/testsuite or git history), or null when it is there.
String? get noJavaCheckout => Directory(p.join(javaCheckoutDir(), 'code')).existsSync()
    ? null
    : 'needs a PCGen checkout: set PCGEN_ROOT';
