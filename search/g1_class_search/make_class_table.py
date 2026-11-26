"""Regenerate class_table.csv and the folder best/ from everything that has finished (agent g1).

Run from this folder:   python make_class_table.py
It merges the per-class libraries copied from the Grid (grid/*.pkl) with all local runs (runs/*.res + .cfg),
counts the starts per class from the run files, and writes
  class_table.csv   one row per class of the master mark set (13,755 rows)
  best/class_u1_u2_u3_u4.txt   for every class with smallest side below 5.64: line 1 = side, then 26 lines "x y theta"
Columns of class_table.csv:
  class_id, u1..u4   unassigned marks in the engine order (increasing (y, x)), canonical under the half turn
  starts             single descents + chains + descents from given configurations in this class
  chains             chains among them (from the marks or from the stored configuration)
  smallest_side      smallest side found (floating point); for a class without stored configuration the smallest
                     penalty score of any start
  converged          yes: polished, overlap, wall and class violations below 1e-9; no: penalty result (about 1e-3)
  side_U_family      yes: converged and side within 1e-6 of U (the known side-U packings); no otherwise
  source             run that produced the stored configuration
Propagation steps are not counted in "starts" (they were recorded only when polished).
To add later Grid results: copy ~/sq26/g1/pool_p3/p3.pkl (and any lib_*.pkl) into grid/, copy new .res/.cfg
files into grid/runs/, and run this script again.
"""
import csv
import glob
import os
import time

import g1lib as G

HERE = os.path.dirname(os.path.abspath(__file__))
CHAIN = ("m1", "ctrl_chain", "c1_", "h1s", "h1m", "h2s", "h2m", "h3s", "h3m", "c1cand_C", "open53", "m2_")
SKIP = ("t1", "t2", "t3", "t4", "t5", "t6", "t7", "pentest", "rows", "r1", "pooltest", "libtest", "now", "a2inj", "m1.")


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


def read_cfg(path, n=26):
    blocks = list(_orig_read_cfg(path, n))
    if blocks and time.time() - os.path.getmtime(path) < 300:
        blocks = blocks[:-1]          # a file still being written: the last block may be cut
    return iter(blocks)


_orig_read_cfg = G.read_cfg
G.read_res = read_res
G.read_cfg = read_cfg


def main():
    os.chdir(HERE)
    cls, idx = G.load_classes("inputs/classes_master.txt")
    lib = G.Library()
    for pk in sorted(glob.glob("grid/*.pkl")):
        try:
            other = G.Library.load(pk)
        except Exception as e:      # a library copied while it was being written
            print("skipped", pk, e)
            continue
        for cid, (S, cfg, src) in other.best.items():
            lib.offer(cid, S, cfg, src)
    starts, chains, minscore = {}, {}, {}
    files = sorted(glob.glob("grid/runs/*.res")) + sorted(glob.glob("runs/*.res"))
    for fn in files:
        base = os.path.basename(fn)
        if base.startswith(SKIP):
            continue
        ischain = base.startswith(CHAIN)
        for d in read_res(fn):
            c = d["cid"]
            if c >= len(cls):
                continue
            starts[c] = starts.get(c, 0) + 1
            if ischain:
                chains[c] = chains.get(c, 0) + 1
            if d["score"] < minscore.get(c, 99.0):
                minscore[c] = d["score"]
        if fn.startswith("runs"):
            lib.update_from_run(fn[:-4])
    # descents from a2's configurations under the class conditions (not counted as starts)
    lib.update_from_run("runs/a2inj")
    os.makedirs("best", exist_ok=True)
    bins = {"at U": 0, "(U, 5.63]": 0, "(5.63, 5.66]": 0, "above 5.66": 0, "below U - 1e-6": 0}
    nconv = nbest = 0
    with open("class_table.csv", "w", newline="") as f:
        w = csv.writer(f)
        w.writerow(["class_id", "u1", "u2", "u3", "u4", "starts", "chains", "smallest_side", "converged", "side_U_family", "source"])
        for cid, un in enumerate(cls):
            e = lib.best.get(cid)
            if e:
                S, cfg, src = e
                conv = not src.endswith("|pen")
            else:
                S, cfg, src, conv = minscore.get(cid, float("nan")), None, "penalty score only", False
            fam = conv and abs(S - G.U) < 1e-6
            nconv += conv
            b = "below U - 1e-6" if S < G.U - 1e-6 else "at U" if S < G.U + 1e-6 else "(U, 5.63]" if S <= 5.63 else "(5.63, 5.66]" if S <= 5.66 else "above 5.66"
            bins[b] += 1
            w.writerow([cid, *un, starts.get(cid, 0), chains.get(cid, 0), f"{S:.12f}", "yes" if conv else "no", "yes" if fam else "no", src.replace("|pen", "")])
            if cfg is not None and S < 5.64:
                nbest += 1
                with open(os.path.join("best", "class_" + "_".join(map(str, un)) + ".txt"), "w", newline=chr(10)) as g:
                    g.write(f"{S!r}\n")
                    for x, y, t in cfg:
                        g.write(f"{x!r} {y!r} {t!r}\n")
    lib.save("final_library.pkl")
    print("classes", len(cls), "converged", nconv, "bins", bins, "best files", nbest)
    print("starts: total", sum(starts.values()), "chains", sum(chains.values()), "min starts per class", min(starts.get(c, 0) for c in range(len(cls))),
          "classes without a chain", sum(1 for c in range(len(cls)) if chains.get(c, 0) == 0))
    for un in ((5, 8, 17, 22), (5, 13, 14, 16), (10, 13, 14, 17)):
        c = idx[un]
        print("m561 candidate class", un, "smallest side %.12f (U%+.3e)" % (lib.best[c][0], lib.best[c][0] - G.U), "starts", starts.get(c, 0))
    import json
    for fn in sorted(glob.glob("../coordinator/open_L0_*.json")):
        ops = sorted(set(G.canon(o["U"]) for o in json.load(open(fn))["open"]))
        sd = sorted((lib.best[idx[u]][0] if idx[u] in lib.best else minscore.get(idx[u], 99.0), u, not lib.best.get(idx[u], (0, 0, "|pen"))[2].endswith("|pen")) for u in ops)
        print(os.path.basename(fn), "classes", len(ops), "smallest side %.6f" % sd[0][0], sd[0][1], "largest %.6f" % sd[-1][0], "converged", sum(1 for s in sd if s[2]),
              "at or below L0 5.6214:", sum(1 for s in sd if s[0] <= 5.6214), "min starts", min(starts.get(idx[u], 0) for u in ops))
        print("   five smallest:", [(u, round(s, 6)) for s, u, cv in sd[:5]])


if __name__ == "__main__":
    main()
