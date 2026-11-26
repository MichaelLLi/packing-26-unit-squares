"""Build the nine-tilt and seven-tilt packings exactly, verify them, cross-check against the
coordinates read by hand from the catalogue SVG text, and write the coordinates files."""
import json
import sys
import itertools
from fractions import Fraction as F

from sq26lib import (Q2, U, SQ2, HALF, ONE, ZERO, INV_SQ2, Square, aligned, nine_tilt, seven_tilt,
                     reorder_nine_like_seven, check_packing)

out_lines = []


def say(*a):
    s = " ".join(str(x) for x in a)
    print(s)
    out_lines.append(s)


def svg_reference(name):
    """Squares transcribed from the SVG text of the catalogue files (my own reading of the
    path data and transforms).  Returned as a set of (cx, cy, tilted) with exact entries."""
    s = U
    mid = (s - 1) / 2
    al = []

    def L(x0, y0, sx, sy):
        # 'side1' staircase: unit cells (0,0), (1,0), (0,1), mapped by x -> x0 + sx*x etc.
        cells = [(0, 0), (1, 0), (0, 1)]
        for (i, j) in cells:
            xa = x0 + sx * i
            xb = x0 + sx * (i + 1)
            ya = y0 + sy * j
            yb = y0 + sy * (j + 1)
            al.append(((xa + xb) / 2, (ya + yb) / 2))

    def rect(xa, xb, ya, yb):
        al.append(((Q2.of(xa) + xb) / 2, (Q2.of(ya) + yb) / 2))

    tilt_cells = None
    if name == "square-26":
        L(Q2(0), Q2(0), 1, 1)                 # side1
        L(s - 1, Q2(0), -1, 1)                # mirrored, translated by 1
        rect(s - 1, s, 0, 1); rect(s - 1, s, 1, 2)
        L(s - 1, s, -1, -1)                   # rotated half turn, translated by 1
        rect(s - 1, s, s - 1, s); rect(s - 1, s, s - 2, s - 1); rect(s - 1, s, s - 3, s - 2)
        L(Q2(0), s, 1, -1)
        tilt_cells = [(i, j) for i in range(3) for j in range(3)]
    elif name in ("square-26b", "square-26c"):
        L(Q2(0), Q2(0), 1, 1)
        L(s - 1, Q2(0), -1, 1)
        rect(s - 1, s, 0, 1); rect(s - 1, s, 1, 2)
        L(Q2(0), s, 1, -1)
        L(s - 1, s, -1, -1)
        rect(s - 1, s, s - 1, s); rect(s - 1, s, s - 2, s - 1)
        if name == "square-26b":
            rect(s - 1, s, mid, mid + 1)
            tilt_cells = [(i, j) for i in range(3) for j in range(3)]
        else:
            rect(0, 1, mid, mid + 1)
            rect(s - 2, s - 1, mid, mid + 1); rect(s - 1, s, mid, mid + 1)
            # path M0,0 H2 V1 H3 V3 H1 V2 H0 Z in the 3x3 cell grid
            tilt_cells = [(0, 0), (1, 0), (0, 1), (1, 1), (2, 1), (1, 2), (2, 2)]
    ref = set()
    for (cx, cy) in al:
        ref.add((cx, cy, False))
    # transform: centre ((s-1)/2, s/2), rotate(45), local centre (1.5, 1.5)
    for (i, j) in tilt_cells:
        lx = Q2(F(2 * i + 1, 2)) - F(3, 2)
        ly = Q2(F(2 * j + 1, 2)) - F(3, 2)
        gx = (s - 1) / 2 + (lx - ly) * INV_SQ2
        gy = s / 2 + (lx + ly) * INV_SQ2
        ref.add((gx, gy, True))
    return ref


def as_set(sqs):
    return set((sq.cx, sq.cy, sq.tilted()) for sq in sqs)


def write_coords(name, sqs, descr):
    rows = []
    for i, sq in enumerate(sqs):
        rows.append(dict(index=i, tag=sq.tag, angle_deg=45 if sq.tilted() else 0,
                         cx_exact=repr(sq.cx), cy_exact=repr(sq.cy),
                         cx_a=str(sq.cx.a), cx_b=str(sq.cx.b), cy_a=str(sq.cy.a), cy_b=str(sq.cy.b),
                         cx=sq.cx.dec(30), cy=sq.cy.dec(30)))
    doc = dict(name=name, description=descr, side_exact="(7+3*sqrt2)/2", side=U.dec(30),
               note="centre = a + b*sqrt2 with rational a, b; angle is the rotation of the unit square; unit squares are closed",
               squares=rows)
    with open("coords_%s.json" % name, "w") as f:
        json.dump(doc, f, indent=1)
    with open("coords_%s.txt" % name, "w") as f:
        f.write("# %s: %s\n" % (name, descr))
        f.write("# side U = (7+3*sqrt2)/2 = %s\n" % U.dec(30))
        f.write("# idx tag angle_deg  cx_exact  cy_exact  cx_30digits  cy_30digits\n")
        for r in rows:
            f.write("%2d %-10s %2d  %-18s %-18s %s %s\n" % (r["index"], r["tag"], r["angle_deg"], r["cx_exact"],
                                                           r["cy_exact"], r["cx"], r["cy"]))


say("U = (7+3*sqrt2)/2 =", U.dec(30))
assert ((2 * U - 7) * (2 * U - 7)) == Q2(18)
results = {}
for name, sqs, ref, descr in [
    ("nine_tilt_sym", reorder_nine_like_seven(nine_tilt("sym")), "square-26b",
     "nine tilted squares; column squares at y = 0, 1, (U-1)/2, U-2, U-1"),
    ("nine_tilt_split", reorder_nine_like_seven(nine_tilt("split")), "square-26",
     "nine tilted squares; column squares at y = 0, 1, U-3, U-2, U-1"),
    ("nine_tilt_stack", reorder_nine_like_seven(nine_tilt("stack")), None,
     "nine tilted squares; column squares stacked at y = 0, 1, 2, 3, 4"),
    ("seven_tilt", seven_tilt(), "square-26c",
     "seven tilted squares; the two side corners of the block replaced by aligned squares"),
]:
    res = check_packing(sqs)
    nt = sum(1 for sq in sqs if sq.tilted())
    say("\n== %s: %d squares, %d tilted, %d aligned" % (name, len(sqs), nt, len(sqs) - nt))
    say("   wall conditions checked: %d, violated: %d, smallest slack: %s" % (res["n_wall"], len(res["wall_bad"]), res["wall_min"]))
    say("   pairs checked: %d, overlapping: %d, smallest separation: %s, pairs with zero gap: %d"
        % (res["n_pair"], len(res["pair_bad"]), res["pair_min"], len(res["zero_pairs"])))
    say("   exact verdict:", "VALID packing in [0,U]^2" if res["ok"] else "INVALID")
    if ref:
        R = svg_reference(ref)
        same = (as_set(sqs) == R)
        say("   cross-check against catalogue file %s.svg (26 centres and orientations): %s" % (ref, "identical" if same else "DIFFERENT"))
        assert same
    assert res["ok"]
    write_coords(name, sqs, descr)
    results[name] = dict(ok=res["ok"], n_wall=res["n_wall"], n_pair=res["n_pair"], zero_pairs=len(res["zero_pairs"]), tilted=nt)

with open("out_01_build_verify.txt", "w") as f:
    f.write("\n".join(out_lines) + "\n")
