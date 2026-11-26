"""Coordinator's own count of the top board from the independent re-check's per-class table.

Enumerates the 27,405 sets of four marks and their orbits under the half turn
(mark k -> 29 - k), independently of any agent's class list, and checks that every
orbit appears exactly once in e2_recheck/L0_classes.csv as "excluded" or "trees".
It then compares the tree classes with the list of classes that have no exclusion
fact on the Lean side (l0_facts/not_in_ex.txt)."""
import csv
import itertools
import collections

TABLE = r"D:\square_packing\sq26\e2_recheck\L0_classes.csv"
LEAN_LIST = r"D:\square_packing\l0_facts\not_in_ex.txt"


def canon(s):
    t = tuple(sorted(29 - k for k in s))
    return min(tuple(sorted(s)), t)


rows = list(csv.DictReader(open(TABLE)))
subsets = list(itertools.combinations(range(30), 4))
orbits = {canon(s) for s in subsets}
print("sets of four marks:", len(subsets), " orbits under the half turn:", len(orbits))

seen = collections.Counter()
group = {}
noncanon = 0
for r in rows:
    c = tuple(int(x) for x in r["cls"].split())
    if c != canon(c):
        noncanon += 1
    seen[canon(c)] += 1
    group[canon(c)] = r["group"]
print("rows:", len(rows), " distinct classes:", len(seen),
      " rows not written as the first of their orbit:", noncanon)
print("duplicates:", sum(1 for v in seen.values() if v > 1),
      " orbits missing from the table:", len(orbits - set(seen)),
      " rows that are not an orbit:", len(set(seen) - orbits))
print("groups:", dict(collections.Counter(group.values())))
covered = sum(1 for s in subsets if group.get(canon(s)) in ("excluded", "trees"))
print("sets covered:", covered, "of", len(subsets))

trees = sorted(c for c, g in group.items() if g == "trees")

# The Lean side lists the classes without an exclusion fact as "index a b c d   # comment".
nie = set()
for line in open(LEAN_LIST):
    f = line.split("#")[0].split()
    if len(f) == 5 and all(x.isdigit() for x in f):
        nie.add(canon(tuple(int(x) for x in f[1:])))
print("classes without an exclusion fact on the Lean side:", len(nie),
      " equal to the tree classes of the table:", nie == set(trees),
      " only in the table:", sorted(set(trees) - nie),
      " only in the Lean list:", sorted(nie - set(trees)))

print("tree classes include the last two:", (5, 13, 14, 22) in trees, (7, 15, 16, 19) in trees)
bad = [r for r in rows if r["group"] == "excluded" and not r["exclusion_source"]]
bad += [r for r in rows if r["group"] == "trees" and int(r["accepted_tree_certificates"] or 0) == 0]
print("rows whose group lacks its evidence column:", len(bad))
