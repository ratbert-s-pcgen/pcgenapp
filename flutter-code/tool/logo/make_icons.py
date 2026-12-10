# Copyright (C) 2026 William John de'Lara
#
# This library is free software; you can redistribute it and/or modify it under
# the terms of the GNU Lesser General Public License as published by the Free
# Software Foundation; either version 2.1 of the License, or (at your option)
# any later version.
#
# This library is distributed in the hope that it will be useful, but WITHOUT
# ANY WARRANTY; without even the implied warranty of MERCHANTABILITY or FITNESS
# FOR A PARTICULAR PURPOSE. See the GNU Lesser General Public License for more
# details.
#
# You should have received a copy of the GNU Lesser General Public License
# along with this library; if not, write to the Free Software Foundation, Inc.,
# 59 Temple Place, Suite 330, Boston, MA 02111-1307 USA
"""FP-217: PCGenApp's logo and every platform icon, from the masters in master/.

    python tool/logo/make_icons.py [--inkscape <inkscape.exe>] [--tiny pixel|svg] write
    python tool/logo/make_icons.py [--inkscape <inkscape.exe>] preview <sheet.png>

Run from flutter-code/. Needs Pillow, and Inkscape to rasterise the SVGs.
The outputs are committed, so a build needs neither.

Which master draws which size (see SOURCE.md):
  256 px and up   PCGenApp_icon_master.png (the full parchment image): desktop
                  and store sizes, and the 1024 store icon
  25 to 255 px    PCGenApp_icon_main.svg (die in a circle and a square): also
                  every Android launcher icon and the iOS icons up to 180 px,
                  which phones show at about 48dp
  21 to 24 px     PCGenApp_icon_tiny.svg (hexagon and front triangle)
  16 and 20 px    the hand-placed grids in tiny_pixel.py (chosen 2026-12-10);
                  --tiny svg draws them from tiny.svg instead
"""
import argparse
import io
import os
import shutil
import subprocess
import sys
import tempfile

from PIL import Image, ImageDraw

HERE = os.path.dirname(os.path.abspath(__file__))
MASTER = os.path.join(HERE, 'master')
sys.path.insert(0, HERE)
import tiny_pixel  # noqa: E402

PARCHMENT = (0xF0, 0xDC, 0xB4)  # the SVGs' background colour

# path (relative to flutter-code/) -> pixel size
SINGLE = {
    'web/favicon.png': 16,
    'web/icons/Icon-192.png': 192,
    'web/icons/Icon-512.png': 512,
    'android/app/src/main/res/mipmap-mdpi/ic_launcher.png': 48,
    'android/app/src/main/res/mipmap-hdpi/ic_launcher.png': 72,
    'android/app/src/main/res/mipmap-xhdpi/ic_launcher.png': 96,
    'android/app/src/main/res/mipmap-xxhdpi/ic_launcher.png': 144,
    'android/app/src/main/res/mipmap-xxxhdpi/ic_launcher.png': 192,
}
for n in (16, 32, 64, 128, 256, 512, 1024):
    SINGLE[f'macos/Runner/Assets.xcassets/AppIcon.appiconset/app_icon_{n}.png'] = n
IOS = 'ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-'
for pt, scales in ((20, (1, 2, 3)), (29, (1, 2, 3)), (40, (1, 2, 3)), (60, (2, 3)), (76, (1, 2)), (83.5, (2,)), (1024, (1,))):
    for s in scales:
        name = f'{pt:g}x{pt:g}@{s}x.png'
        SINGLE[IOS + name] = int(pt * s)
# Drawn at a size but shown smaller, so the tier is by the size shown: the
# in-app logo is shown at 64 and 28 logical px (about box, title bar) and
# drawn at 192 for screens up to 3x.
FIXED_TIER = {'assets/images/pcgenapp_logo.png': (192, 'main.svg')}
# web maskable icons: the platform may crop to a circle, so the die sits in
# the middle 80% on the parchment colour
MASKABLE = {'web/icons/Icon-maskable-192.png': 192, 'web/icons/Icon-maskable-512.png': 512}
ICO = ('windows/runner/resources/app_icon.ico', (16, 20, 24, 32, 48, 64, 256))


class Renderer:
    def __init__(self, inkscape, tiny):
        self.inkscape = inkscape
        self.tiny = tiny
        self.master = Image.open(os.path.join(MASTER, 'PCGenApp_icon_master.png')).convert('RGB')
        self.cache = {}

    def svg(self, name, n):
        key = (name, n)
        if key not in self.cache:
            with tempfile.TemporaryDirectory() as tmp:
                out = os.path.join(tmp, 'out.png')
                subprocess.run([self.inkscape, os.path.join(MASTER, name), '--export-type=png',
                                f'--export-filename={out}', '-w', str(n), '-h', str(n)],
                               check=True, capture_output=True)
                self.cache[key] = Image.open(out).convert('RGB')
        return self.cache[key]

    def tier(self, n):
        if n >= 256:
            return 'master'
        if n >= 25:
            return 'main.svg'
        return 'tiny.svg' if self.tiny == 'svg' or n not in tiny_pixel.SIZES else 'pixel'

    def draw(self, n, tier=None):
        tier = tier or self.tier(n)
        if tier == 'master':
            return self.master.resize((n, n), Image.LANCZOS)
        if tier == 'main.svg':
            return self.svg('PCGenApp_icon_main.svg', n)
        if tier == 'pixel':
            return tiny_pixel.tiny(n).convert('RGB')
        return self.svg('PCGenApp_icon_tiny.svg', n)

    def maskable(self, n):
        im = Image.new('RGB', (n, n), PARCHMENT)
        inner = round(n * 0.8)
        im.paste(self.draw(inner), ((n - inner) // 2, (n - inner) // 2))
        return im


def png_bytes(im):
    b = io.BytesIO()
    im.save(b, 'PNG', optimize=True)
    return b.getvalue()


def ico_bytes(images):
    # an .ico of PNG entries (Windows Vista and later), each drawn at its size
    head = bytearray(b'\0\0\1\0' + len(images).to_bytes(2, 'little'))
    data = bytearray()
    offset = 6 + 16 * len(images)
    for im in images:
        png = png_bytes(im)
        w, h = im.size
        head += bytes([w % 256, h % 256, 0, 0]) + (1).to_bytes(2, 'little') + (32).to_bytes(2, 'little')
        head += len(png).to_bytes(4, 'little') + (offset + len(data)).to_bytes(4, 'little')
        data += png
    return bytes(head + data)


def write(r):
    for path, n in SINGLE.items():
        _put(path, png_bytes(r.draw(n)))
    for path, n in MASKABLE.items():
        _put(path, png_bytes(r.maskable(n)))
    for path, (n, tier) in FIXED_TIER.items():
        _put(path, png_bytes(r.draw(n, tier)))
    path, sizes = ICO
    _put(path, ico_bytes([r.draw(n).convert('RGBA') for n in sizes]))
    print(f'{len(SINGLE) + len(MASKABLE) + len(FIXED_TIER) + 1} files written')


def _put(path, data):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, 'wb') as f:
        f.write(data)


def preview(r, out):
    sizes = [256, 128, 64, 48, 40, 32, 24, 20, 16]
    gap = 20
    width = max(sum(sizes) + gap * (len(sizes) + 1), 1500)
    sheet = Image.new('RGB', (width, 1110), (255, 255, 255))
    d = ImageDraw.Draw(sheet)
    d.text((10, 6), 'PCGenApp icon tiers: master PNG 256+, main.svg 25-255, tiny.svg 21-24, hand pixels 16 and 20. 1:1 on white and on a dark taskbar.', fill=(0, 0, 0))
    d.rectangle([0, 330, width, 610], fill=(32, 32, 32))
    x = gap
    for n in sizes:
        im = r.draw(n)
        d.text((x, 310 - n - 30), f'{n}px', fill=(0, 0, 0))
        d.text((x, 310 - n - 16), r.tier(n), fill=(90, 90, 90))
        sheet.paste(im, (x, 310 - n))
        sheet.paste(im, (x, 590 - n))
        x += n + gap
    d.text((10, 626), 'Small sizes enlarged (each pixel shown): tiny.svg against the hand-placed fallback, and main.svg at 32.', fill=(0, 0, 0))
    x, y = gap, 650
    for n, tier, k in ((16, 'tiny.svg', 12), (16, 'pixel', 12), (20, 'tiny.svg', 10), (20, 'pixel', 10),
                       (24, 'tiny.svg', 8), (32, 'main.svg', 6)):
        d.text((x, y), f'{n}px {tier} x{k}', fill=(0, 0, 0))
        sheet.paste(r.draw(n, tier).resize((n * k, n * k), Image.NEAREST), (x, y + 16))
        x += n * k + gap
    sheet = sheet.crop((0, 0, width, 1070))
    sheet.save(out)
    print('preview', out)


def main():
    a = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    a.add_argument('--inkscape', default=shutil.which('inkscape')
                   or os.path.join(os.environ.get('ProgramFiles', ''), 'Inkscape', 'bin', 'inkscape.exe'))
    a.add_argument('--tiny', choices=('pixel', 'svg'), default='pixel')
    a.add_argument('command', choices=('write', 'preview'))
    a.add_argument('out', nargs='?')
    args = a.parse_args()
    if os.path.basename(os.getcwd()) != 'flutter-code' or not os.path.isfile('pubspec.yaml'):
        sys.exit('run make_icons.py from flutter-code/: it writes paths relative to it')
    if not os.path.exists(args.inkscape):
        sys.exit(f'Inkscape not found: {args.inkscape} (give --inkscape)')
    r = Renderer(args.inkscape, args.tiny)
    if args.command == 'write':
        write(r)
    else:
        preview(r, args.out or 'logo-preview.png')


if __name__ == '__main__':
    main()
