"""Locate the orange submit button in the live data window.

Uses a window-local Pillow screen grab of the supplied screen rectangle;
there is no assumption about monitor count, negative origins or DPI.
Requires Pillow.
"""
import sys
from PIL import ImageGrab

rx, ry, rw, rh = map(int, sys.argv[1:5])
im = ImageGrab.grab(bbox=(rx, ry, rx + rw, ry + rh), all_screens=True).convert("RGB")
x0 = max(0, rw - 220)
y0 = max(0, rh - 130)
xs = []
ys = []
for y in range(y0, rh):
    for x in range(x0, rw):
        r, g, b = im.getpixel((x, y))
        if r > 195 and 95 < g < 200 and b < 100:
            xs.append(x)
            ys.append(y)
if not xs:
    print("none")
else:
    print("%d,%d" % (rx + int(sum(xs) / len(xs)), ry + int(sum(ys) / len(ys))))
