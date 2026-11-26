#!/bin/bash
# Compile ONE module that lies outside the Lake build (agent L1): an index of exclusion facts, a class
# module for lemma trees, or Final/S26.lean.  Usage, from anywhere:
#   bash /d/square_packing/lean_final/tools/mk_ext.sh L0Index/L0ex_3.lean
#   bash /d/square_packing/lean_final/tools/mk_ext.sh TreeClass/C_7_10_13_17.lean
#   bash /d/square_packing/lean_final/tools/mk_ext.sh Final/S26.lean
# The .olean goes to tfacts/<same path>.olean; a class module TreeClass/... goes to
# $TREEFACTS/TreeClass/, next to the tree facts.  LEAN_PATH, in this order: the exclusion facts of
# agent L3 (D:/square_packing/l0_facts, top-level folder Classes_master), the tree facts of agent L5
# ($TREEFACTS, default D:/square_packing/l5_facts, top-level folders TreeFacts and TreeClass),
# tfacts/ (L0Index, Final), the Lake build of this project, Mathlib and its packages.  Lean takes a
# module from the first entry that has the top-level folder of its name, so these folders must not
# share top-level names.  Takes no Lake lock.
cd /d/square_packing/lean_final || exit 1
R=D:/square_packing/lean_final
P=$R/.lake/packages
TF=${TREEFACTS:-D:/square_packing/l5_facts}
export LEAN_PATH="D:/square_packing/l0_facts;$TF;$R/tfacts;$R/.lake/build/lib/lean;$P/Cli/.lake/build/lib/lean;$P/batteries/.lake/build/lib/lean;$P/Qq/.lake/build/lib/lean;$P/aesop/.lake/build/lib/lean;$P/proofwidgets/.lake/build/lib/lean;$P/importGraph/.lake/build/lib/lean;$P/LeanSearchClient/.lake/build/lib/lean;$P/plausible/.lake/build/lib/lean;$P/mathlib/.lake/build/lib/lean"
case "$1" in
  TreeClass/*) out="$TF/${1%.lean}.olean" ;;   # a class module goes next to the tree facts it imports
  *) out="tfacts/${1%.lean}.olean" ;;
esac
mkdir -p "$(dirname "$out")"
start=$(date +%s)
"$HOME/.elan/toolchains/leanprover--lean4---v4.36.0/bin/lean.exe" -j 1 -DrelaxedAutoImplicit=false -DmaxSynthPendingDepth=3 -o "$out.tmp" "$1"
code=$?
if [ $code -eq 0 ]; then mv -f "$out.tmp" "$out"; else rm -f "$out.tmp"; fi
echo "module $1 exit code $code seconds $(( $(date +%s) - start )) ended $(date +%H:%M:%S)"
exit $code
