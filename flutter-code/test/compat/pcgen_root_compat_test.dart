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

// FP-225: in the compat run, a PCGEN_ROOT that is set but is not a PCGen
// checkout fails here, once, with what is wrong; the other compat files
// skip (compat_support.dart skipWithoutPcgenRoot). Unset, this skips with
// the README reason; right, it passes. Not gated itself.
@Tags(['compat'])
library;

import 'package:flutter_test/flutter_test.dart';

import '../support/data_root.dart';
import 'compat_support.dart';

void main() {
  test('PCGEN_ROOT, when set, is a PCGen checkout (compat run)', () {
    final bad = badPcgenRoot();
    if (bad != null) fail(bad);
    if (noJavaCheckout != null || !hasTestData) markTestSkipped(needsPcgenRoot);
  });
}
