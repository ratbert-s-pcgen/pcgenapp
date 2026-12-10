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
"""FP-217: the 16 and 20 px icons placed pixel by pixel, chosen over
tiny.svg at those sizes (make_icons.py --tiny svg draws them from it).

They keep only the d20's hexagon and its front triangle: '#' is ink, '.' is
parchment, in the SVGs' colours.
"""
from PIL import Image

PARCHMENT = (0xF0, 0xDC, 0xB4)  # the SVGs' colours
INK = (0x24, 0x13, 0x0A)
SIZES = (16, 20)

TINY = {
    16: """
................
.......##.......
.....##..##.....
...##......##...
.##..........##.
.#.....##.....#.
.#....#..#....#.
.#....#..#....#.
.#...#....#...#.
.#...#....#...#.
.#..########..#.
.##..........##.
...##......##...
.....##..##.....
.......##.......
................
""",
    20: """
....................
.........##.........
.......##..##.......
.....##......##.....
...##..........##...
.##..............##.
.#.......##.......#.
.#.......##.......#.
.#......#..#......#.
.#......#..#......#.
.#.....#....#.....#.
.#.....#....#.....#.
.#....#......#....#.
.#....########....#.
.##..............##.
...##..........##...
.....##......##.....
.......##..##.......
.........##.........
....................
""",
}


def tiny(size):
    rows = TINY[size].strip().split('\n')
    assert len(rows) == size and all(len(r) == size for r in rows), f'{size}: grid is not {size}x{size}'
    im = Image.new('RGBA', (size, size))
    for y, row in enumerate(rows):
        for x, ch in enumerate(row):
            im.putpixel((x, y), (INK if ch == '#' else PARCHMENT) + (255,))
    return im
