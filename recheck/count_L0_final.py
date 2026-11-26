"""Coordinator's own count of the top board from e2's per-class table.
Enumerates the 27,405 sets of four marks and their orbits under the half turn
(mark k -> 29 - k), independently of any agent's class list, and checks that
every orbit appears exactly once in e2_recheck/L0_classes.csv as excluded or trees."""
import csv, itertools, collections, sys
rows = list(csv.DictReader(open(r"e2_recheck\L0_classes.csv")))
def canon(s):
    t = tuple(sorted(29 - k for k in s))
    return min(tuple(sorted(s)), t)
subsets = list(itertools.combinations(range(30), 4))
orbits = {canon(s) for s in subsets}
print("sets of four marks:", len(subsets), " orbits under the half turn:", len(orbits))
seen = collections.Counter(); group = {}; noncanon = 0
for r in rows:
    c = tuple(int(x) for x in r["cls"].split())
    if c != canon(c): noncanon += 1
    seen[canon(c)] += 1; group[canon(c)] = r["group"]
print("rows:", len(rows), " distinct classes:", len(seen), " rows not written as the first of their orbit:", noncanon)
print("duplicates:", sum(1 for v in seen.values() if v > 1), " orbits missing from the table:", len(orbits - set(seen)), " rows that are not an orbit:", len(set(seen) - orbits))
print("groups:", dict(collections.Counter(group.values())))
covered = sum((1 if canon(s) == tuple(sorted(29 - k for k in s)) == s else 1) for s in subsets if group.get(canon(s)) in ("excluded", "trees"))
print("sets covered:", covered, "of", len(subsets))
trees = sorted(c for c, g in group.items() if g == "trees")
try:
    nie = {canon(tuple(int(x) for x in l.replace(",", " ").replace("(", " ").replace(")", " ").split()[:4])) for l in open(r"<local path>") if l.strip() and l.strip()[0] in "(0123456789"}
    print("classes in l0_facts/not_in_ex.txt:", len(nie), " equal to e2's tree classes:", nie == set(trees), " only in e2:", sorted(set(trees) - nie)[:5], " only in L3's list:", sorted(nie - set(trees))[:5])
except Exception as e:
    print("not_in_ex.txt not compared:", e)
print("tree classes include the last two:", (5,13,14,22) in trees, (7,15,16,19) in trees)
bad = [r for r in rows if r["group"] == "excluded" and not r["exclusion_source"]] + [r for r in rows if r["group"] == "trees" and int(r["accepted_tree_certificates"] or 0) == 0]
print("rows whose group lacks its evidence column:", len(bad))
