"""Regenerate class_table.csv, the folder best/ and final_library.pkl from everything that has finished (agent g1).

Run from this folder:   python make_class_table.py
It merges the per-class libraries copied from the cluster (grid/*.pkl) with all runs (grid/runs/*.res + .cfg and
runs/*.res + .cfg), counts the starts per class from the run files, computes the family deviation of the
classes of small side (family.py, which calls reviewer d1's census routine) and writes
  class_table.csv   one row per class of the master mark set (13,755 rows)
  best/class_u1_u2_u3_u4.txt   for every class with smallest side below 5.64: line 1 = side, then 26 lines "x y theta"
Columns of class_table.csv (the first eleven are unchanged from the version of 09:10):
  class_id, u1..u4   unassigned marks in the engine order (increasing (y, x)), canonical under the half turn
  starts             single descents + chains + descents from given configurations in this class
  chains             chains among them (from the marks or from the stored configuration)
  smallest_side      smallest side found (floating point); for a class without stored configuration the smallest
                     penalty score of any start
  converged          yes: polished, overlap, wall and class violations below 1e-9; no: penalty result (about 1e-3)
  side_U_family      yes: converged and side within 1e-6 of U (the known side-U packings); no otherwise
  source             run that produced the stored configuration
  single_descents, chains_from_marks, chains_from_library, chain_rounds, polish_only_starts   the effort in the class
  smallest_converged_side   smallest side among the converged configurations of the class (empty if none)
  family_deviation   for classes with smallest side below 5.66: largest deviation of the 15 core squares from the
                     known side-U family (d1's r_free: centre coordinates and angle, slides free); empty above 5.66
  arrangement        "family; ..." if the deviation is at most 0.035, with the pattern (tilted squares, symmetry,
                     slides); "different; ..." otherwise, with the tilt angles; then the number of squares whose own
                     mark is tied with an unassigned mark (0 means that no class condition is active)
Propagation steps are not counted in "starts" (they were recorded only when polished).
To add later results: copy new libraries into grid/, new .res/.cfg files into grid/runs/ or runs/, run again.
"""
import csv
import glob
import os
import time

import numpy as np

import g1lib as G

HERE = os.path.dirname(os.path.abspath(__file__))
# file-name prefix -> (kind, rounds per start); the first matching prefix is used
KINDS = [
    ("s1_", "single", 0), ("ctrl_single", "single", 0),
    ("m1a", "marks", 150), ("m1b", "marks", 150), ("m2_", "marks", 150),
    ("h1m", "marks", 150), ("h2m", "marks", 150), ("h3m", "marks", 150), ("open53_m", "marks", 150), ("xlow_m", "marks", 150),
    ("ctrl_chainA", "marks", 30), ("ctrl_chainB", "marks", 100), ("ctrl_chainC", "marks", 60),
    ("ctrl_chainD", "marks", 150), ("ctrl_chainE", "marks", 250), ("ctrl_chainG", "marks", 150),
    ("ctrl_chainF", "library", 150), ("c1_", "library", 150), ("h1s", "library", 300), ("h2s", "library", 600),
    ("h3s", "library", 1000), ("open53_s", "library", 600), ("c1cand_C", "library", 150),
    ("c1cand_A", "given", 0), ("c1cand_B", "given", 0),
    ("fin", "polish", 0), ("lp", "polish", 0),
]


def kind_of(base):
    for pre, kind, rds in KINDS:
        if base.startswith(pre):
            return kind, rds
    return None, 0


def read_res(path):
    for line in open(path, errors="replace"):
        p = line.split()
        if len(p) < 5:
            continue
        try:
            d = {"cid": int(p[0]), "k": int(p[1]), "kind": int(p[2]), "score": float(p[3]), "pol": int(p[4])}
            if d["pol"] and len(p) >= 14:
                d.update(S=float(p[5]), viol=float(p[6]), vc=float(p[7]), actual=tuple(map(int, p[8:12])),
                         excess=float(p[12]), ntilt=int(p[13]))
        except ValueError:
            continue
        yield d


_orig_read_cfg = G.read_cfg


def read_cfg(path, n=26):
    blocks = list(_orig_read_cfg(path, n))
    if blocks and time.time() - os.path.getmtime(path) < 300:
        blocks = blocks[:-1]          # a file still being written: the last block may be cut
    return iter(blocks)


G.read_res = read_res
G.read_cfg = read_cfg


def merge_run(prefix, lib, libc, tol=1e-9):
    """Offer the configurations of one run to the library of all results and to the library of converged results."""
    if not (os.path.exists(prefix + ".res") and os.path.exists(prefix + ".cfg")):
        return
    ok = {}
    for d in read_res(prefix + ".res"):
        if "S" not in d:
            continue
        if d["pol"] == 1 and d["viol"] < tol and d["vc"] < tol:
            ok[(d["cid"], d["k"])] = ""
        elif d["pol"] == 2:
            ok[(d["cid"], d["k"])] = "|pen"
    src = os.path.basename(prefix)
    for cid, k, S, viol, un, cfg in read_cfg(prefix + ".cfg"):
        flag = ok.get((cid, k))
        if flag is None:
            continue
        lib.offer(cid, S, cfg, src + flag)
        if flag == "":
            libc.offer(cid, S, cfg, src)


def count_ties(cfg, S, un, marks, L0, tol=1e-7):
    """Number of squares whose own mark is tied with an unassigned mark (active class condition)."""
    import math
    sh = 0.5 * (S - L0)
    own = [m for m in range(len(marks)) if m not in un]
    k = 0
    for i, (x, y, t) in enumerate(cfg):
        c, s = math.cos(t), math.sin(t)

        def nrm(m):
            dx, dy = marks[m][0] + sh - x, marks[m][1] + sh - y
            return max(abs(c * dx + s * dy), abs(-s * dx + c * dy))
        no = nrm(own[i])
        if no > 0.5 - tol or any(nrm(u) < no + tol for u in un):
            k += 1
    return k


def main():
    os.chdir(HERE)
    cls, idx = G.load_classes("inputs/classes_master.txt")
    L0m, marksm = G.load_marks("inputs/marks_master.txt")
    lib, libc = G.Library(), G.Library()
    for pk in sorted(glob.glob("grid/*.pkl")):
        try:
            other = G.Library.load(pk)
        except Exception as e:      # a library copied while it was being written
            print("skipped", pk, e)
            continue
        for cid, (S, cfg, src) in other.best.items():
            lib.offer(cid, S, cfg, src)
            if not src.endswith("|pen"):
                libc.offer(cid, S, cfg, src)
    eff = {}
    minscore = {}
    files = sorted(glob.glob("grid/runs/*.res")) + sorted(glob.glob("runs/*.res"))
    used = []
    for fn in files:
        base = os.path.basename(fn)
        kind, rds = kind_of(base)
        if kind is None:
            continue
        used.append(base)
        for d in read_res(fn):
            c = d["cid"]
            if c >= len(cls):
                continue
            e = eff.setdefault(c, {"single": 0, "marks": 0, "library": 0, "given": 0, "polish": 0, "rounds": 0})
            e[kind] += 1
            e["rounds"] += rds
            if kind != "polish" and d["score"] < minscore.get(c, 99.0):
                minscore[c] = d["score"]
        merge_run(fn[:-4], lib, libc)
    # second control: a2's configuration of each a2 class above U, descended under the class conditions (runs/a2inj),
    # compared with the library of my own runs before these configurations are merged
    if os.path.exists("runs/a2inj.res"):
        ref = {d["cid"]: (d["S"], d["viol"] < 1e-9 and d["vc"] < 1e-9) for d in read_res("runs/a2inj.res") if "S" in d}
        a2side = {}
        for line in open("runs/a2_master.seed"):
            p = line.split()
            if len(p) == 8:
                a2side[int(p[0])] = float(p[2])
        sel = [c for c in ref if a2side.get(c, 0) > G.U + 1e-6]
        smaller = [c for c in sel if c in lib.best and lib.best[c][0] < ref[c][0] - 1e-6]
        equal = [c for c in sel if c in lib.best and abs(lib.best[c][0] - ref[c][0]) <= 1e-6]
        larger = [c for c in sel if c not in lib.best or lib.best[c][0] > ref[c][0] + 1e-6]
        feas = [c for c in sel if ref[c][1] and abs(ref[c][0] - a2side[c]) < 1e-6]
        print(f"second control: a2 classes above U {len(sel)}; a2 configuration satisfies the class conditions unchanged in {len(feas)}; "
              f"my side smaller {len(smaller)}, equal {len(equal)}, larger {len(larger)}:",
              [(cls[c], round(ref[c][0], 6), round(lib.best[c][0], 6) if c in lib.best else None, "ref converged" if ref[c][1] else "ref not converged") for c in larger])
    merge_run("runs/a2inj", lib, libc)
    lib.save("final_library.pkl")
    libc.save("final_library_converged.pkl")
    # family deviation of the classes of small side
    import family
    fam = {}
    for cid, (S, cfg, src) in lib.best.items():
        if S < 5.66:
            e = libc.best.get(cid)
            use = e if (e and e[0] <= S + 1e-9) else (S, cfg, src)
            dev, label = family.describe(np.array(use[1], dtype=float), use[0])
            fam[cid] = (dev, label + f"; squares with a tie between marks {count_ties(use[1], use[0], cls[cid], marksm, L0m)}")
    os.makedirs("best", exist_ok=True)
    bins = {"at U": 0, "(U, 5.63]": 0, "(5.63, 5.66]": 0, "above 5.66": 0, "below U - 1e-6": 0}
    nconv = nbest = nconv_any = 0
    zero = {"single": 0, "marks": 0, "library": 0, "given": 0, "polish": 0, "rounds": 0}
    with open("class_table.csv", "w", newline="") as f:
        w = csv.writer(f)
        w.writerow(["class_id", "u1", "u2", "u3", "u4", "starts", "chains", "smallest_side", "converged", "side_U_family", "source",
                    "single_descents", "chains_from_marks", "chains_from_library", "chain_rounds", "polish_only_starts",
                    "smallest_converged_side", "family_deviation", "arrangement"])
        for cid, un in enumerate(cls):
            e = lib.best.get(cid)
            ec = libc.best.get(cid)
            if e:
                S, cfg, src = e
                conv = not src.endswith("|pen")
                if not conv and ec and ec[0] <= S + 2e-3:      # the polished version of a penalty result (penalty accuracy about 1e-3)
                    S, cfg, src, conv = ec[0], ec[1], ec[2], True
            else:
                S, cfg, src, conv = minscore.get(cid, float("nan")), None, "penalty score only", False
            isfam = conv and abs(S - G.U) < 1e-6
            nconv += conv
            nconv_any += ec is not None
            b = "below U - 1e-6" if S < G.U - 1e-6 else "at U" if S < G.U + 1e-6 else "(U, 5.63]" if S <= 5.63 else "(5.63, 5.66]" if S <= 5.66 else "above 5.66"
            bins[b] += 1
            ef = eff.get(cid, zero)
            starts = ef["single"] + ef["marks"] + ef["library"] + ef["given"]
            fd = fam.get(cid)
            w.writerow([cid, *un, starts, ef["marks"] + ef["library"], f"{S:.12f}", "yes" if conv else "no", "yes" if isfam else "no",
                        src.replace("|pen", ""), ef["single"], ef["marks"], ef["library"], ef["rounds"], ef["polish"],
                        f"{ec[0]:.12f}" if ec else "", f"{fd[0]:.3e}" if fd else "", fd[1] if fd else ""])
            if cfg is not None and S < 5.64:
                nbest += 1
                with open(os.path.join("best", "class_" + "_".join(map(str, un)) + ".txt"), "w", newline=chr(10)) as g:
                    g.write(f"{S!r}\n")
                    for x, y, t in cfg:
                        g.write(f"{x!r} {y!r} {t!r}\n")
    # the classes below 5.64, sorted by side, as a separate file with the same columns
    with open("class_table.csv") as f:
        allrows = list(csv.reader(f))
    low = sorted((r for r in allrows[1:] if float(r[7]) < 5.64), key=lambda r: float(r[7]))
    with open("classes_below_5.64.csv", "w", newline="") as f:
        w = csv.writer(f)
        w.writerow(allrows[0])
        w.writerows(low)
    tot = {k: sum(e[k] for e in eff.values()) for k in zero}
    print("run files used:", len(used))
    print("classes", len(cls), "bins", bins, "best files", nbest)
    print("smallest side converged:", nconv, "; classes with some converged configuration:", nconv_any)
    print("effort totals:", tot)
    mk = sorted(eff.get(c, zero)["marks"] for c in range(len(cls)))
    lb = sorted(eff.get(c, zero)["library"] for c in range(len(cls)))
    print("chains from marks per class: min", mk[0], "median", mk[len(mk) // 2], "max", mk[-1], "| classes with fewer than 3:", sum(1 for x in mk if x < 3))
    print("chains from library per class: min", lb[0], "median", lb[len(lb) // 2], "max", lb[-1], "| classes with none:", sum(1 for x in lb if x == 0))
    for name, lo, hi in (("at U", 0, G.U + 1e-6), ("(U, 5.63]", G.U + 1e-6, 5.63), ("(5.63, 5.64]", 5.63, 5.64), ("(5.64, 5.66]", 5.64, 5.66)):
        sel = [(c, v) for c, v in fam.items() if lo <= lib.best[c][0] < hi]
        nf = sum(1 for c, v in sel if v[0] <= family.TOL)
        devs = sorted(v[0] for c, v in sel)
        print(f"family split {name}: classes {len(sel)}, family {nf}, different {len(sel) - nf}" +
              (f"; deviation min {devs[0]:.2e} median {devs[len(devs) // 2]:.2e} max {devs[-1]:.2e}" if devs else ""))
    # production calibration: chains from the marks in the classes at U (sweep runs only, not the dedicated controls)
    atU = set(c for c, e in lib.best.items() if e[0] < G.U + 1e-6)
    nch = nhit = 0
    hitcls = set()
    for fn in files:
        base = os.path.basename(fn)
        if kind_of(base)[0] != "marks" or base.startswith("ctrl"):
            continue
        for d in read_res(fn):
            if d["cid"] in atU:
                nch += 1
                if d["pol"] == 1 and "S" in d and abs(d["S"] - G.U) < 1e-6 and d["viol"] < 1e-6 and d["vc"] < 1e-6:
                    nhit += 1
                    hitcls.add(d["cid"])
    print(f"chains from the marks in the {len(atU)} classes at U (sweep runs): {nch}, ending at U: {nhit}, classes hit: {len(hitcls)}")
    # hits at U by any run in classes that are not at U would be a contradiction; chains from marks ending at U elsewhere:
    # convergence diagnostic: classes whose side was lowered by the second pass of chains from the marks (m2)
    try:
        before = G.Library.load("grid/p3.pkl")
        low = {}
        for fn in sorted(glob.glob("grid/runs/m2_*.res")):
            for d in read_res(fn):
                v = d["S"] if (d["pol"] and "S" in d) else d["score"]
                if v < low.get(d["cid"], 99.0):
                    low[d["cid"]] = v
        imp = [before.best[c][0] - v for c, v in low.items() if c in before.best and v < before.best[c][0] - 1e-3]
        new = sum(1 for c in low if c not in before.best)
        print(f"second pass of chains from the marks: classes {len(low)}, lowered the stored side by more than 1e-3 in {len(imp)}"
              + (f" (median gain {sorted(imp)[len(imp) // 2]:.4f})" if imp else "") + f", classes without earlier configuration {new}")
    except Exception as e:
        print("no m2 diagnostic:", e)
    for un in ((5, 8, 17, 22), (5, 13, 14, 16), (10, 13, 14, 17)):
        c = idx[un]
        print("m561 candidate class", un, "smallest side %.12f (U%+.3e)" % (lib.best[c][0], lib.best[c][0] - G.U), "starts", sum(eff[c][k] for k in ("single", "marks", "library", "given")))
    import json
    for fn in sorted(glob.glob("../coordinator/open_L0_*.json")):
        ops = sorted(set(G.canon(o["U"]) for o in json.load(open(fn))["open"]))
        sd = sorted((libc.best[idx[u]][0] if idx[u] in libc.best else lib.best[idx[u]][0] if idx[u] in lib.best else minscore.get(idx[u], 99.0), u, idx[u] in libc.best) for u in ops)
        print(os.path.basename(fn), "classes", len(ops), "smallest side %.6f" % sd[0][0], sd[0][1], "largest %.6f" % sd[-1][0], "converged", sum(1 for s in sd if s[2]),
              "at or below L0 5.6214:", sum(1 for s in sd if s[0] <= 5.6214), "below 5.66:", sum(1 for s in sd if s[0] < 5.66),
              "min starts", min(sum(eff.get(idx[u], zero)[k] for k in ("single", "marks", "library", "given")) for u in ops))
        print("   five smallest:", [(u, round(s, 6)) for s, u, cv in sd[:5]])


if __name__ == "__main__":
    main()
