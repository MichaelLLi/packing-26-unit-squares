"""Final per-class table and summary of agent g1 (floating point).

Usage: python final_table.py lib.pkl out_prefix [a2_seed_file]
Reads the per-class library, the run files listed in MANIFEST (effort per class and smallest penalty score),
the census and c1's sampled exclusion records.  Writes out_prefix_per_class.csv and out_prefix_below_5.64.csv
and prints the summary used in RESULTS.md.

Columns of the per-class table:
  best_side          smallest side of a stored configuration of the class
  accuracy           "polished": augmented-Lagrangian polish, overlap, wall and class violations below 1e-9;
                     "penalty": penalty result only (side = S + 6 * largest violation at penalty 1e4), not a
                     verified packing; used only above 5.68
  min_penalty_score  smallest penalty score over all starts of all runs (not necessarily reachable by a packing)
  single_descents, chains_from_marks, chains_from_library, propagation_polished, chain_rounds  effort in the class
"""
import csv
import glob
import os
import sys
from collections import Counter, defaultdict

import g1lib as G
from table import bin_of, c1_levels, c1_records

HERE = os.path.dirname(os.path.abspath(__file__))
# (glob relative to this folder, kind, rounds per start)
MANIFEST = [
    ("grid/runs/s1_*.res", "single", 0),
    ("runs/ctrl_single.res", "single", 0),
    ("runs/m1a.res", "marks_chain", 150),
    ("runs/m1b.res", "marks_chain", 150),
    ("runs/ctrl_chainA.res", "marks_chain", 30),
    ("runs/ctrl_chainB.res", "marks_chain", 100),
    ("runs/ctrl_chainC.res", "marks_chain", 60),
    ("runs/ctrl_chainD.res", "marks_chain", 150),
    ("runs/ctrl_chainE.res", "marks_chain", 250),
    ("runs/ctrl_chainG.res", "marks_chain", 150),
    ("runs/ctrl_chainF.res", "seeded_chain", 150),
    ("grid/runs/c1_*.res", "seeded_chain", 150),
    ("grid/runs/h1s_*.res", "seeded_chain", 300),
    ("grid/runs/h1m_*.res", "marks_chain", 150),
    ("grid/runs/h2s_*.res", "seeded_chain", 600),
    ("grid/runs/h2m_*.res", "marks_chain", 150),
    ("grid/runs/h3s_*.res", "seeded_chain", 2000),
    ("grid/runs/h3m_*.res", "marks_chain", 150),
    ("runs/c1cand_A.res", "seeded_single", 0),
    ("runs/c1cand_B.res", "seeded_single", 0),
    ("runs/c1cand_C.res", "seeded_chain", 150),
    ("runs/open53_m.res", "marks_chain", 150),
    ("runs/open53_s.res", "seeded_chain", 600),
    ("grid/pool/p*_r*_*.res", "propagation_polished", 0),
    ("grid/runs/fin_*.res", "final_polish", 0),
]


def main():
    libf, outp = sys.argv[1:3]
    a2f = sys.argv[3] if len(sys.argv) > 3 else None
    cls, idx = G.load_classes(os.path.join(HERE, "inputs", "classes_master.txt"))
    lib = G.Library.load(libf)
    ctrl = set(int(l.split()[0]) for l in open(os.path.join(HERE, "inputs", "control39.txt")) if l.strip())
    r561, r562 = c1_records("m561"), c1_records("m562")
    a2 = {}
    if a2f:
        for line in open(a2f):
            p = line.split()
            if len(p) == 8:
                a2[int(p[0])] = float(p[2])
    eff = defaultdict(Counter)
    rounds = Counter()
    nres = Counter()
    minscore = {}
    below = []
    smallest = []
    for pat, kind, rds in MANIFEST:
        for fn in sorted(glob.glob(os.path.join(HERE, pat))):
            for d in G.read_res(fn):
                c = d["cid"]
                eff[c][kind] += 1
                rounds[c] += rds
                nres[kind] += 1
                if d["score"] < minscore.get(c, 99.0):
                    minscore[c] = d["score"]
                if d["pol"] == 1 and "S" in d and d["viol"] < 1e-9 and d["vc"] < 1e-9:
                    smallest.append((d["S"], d["viol"], c, os.path.basename(fn)))
                    if d["S"] < G.U - 1e-9:
                        below.append((d["S"], d["viol"], d["vc"], c, os.path.basename(fn)))
    bins = Counter()
    rows = []
    for cid, un in enumerate(cls):
        e = lib.best.get(cid)
        b = bin_of(e[0]) if e else "none"
        bins[b] += 1
        acc = ("penalty" if e[2].endswith("|pen") else "polished") if e else ""
        ef = eff[cid]
        rows.append([cid, *un, f"{e[0]:.12f}" if e else "", f"{e[0] - G.U:+.3e}" if e else "", acc, e[2].replace("|pen", "") if e else "", b,
                     f"{minscore[cid]:.6f}" if cid in minscore else "",
                     ef["single"], ef["marks_chain"], ef["seeded_chain"] + ef["seeded_single"], ef["propagation_polished"], rounds[cid],
                     int(cid in ctrl), f"{a2[cid]:.9f}" if cid in a2 else "",
                     {True: "closed", False: "open"}.get(r561.get(un), ""), {True: "closed", False: "open"}.get(r562.get(un), "")])
    head = ["class_id", "u1", "u2", "u3", "u4", "best_side", "side_minus_U", "accuracy", "source", "bin", "min_penalty_score",
            "single_descents", "chains_from_marks", "chains_from_library", "propagation_polished", "chain_rounds",
            "census39", "a2_min_side", "c1_board_561_100", "c1_board_281_50"]
    with open(outp + "_per_class.csv", "w", newline="") as f:
        w = csv.writer(f)
        w.writerow(head)
        w.writerows(rows)
    low = sorted((r for r in rows if r[5] and float(r[5]) < 5.64), key=lambda r: float(r[5]))
    with open(outp + "_below_5.64.csv", "w", newline="") as f:
        w = csv.writer(f)
        w.writerow(head)
        w.writerows(low)
    print("runs counted:", dict(nres))
    print("classes", len(cls), "bins", {k: bins.get(k, 0) for k in ("below U", "at U", "(U, 5.63]", "(5.63, 5.66]", "above 5.66", "none")})
    print("accuracy:", dict(Counter(r[7] for r in rows)))
    print("classes with no start counted:", sum(1 for r in rows if r[11] + r[12] + r[13] == 0))
    print("classes below 5.64:", len(low))
    vals = Counter(round(float(r[5]), 6) for r in low)
    print("distinct sides below 5.64 (side: classes):", sorted(vals.items()))
    print("polished rows with side below U - 1e-9 and violations below 1e-9:", len(below))
    for b in sorted(below)[:10]:
        print("   ", b)
    smallest.sort()
    print("converged polished rows:", len(smallest), "within 1e-6 of U:", sum(1 for s in smallest if abs(s[0] - G.U) < 1e-6),
          "smallest S-U: %.3e" % (smallest[0][0] - G.U), "file", smallest[0][3], "class", cls[smallest[0][2]])
    print("census classes at U:", sum(1 for c in ctrl if c in lib.best and lib.best[c][0] < G.U + 1e-6), "of", len(ctrl))
    atU = [cid for cid, e in lib.best.items() if e[0] < G.U + 1e-6]
    print("at-U classes not in the census:", sorted(cls[c] for c in atU if c not in ctrl))
    for name, rec, board in (("561/100", r561, 5.61), ("281/50", r562, 5.62)):
        op = sorted(un for un, closed in rec.items() if not closed)
        print(f"c1 board {name}: sampled {len(rec)}, open {len(op)}:", [(un, round(lib.best[idx[un]][0], 9)) for un in op if idx[un] in lib.best])
        print("   closed classes with a found side at or below the board:",
              [(un, lib.best[idx[un]][0]) for un, closed in rec.items() if closed and idx[un] in lib.best and lib.best[idx[un]][0] <= board])
    for name, pre in (("561/100", "m561"), ("281/50", "m562")):
        lv = c1_levels(pre)
        by = defaultdict(list)
        for un, level in lv.items():
            if idx[un] in lib.best:
                by["open" if level is None else f"level {level}"].append(lib.best[idx[un]][0])
        print(f"c1 board {name}: my best side by the level at which c1 closed the class:",
              {k: (len(v), "min %.5f" % min(v), "median %.5f" % sorted(v)[len(v) // 2], "max %.5f" % max(v)) for k, v in sorted(by.items())})
    # effort by bin
    for b in ("at U", "(U, 5.63]", "(5.63, 5.66]", "above 5.66", "none"):
        sel = [r for r in rows if r[9] == b]
        if sel:
            n = len(sel)
            print(f"effort in bin {b}: classes {n}; single descents mean {sum(r[11] for r in sel) / n:.1f} min {min(r[11] for r in sel)}; "
                  f"chains from marks mean {sum(r[12] for r in sel) / n:.1f} min {min(r[12] for r in sel)}; "
                  f"chains from library mean {sum(r[13] for r in sel) / n:.1f} min {min(r[13] for r in sel)}; mean chain rounds {sum(r[15] for r in sel) / n:.0f}")
    if a2:
        oth = [(cid, Sa) for cid, Sa in a2.items() if Sa >= G.U + 1e-6]
        red = [(cid, Sa) for cid, Sa in oth if cid in lib.best and lib.best[cid][0] <= Sa + 1e-6]
        eq = [(cid, Sa) for cid, Sa in red if abs(lib.best[cid][0] - Sa) <= 1e-6]
        print(f"a2 classes above U: {len(oth)}; my side not larger: {len(red)} (equal within 1e-6: {len(eq)}); missed: {len(oth) - len(red)}")
        print("   missed:", sorted((cls[cid], round(Sa, 6), round(lib.best[cid][0], 6) if cid in lib.best else None) for cid, Sa in oth if (cid, Sa) not in red))
    # the coordinator's lists of classes open at L0 (master set)
    import json
    for fn in sorted(glob.glob(os.path.join(HERE, "..", "coordinator", "open_L0_*.json"))):
        d = json.load(open(fn))
        ops = sorted(set(G.canon(o["U"]) for o in d["open"]))
        sides = [(lib.best[idx[u]][0] if idx[u] in lib.best else None, u) for u in ops]
        have = sorted(s for s, u in sides if s is not None)
        print(os.path.basename(fn), "open classes", len(ops), "with a stored configuration", len(have),
              "smallest side %.6f largest %.6f" % (have[0], have[-1]) if have else "", "at U:", sum(1 for s in have if s < G.U + 1e-6),
              "at or below L0 = 5.6214:", sum(1 for s in have if s <= 5.6214), "without configuration:", [u for s, u in sides if s is None])
        with open(outp + "_" + os.path.basename(fn).replace(".json", ".csv"), "w", newline="") as f:
            w = csv.writer(f)
            w.writerow(head)
            w.writerows(sorted((rows[idx[u]] for u in ops), key=lambda r: float(r[5]) if r[5] else 99))


if __name__ == "__main__":
    main()
