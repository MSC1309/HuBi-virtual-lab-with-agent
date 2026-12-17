"""Measure the peak of the *native modulus display* (single blue trace).

The screenshot is only used to digitise the numeric display that the official
guide tells the student to read.  No red/green phase reconstruction is done.
"""
import sys
from PIL import Image

raw, calib, wx, wy = sys.argv[1], sys.argv[2], int(sys.argv[3]), int(sys.argv[4])
im = Image.open(raw).convert("RGB")
# native_mod_peak.ps1 grabs the target window's live bounding rectangle, so
# the input is already a 996x719 window-local image.  This avoids any assumed
# virtual-desktop origin (negative or multiple monitors, DPI scaling).
if im.size != (996, 719):
    raise SystemExit("Expected a 996x719 window-local native capture, got %r" % (im.size,))
cal = []
for line in open(calib, encoding="utf-8-sig"):
    p = line.split()
    if len(p) == 2:
        cal.append((float(p[0]), float(p[1])))
cal.sort(key=lambda q: q[1])
if len(cal) < 2:
    print("NOCAL")
    raise SystemExit(0)
# Linear calibration from native axis tick centres.
n = len(cal)
mx = sum(v for v, y in cal) / n
my = sum(y for v, y in cal) / n
slope = sum((y - my) * (v - mx) for v, y in cal) / sum((y - my) ** 2 for v, y in cal)
intercept = mx - slope * my
def value(y):
    return intercept + slope * y
cols = []
for x in range(240, 984):
    ys = []
    for y in range(102, 663):
        r, g, b = im.getpixel((x, y))
        # Native modulus trace is saturated blue, with antialiased blue edges.
        if b >= 220 and b - r >= 70 and b - g >= 70:
            ys.append(y)
    if ys:
        cols.append((x, sum(ys) / len(ys), max(value(y) for y in ys)))
if len(cols) < 100:
    print("NOCURVE")
    raise SystemExit(0)
# The earliest columns carry the FID peak.  The per-column centreline is the
# amplitude; top-pixel values are retained only as a diagnostic because steep
# connecting line segments can overestimate the true sample value.
peak = max((value(y), x) for x, y, top in cols[:35])
initial = cols[:12]
print("MOD_PEAK %.4f at_x=%d  first_mean=%.3f top_peak=%.3f  cols=%d" % (
    peak[0], peak[1], initial[0][1], max(t for x, y, t in cols[:35]), len(cols)))
print("earliest " + " ".join("%d:%.2f" % (x, y) for x, y, top in initial))
