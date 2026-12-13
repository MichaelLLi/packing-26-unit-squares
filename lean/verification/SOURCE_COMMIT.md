# The commit of the sources of the Lean facts and of `Final/S26.lean`

Written on 12 December 2026, in answer to the question of the Squares Project tracker which commit the Lean facts and `Final/S26.lean` were built from.

## Answer

The facts and the final file were not built from a checkout of this repository. The facts were compiled on a Linux cluster and the final file on the owner's Windows PC, from working folders of the project (`build-receipt.json`, field `how_the_build_was_done`). The sources they were built from are those of commit `24beace` (27 November 2026, 09:22:20 -0500, "All Lean facts compiled; s26 and packs_26_iff have no hypothesis left") and of every later commit, among them `249c2d9`, which the tag `h1-trees-2026-12-11` names. Four checks establish this, and each can be run from the repository's root folder with git, Python 3 and the history of `master`.

1. The seven source digests of `build-receipt.json` (field `source_sha256`: `lean/Final/S26.lean`, `lean/L0Index/L0ex.lean`, `lean/lake-manifest.json`, `lean/lean-toolchain`, `lean/tools/gen_fact.py`, `lean/tools/gen_s26.py` and `lean/tools/mk_ext.sh`) all hold first at `24beace`, and at every later commit. At `cd77274`, the commit before it, and at every earlier commit, the digests of `lean/Final/S26.lean` and `lean/L0Index/L0ex.lean` fail.
2. From `24beace` to `249c2d9` the folder `lean/` changed only by six added files under `lean/verification/` (182 added lines, no line removed): `build-receipt.json`, `final_build.sh`, `final_index.out`, `final_s26.log.gz`, `l0axioms.out.gz` and `sync_l0_index.sh`.
3. The column `frozen_sources` of `lean_facts/records/trees_L5/fact_records.tsv` gives, for each of the 445 compiled tree-fact modules, the first 16 hexadecimal digits of the SHA-256 of the Lean sources it was compiled with, as they were on the cluster. The 445 lines hold 3 distinct strings, which name 17 distinct files with one digest each, and all 17 files of `lean/` have these digests at `24beace` and at `249c2d9`.
4. The six sources of the exclusion facts, whose digests `lean_facts/FinalInterface.md` gives in the reply of agent L3 of 26 November, 13:05, point 2 (`SqClass.lean` f348b6ea31991d49, `SqCli.lean` 10c9d18d24b9c2aa, `SqCheck/Core.lean` f20cd9a6d8057453, `SqCheck/Ref.lean` bebf409bca1a47a9, `SqCheck/Fast.lean` ba6127ad629b2e6a, `SqCheck/Boards.lean` d2397b9f9acb8d93), have these digests at `24beace` and at `249c2d9`. `facts_master.tsv` records no source digest per fact.

## Commands

Check 1 prints one line per commit of `master`, oldest first, with one mark per digest of the receipt in the order of the receipt: `1` if the file at that commit has the digest, `0` if it does not or is absent. The lines from `24beace` on read `1111111`.

```
python3 - <<'EOF'
import hashlib, json, subprocess
def git(*a):
    return subprocess.run(['git'] + list(a), capture_output=True).stdout
src = json.load(open('lean/verification/build-receipt.json', encoding='utf-8'))['source_sha256']
files = [(f, d) for f, d in src.items() if f != 'note']
for c in git('rev-list', '--reverse', 'master').decode().split():
    marks = ''.join('1' if hashlib.sha256(git('show', c + ':' + f)).hexdigest() == d else '0' for f, d in files)
    print(git('show', '-s', '--format=%h %ad', '--date=iso', c).decode().strip(), marks)
EOF
```

Check 2:

```
git diff --stat 24beace 249c2d9 -- lean/
git diff --name-status 24beace 249c2d9 -- lean/
```

Checks 3 and 4 print one line per file with its recorded digest and `eq` for each of the two commits at which the file has that digest.

```
python3 - <<'EOF'
import csv, hashlib, subprocess
def digest(c, f):
    p = subprocess.run(['git', 'show', '%s:lean/%s' % (c, f)], capture_output=True)
    return hashlib.sha256(p.stdout).hexdigest()[:16] if p.returncode == 0 else 'absent'
rows = list(csv.reader(open('lean_facts/records/trees_L5/fact_records.tsv', encoding='utf-8'), delimiter='\t'))[1:]
rec = {}
for s in set(r[11] for r in rows):
    for kv in s.split(','):
        f, d = kv.rsplit(':', 1)
        rec.setdefault(f, set()).add(d)
print(len(rows), 'modules,', len(set(r[11] for r in rows)), 'strings,', len(rec), 'files')
ex = {'SqClass.lean': 'f348b6ea31991d49', 'SqCli.lean': '10c9d18d24b9c2aa', 'SqCheck/Core.lean': 'f20cd9a6d8057453',
      'SqCheck/Ref.lean': 'bebf409bca1a47a9', 'SqCheck/Fast.lean': 'ba6127ad629b2e6a', 'SqCheck/Boards.lean': 'd2397b9f9acb8d93'}
for name, table in (('tree facts', {f: ds.pop() for f, ds in rec.items() if len(ds) == 1}), ('exclusion facts', ex)):
    for f, d in sorted(table.items()):
        print(name, f, d, *[('eq' if digest(c, f) == d else 'DIFFERS ' + digest(c, f)) for c in ('24beace', '249c2d9')])
EOF
```

Every line of the second command ends with `eq eq`; the tree facts have 17 lines because no file has two digests in the records.

## Files the checks cover

The 17 files of check 3 are `SqCheck/Boards.lean`, `ClassFacts.lean`, `ClassTrees.lean`, `Core.lean`, `Fast.lean`, `LeafCore.lean`, `Ref.lean`, `Tree.lean`, `TreeCheck.lean`, `TreeFast.lean`, `TreeShare.lean`, `TreeShareSound.lean`, `TreeSplit.lean`, `TreeSplitMany.lean` and `TreeSplitSound.lean`, and `SqClassTree.lean` and `SqTreeCli.lean`. Together with `SqClass.lean` and `SqCli.lean` of check 4 they are the 19 sources of the checker that the facts run. The table of frozen sources in `docs/LEAN_FACTS.md` lists 18 of them; the nineteenth, `SqCheck/TreeSplitMany.lean` (6f8a966733e14651), holds `piecesCheckFast_imp`, which the bundle modules of the trees checked in pieces use. Of the other files of `lean/` that the build of the final file reads, the framework `Sq26Lean/` and the index modules other than `L0Index/L0ex.lean` have no digest in the records; check 2 shows that they did not change in the repository after `24beace`.
