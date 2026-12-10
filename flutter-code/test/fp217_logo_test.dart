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

// FP-217: PCGenApp's own logo replaces PCGen's. No asset or platform icon is a
// copy of a PCGen file, the old logo is gone, and the icons are drawn at the
// sizes the tiers in tool/logo/SOURCE.md name.

import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

import 'support/data_root.dart';

/// Where the app's images and the platform icons live.
const iconFolders = [
  'assets',
  'android/app/src/main/res',
  'ios/Runner/Assets.xcassets',
  'macos/Runner/Assets.xcassets',
  'web',
  'windows/runner/resources',
  'tool/logo',
];

/// assets/licences holds PCGen's OGL text on purpose (FP-192d pins it).
bool exempt(String rel) => rel.startsWith('assets/licences/');

List<File> filesUnder(String root) => [
      for (final e in Directory(root).listSync(recursive: true))
        if (e is File) e,
    ];

String rel(File f) => p.relative(f.path).replaceAll(r'\', '/');

/// PNG width and height from the IHDR chunk.
(int, int) pngSize(Uint8List b) {
  final d = ByteData.sublistView(b);
  return (d.getUint32(16), d.getUint32(20));
}

/// The widths of an .ico's entries (0 means 256).
List<int> icoSizes(Uint8List b) {
  final d = ByteData.sublistView(b);
  return [for (var i = 0; i < d.getUint16(4, Endian.little); i++) b[6 + 16 * i] == 0 ? 256 : b[6 + 16 * i]];
}

/// Our files (in [iconFolders]) that are byte-equal to a file under one of
/// [tops], as 'ours = theirs' with theirs relative to [base].
List<String> copiesIn(String base, List<String> tops) {
  final ours = <String, List<String>>{}; // length -> paths
  final files = <String, File>{};
  for (final folder in iconFolders) {
    for (final f in filesUnder(folder)) {
      if (exempt(rel(f)) || f.lengthSync() == 0) continue; // empty .gitkeep files equal any empty file
      files[rel(f)] = f;
      ours.putIfAbsent('${f.lengthSync()}', () => []).add(rel(f));
    }
  }
  expect(files, isNotEmpty);
  final copies = <String>[];
  for (final top in tops) {
    expect(Directory(p.join(base, top)).existsSync(), isTrue, reason: top);
    for (final f in filesUnder(p.join(base, top))) {
      final same = ours['${f.lengthSync()}'];
      if (same == null) continue;
      final theirs = sha1.convert(f.readAsBytesSync());
      for (final r in same) {
        if (sha1.convert(files[r]!.readAsBytesSync()) == theirs) copies.add('$r = ${p.relative(f.path, from: base)}');
      }
    }
  }
  return copies;
}

/// The chunk types of a PNG.
List<String> pngChunks(Uint8List b) {
  final d = ByteData.sublistView(b);
  final out = <String>[];
  for (var i = 8; i + 8 <= b.length; i += 12 + d.getUint32(i)) {
    out.add(String.fromCharCodes(b.sublist(i + 4, i + 8)));
  }
  return out;
}

/// The PNG images inside an .ico (make_icons.py writes PNG entries).
List<Uint8List> icoPngs(Uint8List b) {
  final d = ByteData.sublistView(b);
  return [
    for (var i = 0; i < d.getUint16(4, Endian.little); i++)
      b.sublist(d.getUint32(6 + 16 * i + 12, Endian.little),
          d.getUint32(6 + 16 * i + 12, Endian.little) + d.getUint32(6 + 16 * i + 8, Endian.little)),
  ];
}

void main() {
  test('no asset or platform icon is byte-equal to a file under PCGen\'s system/ or data/', () {
    expect(copiesIn(testDataRoot(), ['system', 'data']), isEmpty);
  }, skip: noTestData);

  test("no asset or platform icon is byte-equal to an image in Java PCGen's code/src/images or code/src/resources", () {
    expect(copiesIn(javaCheckoutDir(), ['code/src/images', 'code/src/resources']), isEmpty);
  }, skip: noJavaCheckout);

  test('no logo PNG carries metadata: no text, EXIF, time or C2PA provenance chunks', () {
    const allowed = {'IHDR', 'PLTE', 'tRNS', 'IDAT', 'IEND'};
    final bad = <String>[];
    for (final folder in iconFolders) {
      for (final f in filesUnder(folder)) {
        final pngs = f.path.endsWith('.png')
            ? [f.readAsBytesSync()]
            : f.path.endsWith('.ico') ? icoPngs(f.readAsBytesSync()) : <Uint8List>[];
        for (final png in pngs) {
          final extra = pngChunks(png).where((c) => !allowed.contains(c)).toSet();
          if (extra.isNotEmpty) bad.add('${rel(f)}: ${extra.join(' ')}');
        }
      }
    }
    expect(bad, isEmpty);
  });

  test('the old logo is gone and nothing names it', () {
    expect(File('assets/images/pcgen_logo.png').existsSync(), isFalse);
    expect(File('assets/images/pcgenapp_logo.png').existsSync(), isTrue);
    final named = [
      for (final f in [File('pubspec.yaml'), ...filesUnder('lib'), ...filesUnder('test')])
        if ((f.path.endsWith('.dart') || f.path.endsWith('.yaml')) && !f.path.endsWith('fp217_logo_test.dart'))
          if (f.readAsStringSync().contains('pcgen_' 'logo')) rel(f),
    ];
    expect(named, isEmpty);
  });

  test('icons are drawn at their own sizes: the Windows .ico has 16, 20, 24, 32, 48, 64, 256', () {
    expect(icoSizes(File('windows/runner/resources/app_icon.ico').readAsBytesSync()), [16, 20, 24, 32, 48, 64, 256]);
    for (final (path, n) in [
      ('web/favicon.png', 16),
      ('macos/Runner/Assets.xcassets/AppIcon.appiconset/app_icon_1024.png', 1024),
      ('ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-83.5x83.5@2x.png', 167),
      ('android/app/src/main/res/mipmap-xxxhdpi/ic_launcher.png', 192),
      ('assets/images/pcgenapp_logo.png', 192),
    ]) {
      expect(pngSize(File(path).readAsBytesSync()), (n, n), reason: path);
    }
  });

  testWidgets('the in-app logo (shown at 64 and 28 px) is main.svg, not the full image', (tester) async {
    // main.svg's background is flat #F0DCB4; the full image's parchment is
    // textured and darker at the corner. FP-217: the first build drew it
    // from the full image because the file is 192 px.
    final rgba = await tester.runAsync(() async {
      final codec = await ui.instantiateImageCodec(File('assets/images/pcgenapp_logo.png').readAsBytesSync());
      final frame = await codec.getNextFrame();
      return (await frame.image.toByteData())!.buffer.asUint8List();
    });
    expect(rgba!.sublist(0, 3), [0xF0, 0xDC, 0xB4]);
  });

  test('the logo source says where it came from', () {
    final source = File('tool/logo/SOURCE.md').readAsStringSync();
    expect(source, contains('chosen by ratbert; no PCGen artwork'));
  });
}
