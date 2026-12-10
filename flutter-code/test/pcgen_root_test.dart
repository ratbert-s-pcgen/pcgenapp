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

// FP-225: a PCGEN_ROOT that is set but is not a PCGen checkout fails here,
// once, with what is wrong, instead of every test that needs PCGen data
// skipping. Unset, it skips; right, it passes. The compat run has the same
// check in test/compat/pcgen_root_compat_test.dart.

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'support/data_root.dart';

void main() {
  test('PCGEN_ROOT, when set, is a PCGen checkout', () {
    final bad = badPcgenRoot();
    if (bad != null) fail(bad);
    if (noJavaCheckout != null || !hasTestData) {
      markTestSkipped('PCGEN_ROOT is not set: the checks that need PCGen skip (see docs/BUILD.md)');
    }
  });

  test('the message names what is missing; unset or right is no message', () {
    final empty = Directory.systemTemp.createTempSync('fp225_root_');
    addTearDown(() => empty.deleteSync(recursive: true));
    final msg = badPcgenRoot(environment: {'PCGEN_ROOT': empty.path})!;
    expect(msg, allOf(contains('PCGEN_ROOT is set to'), contains('no code/ folder'), contains('no system/gameModes/ folder')));
    expect(badPcgenRoot(environment: const {}), isNull);

    Directory('${empty.path}/code').createSync();
    expect(badPcgenRoot(environment: {'PCGEN_ROOT': empty.path}), allOf(isNot(contains('no code/')), contains('gameModes')));
    Directory('${empty.path}/system/gameModes').createSync(recursive: true);
    expect(badPcgenRoot(environment: {'PCGEN_ROOT': empty.path}), isNull);
    expect(badPcgenRoot(environment: {'FP_PCGEN_ROOT': '${empty.path}/nowhere'}), allOf(contains('nowhere'), startsWith('FP_PCGEN_ROOT (an older name for PCGEN_ROOT) is set to')),
        reason: 'a legacy name is read too, and the message names it');
  });
}
