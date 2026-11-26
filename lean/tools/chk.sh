#!/bin/bash
# Check ONE Lean file against the already built imports.  Writes no .olean and takes no Lake lock,
# so several agents can use it at the same time.  Usage (from anywhere):
#   bash /d/square_packing/lean_final/chk.sh Sq26Lean/Checker/MyFile.lean
cd /d/square_packing/lean_final || exit 1
P=D:/square_packing/lean_final/.lake/packages
export LEAN_PATH="$P/Cli/.lake/build/lib/lean;$P/batteries/.lake/build/lib/lean;$P/Qq/.lake/build/lib/lean;$P/aesop/.lake/build/lib/lean;$P/proofwidgets/.lake/build/lib/lean;$P/importGraph/.lake/build/lib/lean;$P/LeanSearchClient/.lake/build/lib/lean;$P/plausible/.lake/build/lib/lean;$P/mathlib/.lake/build/lib/lean;D:/square_packing/lean_final/.lake/build/lib/lean"
"$HOME/.elan/toolchains/leanprover--lean4---v4.36.0/bin/lean.exe" -j 1 -DrelaxedAutoImplicit=false -DmaxSynthPendingDepth=3 "$1"
echo "exit code: $?"
