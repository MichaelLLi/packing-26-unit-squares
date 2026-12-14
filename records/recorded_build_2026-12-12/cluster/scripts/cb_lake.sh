#!/bin/bash
# cb_lake.sh ATTEMPTDIR -- copy the clone's lean/ to $R/lean_final, fetch the packages of lake-manifest.json and the
# Mathlib cache, and build the project modules that the index modules, the facts and Final/S26.lean import.
source $HOME/sq26cb/run/env.sh
AD=$1; LF=$R/lean_final
[ -e $LF ] && mv $LF $LF.old$(date +%s)
cp -a $R/repo/lean $LF || exit 2
cd $LF
# the node's git (1.8.3) is too old for Lake (no git -C): put git 2.38.1 of the cluster's software folder first
mkdir -p $R/gitbin && ln -sf /usr/local/app/rcs_bin/grid3/bin/git $R/gitbin/git
export PATH=$R/gitbin:$T/bin:$PATH XDG_CACHE_HOME=$R/cache MATHLIB_CACHE_DIR=$R/cache/mathlib LEAN_CC=$CENV/bin/x86_64-conda-linux-gnu-gcc LIBRARY_PATH=$T/lib
mkdir -p $R/cache
echo "git $(git --version) at $(command -v git)"; echo "lake $(lake --version)"; echo "toolchain file $(cat lean-toolchain)"
date -u +%FT%TZ
( time lake exe cache get ) > $AD/cache_get.log 2>&1
rc1=$?; echo "cache get rc $rc1"; tail -5 $AD/cache_get.log
date -u +%FT%TZ
for p in .lake/packages/*; do echo "PACKAGE $(basename $p) $(git -C $p rev-parse HEAD)"; done | tee $AD/packages.txt
TARGETS="+Sq26Lean.Class2.Assemble +Sq26Lean.Rules.Discharge +SqCheck +SqCli +SqClass +SqTreeCli +SqClassTree +SqCheck.ClassFacts +SqCheck.TreeShareSound +SqCheck.TreeSplitSound +SqCheck.TreeSplitMany"
( time lake build $TARGETS ) > $AD/lake_build.log 2>&1
rc2=$?; echo "lake build rc $rc2"; tail -15 $AD/lake_build.log
date -u +%FT%TZ
n_mathlib=$(find .lake/packages/mathlib/.lake/build/lib/lean -name "*.olean" | wc -l)
n_proj=$(find .lake/build/lib/lean -name "*.olean" | wc -l)
( cd .lake/build/lib/lean && find . -name "*.olean" | sort | xargs sha256sum ) > $AD/project_oleans.sha256
python3 - "$AD" "$rc1" "$rc2" "$n_mathlib" "$n_proj" <<'PY'
import json, sys
ad, rc1, rc2, nm, np_ = sys.argv[1:6]
pk = dict(l.split()[1:3] for l in open(ad + '/packages.txt') if l.startswith('PACKAGE'))
man = json.load(open('lake-manifest.json'))
want = {p['name']: p['rev'] for p in man['packages']}
json.dump(dict(cache_get_exit=int(rc1), lake_build_exit=int(rc2), mathlib_oleans=int(nm), project_oleans=int(np_), packages=pk,
               packages_equal_to_manifest={k: pk.get(k) == v for k, v in want.items()}), open(ad + '/lake.json', 'w'), indent=1)
PY
[ $rc1 -eq 0 ] && [ $rc2 -eq 0 ]
