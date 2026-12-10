# PCGenApp logo: source

Made for PCGenApp with ChatGPT image generation, 2026-12-10, chosen by ratbert; no PCGen artwork.

The logo was drawn with ChatGPT from a design chosen by ratbert.

**Licence.** The logo (the masters here and every image drawn from them) is under the same
licence as the code: the GNU Lesser General Public License 2.1, or (at your option) any
later version.

**Metadata.** The master PNG had its C2PA provenance chunk (`caBX`) removed; no logo PNG
keeps text, EXIF or provenance chunks (`test/fp217_logo_test.dart` checks).

| File | What | Used for |
|---|---|---|
| `master/PCGenApp_icon_master.png` | the full parchment image, 1254 x 1254 | 256 px and up (desktop and store sizes, the 1024 store icon) |
| `master/PCGenApp_icon_main.svg` | the die in a circle and a square | 25 to 255 px (also every Android launcher icon and iOS icons up to 180 px) |
| `master/PCGenApp_icon_tiny.svg` | the die's hexagon and front triangle | 21 to 24 px |
| `tiny_pixel.py` | the same at 16 and 20 px, placed pixel by pixel | 16 and 20 px (`--tiny svg` uses tiny.svg there instead) |

`make_icons.py write` (run from `flutter-code/`, with Pillow and Inkscape) draws every
platform icon and the in-app logo from these; `make_icons.py preview <file.png>` draws a
sheet of every size. The outputs are committed, so a build needs neither tool.

The committed images were made with Pillow 12.3.0 and Inkscape 1.4.2 (f4327f4, 2025-05-13).
